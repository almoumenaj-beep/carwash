<?php

namespace App\Http\Controllers\Api\V1;

use App\Domain\Appointments\Actions\BookAppointment;
use App\Domain\Appointments\Actions\CheckInAppointment;
use App\Domain\Appointments\Enums\AppointmentStatus;
use App\Domain\Appointments\Models\Appointment;
use App\Domain\Appointments\Support\AppointmentSchedule;
use App\Domain\Catalog\Models\Service;
use App\Domain\Identity\Enums\Permission;
use App\Domain\Platform\Audit\AuditTrail;
use App\Domain\Platform\Models\Branch;
use App\Http\Controllers\Controller;
use App\Http\Requests\SaveAppointmentRequest;
use App\Http\Requests\StoreOrderRequest;
use App\Http\Resources\OrderResource;
use Carbon\CarbonImmutable;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\ValidationException;

/**
 * Cars booked to come in. The day's bookings and free times are seen by staff who book cars
 * (appointments.manage) or check them in (orders.create); booking, changing, cancelling and marking a
 * no-show need appointments.manage; checking a booked car in is a check-in like any other.
 */
class AppointmentController extends Controller
{
    private const RELATIONS = ['customer', 'vehicleSize', 'order', 'creator'];

    public function __construct(private AuditTrail $auditTrail) {}

    /**
     * A branch's bookings, earliest first: one day (`date`, default today) or a run of `days` (up to a
     * week) for the week view, with how loaded each opening hour is of the first day.
     */
    public function index(Request $request, AppointmentSchedule $schedule): JsonResponse
    {
        $request->validate([
            'branch_id' => ['required', 'uuid'],
            'date' => ['sometimes', 'nullable', 'date_format:Y-m-d'],
            'days' => ['sometimes', 'integer', 'between:1,7'],
        ]);
        $branch = $this->viewableBranch($request);
        $day = $this->day($request);
        $days = max(1, (int) $request->input('days', 1));

        $appointments = Appointment::query()
            ->where('branch_id', $branch->id)
            ->where('starts_at', '>=', $day->utc())
            ->where('starts_at', '<', $day->addDays($days)->utc())
            ->with(self::RELATIONS)
            ->orderBy('starts_at')
            ->get();

        return response()->json([
            'data' => $this->presentAll($appointments, $request),
            'meta' => [
                'capacity' => $schedule->capacity($branch),
                'hours' => $schedule->hours($branch, $day),
            ],
        ]);
    }

    /**
     * The times on a day when a visit can still be booked: for its `service_ids`, which decide the bays
     * it needs, or else for `minutes` on any bay. `appointment_id` leaves that booking's own place free
     * while it is moved.
     */
    public function slots(Request $request, AppointmentSchedule $schedule): JsonResponse
    {
        $request->validate([
            'branch_id' => ['required', 'uuid'],
            'date' => ['required', 'date_format:Y-m-d'],
            'minutes' => ['required_without:service_ids', 'integer', 'between:1,720'],
            'service_ids' => ['sometimes', 'array', 'max:50'],
            'service_ids.*' => ['uuid'],
            'appointment_id' => ['sometimes', 'nullable', 'uuid'],
        ]);
        $branch = $this->viewableBranch($request);

        $segments = $request->filled('service_ids')
            ? $schedule->visit(array_map(fn (string $id) => ['service_id' => $id], $request->input('service_ids')))
            : [['category_id' => null, 'minutes' => max((int) $request->input('minutes'), AppointmentSchedule::MINIMUM_MINUTES)]];

        return response()->json([
            'data' => $schedule->slots($branch, $this->day($request), $segments, $request->input('appointment_id')),
            'meta' => ['capacity' => $schedule->capacity($branch)],
        ]);
    }

    public function store(SaveAppointmentRequest $request, BookAppointment $bookAppointment): JsonResponse
    {
        $appointment = $bookAppointment->handle($request->user(), $request->validated());

        return response()->json(['data' => $this->presentAll(collect([$appointment->load(self::RELATIONS)]), $request)[0]], Response::HTTP_CREATED);
    }

    public function update(SaveAppointmentRequest $request, Appointment $appointment, BookAppointment $bookAppointment): JsonResponse
    {
        $this->ensureOpen($appointment);
        $appointment = $bookAppointment->handle($request->user(), $request->validated(), $appointment);

        return response()->json(['data' => $this->presentAll(collect([$appointment->load(self::RELATIONS)]), $request)[0]]);
    }

    public function cancel(Request $request, Appointment $appointment): JsonResponse
    {
        $this->authorizeManaging($request, $appointment);
        $request->validate(['reason' => ['nullable', 'string', 'max:255']]);
        $this->ensureOpen($appointment);

        $appointment->forceFill(['status' => AppointmentStatus::Cancelled, 'cancel_reason' => $request->input('reason')])->save();
        $this->auditTrail->record('appointment.cancelled', $appointment, $request->user(), 'Appointment cancelled', ['reason' => $request->input('reason')]);

        return response()->json(['data' => $this->presentAll(collect([$appointment->load(self::RELATIONS)]), $request)[0]]);
    }

