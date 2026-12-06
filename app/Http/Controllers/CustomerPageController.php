<?php

namespace App\Http\Controllers;

use App\Domain\Appointments\Actions\BookAppointment;
use App\Domain\Appointments\Models\Appointment;
use App\Domain\Appointments\Support\AppointmentSchedule;
use App\Domain\Catalog\Models\Service;
use App\Domain\Catalog\Models\VehicleSize;
use App\Domain\Crm\Support\PhoneNumber;
use App\Domain\Platform\Models\Branch;
use App\Domain\Platform\Models\Tenant;
use App\Domain\Platform\Support\AppVersion;
use App\Domain\Platform\Support\SocialLinks;
use App\Domain\Platform\Tenancy\TenantContext;
use Carbon\CarbonImmutable;
use Illuminate\Contracts\View\View;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

/**
 * The car wash's public customer page at /w/{slug}: the services with their prices, the packages,
 * and a booking form that books a real appointment, exactly as if reception had typed it. No sign-in:
 * the tenant comes from the address, and a TenantContext is opened around every query.
 */
class CustomerPageController extends Controller
{
    public function __construct(private TenantContext $tenancy) {}

    public function show(Tenant $tenant): View
    {
        abort_unless($tenant->isActive(), 404);

        return view('customer.show', $this->tenancy->run($tenant, fn (): array => [
            'tenant' => $tenant,
            'branches' => Branch::query()->where('is_active', true)->orderBy('name')->get(),
            'sizes' => VehicleSize::query()->where('is_active', true)->orderBy('sort_order')->get(),
            'services' => $this->services($tenant),
            'packages' => $this->packages($tenant),
            'socials' => app(SocialLinks::class)->urls($tenant->social_links),
            'version' => app(AppVersion::class)->describe()['version'],
        ]));
    }

    /**
     * The bookable start times for a branch, day and chosen service, for the booking form's time picker.
     */
    public function slots(Request $request, Tenant $tenant): JsonResponse
    {
        abort_unless($tenant->isActive(), 404);

        $request->validate([
            'branch_id' => ['required', 'uuid'],
            'date' => ['required', 'date_format:Y-m-d'],
            'service_id' => ['nullable', 'uuid'],
        ]);

        return $this->tenancy->run($tenant, function () use ($request, $tenant): JsonResponse {
            $branch = Branch::query()->findOrFail($request->input('branch_id'));
            $day = CarbonImmutable::createFromFormat('Y-m-d', $request->input('date'), $tenant->timezone)->startOfDay();

            $schedule = app(AppointmentSchedule::class);
            $segments = $schedule->visit($request->filled('service_id') ? [['service_id' => $request->input('service_id')]] : []);

            return response()->json([
                'data' => $schedule->slots($branch, $day, $segments),
            ]);
        });
    }

    /**
     * Books the appointment; on success the page reloads with a confirmation, on failure the errors
     * go back to the form.
     */
    public function book(Request $request, Tenant $tenant, BookAppointment $bookAppointment): RedirectResponse
    {
        abort_unless($tenant->isActive(), 404);

        $validated = $request->validate([
            'customer_name' => ['required', 'string', 'max:100'],
            'customer_phone' => ['required', 'string', 'max:30'],
            'branch_id' => ['required', 'uuid'],
            'vehicle_size_id' => ['nullable', 'uuid'],
            'service_id' => ['required', 'uuid'],
            'plate_number' => ['nullable', 'string', 'max:20'],
            'starts_at' => ['required', 'date_format:Y-m-d\TH:i'],
            'notes' => ['nullable', 'string', 'max:1000'],
        ]);
        $validated['customer_phone'] = PhoneNumber::normalise($validated['customer_phone']);

        $data = [
            'branch_id' => $validated['branch_id'],
            'starts_at' => $validated['starts_at'],
            'customer_phone' => $validated['customer_phone'],
            'customer_name' => $validated['customer_name'],
            'vehicle_size_id' => $validated['vehicle_size_id'] ?? null,
            'plate_number' => $validated['plate_number'] ?? null,
            'items' => [['service_id' => $validated['service_id']]],
            'notes' => $validated['notes'] ?? null,
        ];

        try {
            // A customer booking themselves waits as pending until reception confirms it.
            $this->tenancy->run($tenant, fn () => $bookAppointment->handle(null, $data, confirmed: false));
        } catch (ValidationException $exception) {
            return redirect()->route('customer.page', $tenant)->withErrors($exception->errors())->withInput();
        }

        return redirect()->route('customer.page', $tenant)->with('booked', __('Your appointment is booked and awaits our confirmation — we will contact you shortly.'));
    }

    /**
     * The active services with the price of every vehicle size, grouped by category for the price list.
     *
     * @return list<array{category: string, services: list<array{id: string, name: string, description: ?string, duration_minutes: int, prices: list<array{size: string, price: int}>}>}>
     */
    private function services(Tenant $tenant): array
    {
        $branch = Branch::query()->where('is_active', true)->orderBy('name')->first();
        $sizes = VehicleSize::query()->where('is_active', true)->orderBy('sort_order')->get();
        $services = Service::query()
            ->where('is_active', true)
            ->where('is_addon', false)
            ->where('is_package', false)
            ->with(['category', 'media', 'prices'])
            ->orderBy('sort_order')
            ->get();

        $groups = [];
        foreach ($services as $service) {
            $prices = [];
            foreach ($sizes as $size) {
                $price = $service->priceFor($size, $branch);
                if ($price !== null) {
                    $prices[] = ['size' => $size->name, 'price' => $price];
                }
            }

            $category = $service->category->name ?? '';
            $groups[$category] ??= ['category' => $category, 'services' => []];
            $groups[$category]['services'][] = [
                'id' => $service->id,
                'name' => $service->name,
                'description' => $service->description,
                'duration_minutes' => $service->duration_minutes,
                'image_url' => $service->getFirstMediaUrl('image') ?: null,
                'prices' => $prices,
            ];
        }

        return array_values($groups);
    }

    /**
     * The active packages with their calculated price for every vehicle size.
     *
     * @return list<array{id: string, name: string, description: ?string, duration_minutes: int, image_url: ?string, prices: list<array{size: string, original_price: int, price: int, savings: int}>}>
     */
    private function packages(Tenant $tenant): array
    {
        $branch = Branch::query()->where('is_active', true)->orderBy('name')->first();
        $sizes = VehicleSize::query()->where('is_active', true)->orderBy('sort_order')->get();

        return Service::query()
            ->where('is_active', true)
            ->where('is_package', true)
            ->with(['media', 'prices', 'packageItems.prices'])
            ->orderBy('sort_order')
            ->orderBy('name')
            ->get()
            ->map(function (Service $package) use ($sizes, $branch): array {
                $prices = [];

                foreach ($sizes as $size) {
                    $originalPrice = $package->separatePriceFor($size, $branch);
                    $price = $package->priceFor($size, $branch);

                    if ($originalPrice !== null && $price !== null) {
                        $prices[] = [
                            'size' => $size->name,
                            'original_price' => $originalPrice,
                            'price' => $price,
                            'savings' => $originalPrice - $price,
                        ];
                    }
                }

                return [
                    'id' => $package->id,
                    'name' => $package->name,
                    'description' => $package->description,
                    'duration_minutes' => $package->duration_minutes,
                    'image_url' => $package->getFirstMediaUrl('image') ?: null,
                    'prices' => $prices,
                ];
            })
            ->values()
            ->all();
    }
}
