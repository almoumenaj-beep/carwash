<?php

namespace Tests\Feature;

use App\Domain\Appointments\Models\Appointment;
use App\Domain\Identity\Enums\DefaultRole;
use App\Domain\Inventory\Models\InventoryItem;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\Concerns\BuildsCarWash;
use Tests\TestCase;

class DashboardTest extends TestCase
{
    use BuildsCarWash, RefreshDatabase;

    private User $owner;

    protected function setUp(): void
    {
        parent::setUp();

        $this->travelTo(CarbonImmutable::parse('2026-11-03 10:00', 'Asia/Bahrain'));
        $this->buildCarWash();
        $this->owner = $this->createStaff($this->tenant, DefaultRole::Owner);
    }

    private function at(string $time): void
    {
        $this->travelTo(CarbonImmutable::parse("2026-11-03 {$time}", 'Asia/Bahrain'));
    }

    public function test_the_owner_sees_the_cars_in_the_wash_and_those_past_the_delay_they_set(): void
    {
        $this->tenant->update(['queue_delay_minutes' => 30]);
        $this->checkIn()->assertCreated();
        $washing = $this->checkIn()->json('data.id');
        $ready = $this->checkIn()->json('data.id');
        $this->at('10:05');
        $this->moveTo($washing, 'in_progress', $this->washer)->assertOk();
        $this->at('10:20');
        $this->washAndPass($ready, $this->washer);
        $this->at('10:40');
        Sanctum::actingAs($this->owner);

        $this->getJson("/api/v1/dashboard?branch_id={$this->branch->id}")
            ->assertOk()
            ->assertJsonPath('data.date', '2026-11-03')
            ->assertJsonPath('data.operations.waiting', 1)
            ->assertJsonPath('data.operations.in_progress', 1)
            ->assertJsonPath('data.operations.ready', 1)
            ->assertJsonPath('data.operations.total', 3)
            ->assertJsonPath('data.operations.delayed', 2)
            ->assertJsonPath('data.operations.delay_minutes', 30)
            ->assertJsonPath('data.cars_today.checked_in', 3)
            ->assertJsonPath('data.cars_today.delivered', 0)
            ->assertJsonPath('data.cars_today.average_wait_minutes', 13);

    }

    public function test_a_car_being_worked_on_is_not_late_before_its_services_time_is_up(): void
    {
        $this->wash->update(['duration_minutes' => 120]);
        $car = $this->checkIn()->json('data.id');
        $this->moveTo($car, 'in_progress', $this->washer)->assertOk();

        $this->at('11:59');
        Sanctum::actingAs($this->owner);
        $this->getJson('/api/v1/dashboard')->assertJsonPath('data.operations.delayed', 0);

        $this->at('12:00');
        $this->getJson('/api/v1/dashboard')->assertJsonPath('data.operations.delayed', 1);
    }

    public function test_the_average_wait_is_empty_until_a_wash_starts(): void
    {
        $this->checkIn()->assertCreated();
        Sanctum::actingAs($this->owner);

        $this->getJson('/api/v1/dashboard')
            ->assertOk()
            ->assertJsonPath('data.cars_today.average_wait_minutes', null)
            ->assertJsonPath('data.operations.delay_minutes', 20);
    }

    public function test_todays_sales_are_set_against_the_same_day_last_week_and_the_last_seven_days(): void
    {
        $this->pay($this->checkIn()->json('data.id'))->assertCreated();
        $this->travelTo(CarbonImmutable::parse('2026-11-10 11:00', 'Asia/Bahrain'));
        $this->pay($this->checkIn()->json('data.id'))->assertCreated();
        $this->pay($this->checkIn()->json('data.id'))->assertCreated();
        Sanctum::actingAs($this->owner);

        $response = $this->getJson('/api/v1/dashboard')
            ->assertOk()
            ->assertJsonPath('data.sales.today', 4000)
            ->assertJsonPath('data.sales.same_day_last_week', 2000)
            ->assertJsonCount(7, 'data.sales.last_7_days')
            ->assertJsonPath('data.sales.last_7_days.0', ['date' => '2026-11-04', 'total' => 0])
            ->assertJsonPath('data.sales.last_7_days.6', ['date' => '2026-11-10', 'total' => 4000]);

        $this->assertSame(4000, array_sum(array_column($response->json('data.sales.last_7_days'), 'total')));
    }

