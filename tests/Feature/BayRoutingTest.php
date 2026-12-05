<?php

namespace Tests\Feature;

use App\Domain\Appointments\Models\Appointment;
use App\Domain\Catalog\Models\Service;
use App\Domain\Catalog\Models\ServiceCategory;
use App\Domain\Catalog\Models\ServicePrice;
use App\Domain\Identity\Enums\DefaultRole;
use App\Domain\Orders\Models\Order;
use App\Domain\Platform\Models\Bay;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Testing\TestResponse;
use Laravel\Sanctum\Sanctum;
use Tests\Concerns\BuildsCarWash;
use Tests\TestCase;

class BayRoutingTest extends TestCase
{
    use BuildsCarWash, RefreshDatabase;

    private User $owner;

    private ServiceCategory $washing;

    private ServiceCategory $polishing;

    private Service $polish;

    private Bay $polishBay;

    protected function setUp(): void
    {
        parent::setUp();

        // Tuesday 3 November 2026, 10:00 in Bahrain; the branch is open 08:00–22:00.
        $this->travelTo(CarbonImmutable::parse('2026-11-03 10:00', 'Asia/Bahrain'));
        $this->buildCarWash();
        $this->owner = $this->createStaff($this->tenant, DefaultRole::Owner);

        $this->inTenant(function (): void {
            $this->washing = ServiceCategory::factory()->create(['name' => 'Washing', 'sort_order' => 0]);
            $this->polishing = ServiceCategory::factory()->create(['name' => 'Polishing', 'sort_order' => 1]);
            $this->wash->update(['service_category_id' => $this->washing->id, 'duration_minutes' => 30]);
            $this->polish = Service::factory()->create(['name' => 'Full polish', 'service_category_id' => $this->polishing->id, 'duration_minutes' => 120]);
            ServicePrice::factory()->for($this->polish)->create(['price' => 20000]);

            $this->bay->serviceCategories()->sync([$this->washing->id]);
            $this->polishBay = Bay::factory()->for($this->branch)->create(['name' => 'Detailing', 'sort_order' => 1]);
            $this->polishBay->serviceCategories()->sync([$this->polishing->id]);
        });
    }

    /**
     * @param  list<Service>  $services
     */
    private function book(array $services, string $time): TestResponse
    {
        Sanctum::actingAs($this->owner);

        return $this->postJson('/api/v1/appointments', [
            'branch_id' => $this->branch->id,
            'starts_at' => "2026-11-04T{$time}",
            'customer_phone' => '3999 1111',
            'vehicle_size_id' => $this->sedan->id,
            'items' => array_map(fn (Service $service) => ['service_id' => $service->id], $services),
        ]);
    }

    /**
     * @param  list<Service>  $services
     * @return list<string> the offered start times
     */
    private function times(array $services): array
    {
        Sanctum::actingAs($this->owner);
        $query = http_build_query([
            'branch_id' => $this->branch->id,
            'date' => '2026-11-04',
            'service_ids' => array_map(fn (Service $service) => $service->id, $services),
        ]);

        return $this->getJson("/api/v1/appointments/slots?{$query}")->assertOk()->json('data.*.time');
    }

    /**
     * @param  list<Service>  $services
     */
    private function startedCar(array $services, Bay $bay, string $plate = '70001'): Order
    {
        Sanctum::actingAs($this->owner);
        $id = $this->postJson('/api/v1/orders', [
            'branch_id' => $this->branch->id,
            'plate_number' => $plate,
            'vehicle_size_id' => $this->sedan->id,
            'bay_id' => $bay->id,
            'staff_ids' => [$this->washer->id],
            'items' => array_map(fn (Service $service) => ['service_id' => $service->id], $services),
        ])->assertCreated()->json('data.id');
        $this->postJson("/api/v1/orders/{$id}/status", ['status' => 'in_progress'])->assertOk();

        return $this->inTenant(fn () => Order::query()->findOrFail($id));
    }

    public function test_a_bay_is_saved_with_the_categories_it_takes(): void
    {
        Sanctum::actingAs($this->owner);

        $id = $this->postJson("/api/v1/branches/{$this->branch->id}/bays", ['name' => 'Bay 9', 'service_category_ids' => [$this->washing->id]])
            ->assertCreated()
            ->assertJsonPath('data.service_category_ids', [$this->washing->id])
            ->json('data.id');

        $this->patchJson("/api/v1/bays/{$id}", ['service_category_ids' => []])
            ->assertOk()
            ->assertJsonPath('data.service_category_ids', []);
    }

    public function test_a_bay_cannot_take_another_car_washes_category(): void
    {
        $foreign = ServiceCategory::factory()->create(['tenant_id' => $this->createTenantWithRoles()->id]);
        Sanctum::actingAs($this->owner);

        $this->patchJson("/api/v1/bays/{$this->bay->id}", ['service_category_ids' => [$foreign->id]])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('service_category_ids.0');
    }

    public function test_a_second_polish_at_the_same_time_is_refused_while_washing_stays_open(): void
    {
        $this->book([$this->polish], '10:00')->assertCreated();

        $this->book([$this->polish], '11:00')->assertUnprocessable()->assertJsonValidationErrors('starts_at');
        $this->book([$this->wash], '11:00')->assertCreated();
        $this->assertNotContains('11:00', $this->times([$this->polish]));
        $this->assertContains('12:00', $this->times([$this->polish]));
    }