    /**
     * Reception confirms a booking made on the customer page; it is now firm like any counter booking.
     */
    public function confirm(Request $request, Appointment $appointment): JsonResponse
    {
        $this->authorizeManaging($request, $appointment);
        $this->ensureOpen($appointment);
        abort_unless($appointment->status === AppointmentStatus::Pending, Response::HTTP_CONFLICT);

        $appointment->forceFill(['status' => AppointmentStatus::Booked])->save();
        $this->auditTrail->record('appointment.confirmed', $appointment, $request->user(), 'Website booking confirmed');

        return response()->json(['data' => $this->presentAll(collect([$appointment->load(self::RELATIONS)]), $request)[0]]);
    }

    /**
     * The car did not come; only once its time has come.
     */
    public function noShow(Request $request, Appointment $appointment): JsonResponse
    {
        $this->authorizeManaging($request, $appointment);
        $this->ensureOpen($appointment);
        if ($appointment->starts_at->isFuture()) {
            throw ValidationException::withMessages(['appointment' => __('A booking can be marked as a no-show once its time has come.')]);
        }

        $appointment->forceFill(['status' => AppointmentStatus::NoShow])->save();
        $this->auditTrail->record('appointment.no_show', $appointment, $request->user(), 'Booked car did not come');

        return response()->json(['data' => $this->presentAll(collect([$appointment->load(self::RELATIONS)]), $request)[0]]);
    }

    /**
     * The booked car arrived: it is checked in with the same details as at the counter.
     */
    public function checkIn(StoreOrderRequest $request, Appointment $appointment, CheckInAppointment $checkInAppointment): JsonResponse
    {
        $order = $checkInAppointment->handle($request->user(), $appointment, $request->validated());

        return OrderResource::make($order->load(OrderController::RELATIONS))
            ->response()
            ->setStatusCode(Response::HTTP_CREATED);
    }

    private function viewableBranch(Request $request): Branch
    {
        Gate::authorize('viewAny', Appointment::class);
        $branch = Branch::query()->findOrFail($request->input('branch_id'));
        Gate::authorize('view', $branch);

        return $branch;
    }

    private function authorizeManaging(Request $request, Appointment $appointment): void
    {
        abort_unless(
            $request->user()->can(Permission::AppointmentsManage->value) && $request->user()->canAccessBranch($appointment->branch),
            Response::HTTP_FORBIDDEN,
        );
    }

    /**
     * @throws ValidationException
     */
    private function ensureOpen(Appointment $appointment): void
    {
        if (! $appointment->isOpen()) {
            throw ValidationException::withMessages(['appointment' => __('This booking is no longer waiting for the car.')]);
        }
    }

    private function day(Request $request): CarbonImmutable
    {
        $timezone = $request->user()->tenant->timezone;

        return $request->filled('date')
            ? CarbonImmutable::createFromFormat('Y-m-d', $request->input('date'), $timezone)->startOfDay()
            : CarbonImmutable::now($timezone)->startOfDay();
    }

    /**
     * @param  Collection<int, Appointment>  $appointments
     * @return list<array<string, mixed>>
     */
    private function presentAll(Collection $appointments, Request $request): array
    {
        $services = Service::query()
            ->whereKey($appointments->flatMap(fn (Appointment $appointment) => array_column($appointment->items, 'service_id'))->unique()->values())
            ->pluck('name', 'id');
        $timezone = $request->user()->tenant->timezone;

        return $appointments->map(fn (Appointment $appointment) => [
            'id' => $appointment->id,
            'branch_id' => $appointment->branch_id,
            'date' => $appointment->starts_at->setTimezone($timezone)->toDateString(),
            'starts_at' => $appointment->starts_at->setTimezone($timezone)->toIso8601String(),
            'ends_at' => $appointment->ends_at->setTimezone($timezone)->toIso8601String(),
            'status' => $appointment->status,
            'customer' => $appointment->customer === null ? null : [
                'id' => $appointment->customer->id,
                'name' => $appointment->customer->name,
                'phone' => $appointment->customer->phone,
            ],
            'customer_name' => $appointment->customer_name,
            'customer_phone' => $appointment->customer_phone,
            'vehicle_id' => $appointment->vehicle_id,
            'plate_number' => $appointment->plate_number,
            'vehicle_size' => $appointment->vehicleSize === null ? null : ['id' => $appointment->vehicleSize->id, 'name' => $appointment->vehicleSize->name],
            'items' => array_map(fn (array $item) => [...$item, 'name' => $services[$item['service_id']] ?? '—'], $appointment->items),
            'estimated_total' => $appointment->estimated_total,
            'notes' => $appointment->notes,
            'cancel_reason' => $appointment->cancel_reason,
            'order' => $appointment->order === null ? null : ['id' => $appointment->order->id, 'number' => $appointment->order->number],
            'created_by' => $appointment->creator === null ? null : ['id' => $appointment->creator->id, 'name' => $appointment->creator->name],
        ])->values()->all();
    }
}