    public function test_todays_bookings_show_those_awaiting_confirmation_and_the_next_due(): void
    {
        $receptionist = $this->createStaff($this->tenant, DefaultRole::Receptionist, [$this->branch]);
        Sanctum::actingAs($receptionist);
        $booking = fn (string $time) => $this->postJson('/api/v1/appointments', [
            'branch_id' => $this->branch->id,
            'starts_at' => "2026-11-03T{$time}",
            'customer_phone' => '3999 1111',
            'customer_name' => 'Hassan',
            'vehicle_size_id' => $this->sedan->id,
            'items' => [['service_id' => $this->wash->id]],
        ])->assertCreated()->json('data.id');
        $booking('16:00');
        $fromWebsite = $booking('12:00');
        $cancelled = $booking('11:00');
        $this->postJson("/api/v1/appointments/{$cancelled}/cancel", ['reason' => 'Changed plans'])->assertOk();
        $this->inTenant(fn () => Appointment::query()->whereKey($fromWebsite)->update(['status' => 'pending']));

        $this->getJson('/api/v1/dashboard')
            ->assertOk()
            ->assertJsonPath('data.bookings.today', 2)
            ->assertJsonPath('data.bookings.pending', 1)
            ->assertJsonPath('data.bookings.next_at', '2026-11-03T12:00:00+03:00');
    }

    public function test_materials_at_or_below_their_minimum_need_attention(): void
    {
        $this->inTenant(function (): void {
            InventoryItem::factory()->create(['name' => 'Shampoo', 'unit' => 'L', 'min_stock_milli' => 2000]);
            InventoryItem::factory()->create(['name' => 'Old wax', 'unit' => 'L', 'min_stock_milli' => 2000, 'is_active' => false]);
        });
        Sanctum::actingAs($this->owner);

        $this->getJson('/api/v1/dashboard')
            ->assertOk()
            ->assertJsonPath('data.low_stock.count', 1)
            ->assertJsonPath('data.low_stock.names', ['Shampoo'])
            ->assertJsonPath('data.uncounted_shifts', 0);
    }

    public function test_staff_only_see_the_parts_their_permissions_open(): void
    {
        Sanctum::actingAs($this->washer);

        $this->getJson('/api/v1/dashboard')
            ->assertOk()
            ->assertJsonPath('data.operations.total', 0)
            ->assertJsonPath('data.sales', null)
            ->assertJsonPath('data.bookings', null)
            ->assertJsonPath('data.low_stock', null)
            ->assertJsonPath('data.uncounted_shifts', null);
    }

    public function test_the_summary_covers_only_the_branches_asked_for_and_open_to_the_user(): void
    {
        $this->checkIn([
            'branch_id' => $this->otherBranch->id,
            'vehicle_id' => null,
            'plate_number' => '777',
            'vehicle_size_id' => $this->sedan->id,
            'staff_ids' => [$this->owner->id],
        ], $this->owner)->assertCreated();
        $this->checkIn()->assertCreated();
        Sanctum::actingAs($this->owner);

        $this->getJson("/api/v1/dashboard?branch_id={$this->branch->id}")->assertOk()->assertJsonPath('data.operations.total', 1);
        $this->getJson('/api/v1/dashboard')->assertOk()->assertJsonPath('data.operations.total', 2);

        Sanctum::actingAs($this->cashier);
        $this->getJson('/api/v1/dashboard')->assertOk()->assertJsonPath('data.operations.total', 1);
        $this->getJson("/api/v1/dashboard?branch_id={$this->otherBranch->id}")->assertForbidden();
    }
}