    public function test_a_wash_and_polish_holds_the_washing_bay_first_then_the_polishing_bay(): void
    {
        $this->book([$this->polish, $this->wash], '10:00')->assertCreated()->assertJsonPath('data.ends_at', '2026-11-04T12:30:00+03:00');

        // Washing is taken 10:00–10:30 only, polishing 10:30–12:30 only.
        $this->book([$this->wash], '10:00')->assertUnprocessable();
        $this->book([$this->wash], '10:30')->assertCreated();
        $this->assertNotContains('10:00', $this->times([$this->polish]));
        $this->book([$this->polish], '12:30')->assertCreated();
    }

    public function test_a_bay_without_categories_takes_the_overflow_of_either_kind(): void
    {
        $this->inTenant(fn () => Bay::factory()->for($this->branch)->create(['name' => 'Any']));

        $this->book([$this->wash], '10:00')->assertCreated();
        $this->book([$this->polish], '10:00')->assertCreated();
        $this->book([$this->polish], '10:00')->assertCreated();

        $this->book([$this->wash], '10:00')->assertUnprocessable();
    }

    public function test_a_polish_cannot_be_booked_while_its_only_bay_is_out_of_service(): void
    {
        $this->polishBay->update(['is_active' => false]);

        $this->book([$this->polish], '10:00')->assertUnprocessable();
        $this->assertSame([], $this->times([$this->polish]));
    }

    public function test_bookings_made_before_bays_had_categories_still_hold_the_right_bay(): void
    {
        $this->book([$this->polish], '10:00')->assertCreated();
        Appointment::query()->withoutGlobalScopes()->update(['bay_segments' => null]);

        $this->book([$this->polish], '10:00')->assertUnprocessable();
        $this->book([$this->wash], '10:00')->assertCreated();
    }

    public function test_the_public_page_offers_times_for_the_chosen_service(): void
    {
        $this->book([$this->polish], '10:00')->assertCreated();
        $url = "/w/{$this->tenant->slug}/slots?branch_id={$this->branch->id}&date=2026-11-04&service_id=";

        $polishTimes = $this->getJson($url.$this->polish->id)->assertOk()->json('data.*.time');
        $washTimes = $this->getJson($url.$this->wash->id)->assertOk()->json('data.*.time');

        $this->assertNotContains('11:00', $polishTimes);
        $this->assertContains('11:00', $washTimes);
        $this->assertSame('20:00', end($polishTimes));
    }

    public function test_a_car_cannot_be_put_on_a_bay_that_does_none_of_its_work(): void
    {
        Sanctum::actingAs($this->owner);

        $this->postJson('/api/v1/orders', [
            'branch_id' => $this->branch->id,
            'plate_number' => '70001',
            'vehicle_size_id' => $this->sedan->id,
            'bay_id' => $this->polishBay->id,
            'staff_ids' => [$this->washer->id],
            'items' => [['service_id' => $this->wash->id]],
        ])->assertUnprocessable()->assertJsonValidationErrors('bay_id');
    }

    public function test_a_washer_moves_a_washed_car_on_to_the_polishing_bay(): void
    {
        $order = $this->startedCar([$this->wash, $this->polish], $this->bay);
        Sanctum::actingAs($this->washer);

        $this->getJson("/api/v1/orders/{$order->id}")
            ->assertJsonPath('data.next_bay.category_name', 'Polishing')
            ->assertJsonPath('data.next_bay.bays.0.id', $this->polishBay->id);

        $this->postJson("/api/v1/orders/{$order->id}/bay", ['bay_id' => $this->polishBay->id])
            ->assertOk()
            ->assertJsonPath('data.bay.name', 'Detailing')
            ->assertJsonPath('data.status', 'in_progress')
            ->assertJsonPath('data.next_bay', null);
        $this->assertDatabaseHas('activity_log', ['event' => 'order.bay_moved', 'tenant_id' => $this->tenant->id]);
    }

    public function test_a_car_waits_while_the_polishing_bay_is_busy(): void
    {
        $this->startedCar([$this->polish], $this->polishBay, '70002');
        $order = $this->startedCar([$this->wash, $this->polish], $this->bay);

        $this->postJson("/api/v1/orders/{$order->id}/bay", ['bay_id' => $this->polishBay->id])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('bay_id');
        $this->assertDatabaseHas('orders', ['id' => $order->id, 'bay_id' => $this->bay->id]);
    }

    public function test_a_car_with_only_washing_has_nowhere_to_move(): void
    {
        $order = $this->startedCar([$this->wash], $this->bay);

        $this->getJson("/api/v1/orders/{$order->id}")->assertJsonPath('data.next_bay', null);
        $this->postJson("/api/v1/orders/{$order->id}/bay", ['bay_id' => $this->polishBay->id])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('bay_id');
    }

    public function test_a_receptionist_cannot_move_a_car_between_bays(): void
    {
        $order = $this->startedCar([$this->wash, $this->polish], $this->bay);
        Sanctum::actingAs($this->createStaff($this->tenant, DefaultRole::Receptionist, [$this->branch]));

        $this->postJson("/api/v1/orders/{$order->id}/bay", ['bay_id' => $this->polishBay->id])->assertForbidden();
    }
}
