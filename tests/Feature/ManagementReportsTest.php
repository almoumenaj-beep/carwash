<?php

namespace Tests\Feature;

use App\Domain\Crm\Models\Customer;
use App\Domain\Identity\Enums\DefaultRole;
use App\Domain\Orders\Enums\OrderStatus;
use App\Domain\Orders\Models\Order;
use App\Domain\Sales\Models\CashShift;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\Concerns\BuildsCarWash;
use Tests\TestCase;

class ManagementReportsTest extends TestCase
{
    use BuildsCarWash, RefreshDatabase;

    private User $owner;

    private User $manager;

    protected function setUp(): void
    {
        parent::setUp();

        $this->travelTo(CarbonImmutable::parse('2026-11-03 10:00', 'Asia/Bahrain'));
        $this->buildCarWash();
        $this->owner = $this->createStaff($this->tenant, DefaultRole::Owner);
        $this->manager = $this->createStaff($this->tenant, DefaultRole::BranchManager, [$this->branch]);
    }

    private function at(string $time): void
    {
        $this->travelTo(CarbonImmutable::parse("2026-11-03 {$time}", 'Asia/Bahrain'));
    }

    public function test_cash_control_shows_a_short_drawer_and_the_discounts_and_refunds_given(): void
    {
        $this->pay($this->checkIn()->json('data.id'), extra: ['discount_percent_bps' => 1000, 'discount_reason' => 'Regular'])->assertCreated();
        $refundedInvoice = $this->pay($this->checkIn()->json('data.id'))->assertCreated()->json('data.invoice.id');
        Sanctum::actingAs($this->manager);
        $this->postJson('/api/v1/shifts', ['branch_id' => $this->branch->id, 'opening_float' => 10000])->assertCreated();
        $this->postJson("/api/v1/invoices/{$refundedInvoice}/refund", ['reason' => 'Paid by mistake'])->assertOk();
        $shiftId = $this->inTenant(fn () => CashShift::query()->where('opened_by', $this->cashier->id)->value('id'));
        Sanctum::actingAs($this->cashier);
        $this->postJson("/api/v1/shifts/{$shiftId}/close", ['counted_cash' => 1300, 'note' => 'Short'])->assertOk();
        Sanctum::actingAs($this->owner);

        $this->getJson('/api/v1/reports/cash-control')
            ->assertOk()
            ->assertJsonPath('data.drawers.closed', 1)
            ->assertJsonPath('data.drawers.counted', 1)
            ->assertJsonPath('data.drawers.short', 500)
            ->assertJsonPath('data.drawers.over', 0)
            ->assertJsonPath('data.drawers.shifts.0.variance', -500)
            ->assertJsonPath('data.drawers.shifts.0.opened_by', $this->cashier->name)
            ->assertJsonPath('data.drawers.shifts.0.note', 'Short')
            ->assertJsonPath('data.discounts.count', 1)
            ->assertJsonPath('data.discounts.total', 200)
            ->assertJsonPath('data.discounts.by_user.0.name', $this->cashier->name)
            ->assertJsonPath('data.discounts.largest.0.reason', 'Regular')
            ->assertJsonPath('data.refunds.count', 1)
            ->assertJsonPath('data.refunds.total', 2000)
            ->assertJsonPath('data.refunds.by_user.0.name', $this->manager->name)
            ->assertJsonPath('data.refunds.largest.0.reason', 'Paid by mistake');
    }

    public function test_operations_show_the_minutes_in_each_stage_and_the_cars_held_past_the_delay(): void
    {
        $handedOver = $this->checkIn()->json('data.id');
        $cancelled = $this->checkIn(['vehicle_id' => null, 'plate_number' => '777', 'vehicle_size_id' => $this->sedan->id])->json('data.id');
        $this->checkIn(['vehicle_id' => null, 'plate_number' => '888', 'vehicle_size_id' => $this->sedan->id])->assertCreated();
        $this->moveTo($cancelled, 'cancelled', $this->owner, ['reason' => 'Left'])->assertOk();
        $this->at('10:10');
        $this->moveTo($handedOver, 'in_progress', $this->washer)->assertOk();
        $this->at('10:30');
        $this->moveTo($handedOver, 'ready', $this->washer)->assertOk();
        $this->pay($handedOver)->assertCreated();
        $this->at('10:40');
        $this->moveTo($handedOver, 'delivered', $this->cashier)->assertOk();
        Sanctum::actingAs($this->owner);

        $this->getJson('/api/v1/reports/operations')
            ->assertOk()
            ->assertJsonPath('data.cars.checked_in', 3)
            ->assertJsonPath('data.cars.delivered', 1)
            ->assertJsonPath('data.cars.cancelled', 1)
            ->assertJsonPath('data.cars.in_queue', 1)
            ->assertJsonPath('data.average_minutes.waiting', 10)
            ->assertJsonPath('data.average_minutes.washing', 20)
            ->assertJsonPath('data.average_minutes.pickup', 10)
            ->assertJsonPath('data.average_minutes.total', 40)
            ->assertJsonPath('data.delayed', 1)
            ->assertJsonPath('data.delayed_bps', 10000)
            ->assertJsonPath('data.delay_minutes', 20);
    }

    public function test_customers_show_new_and_returning_the_most_frequent_and_those_not_back(): void
    {
        $this->inTenant(function (): void {
            $regular = $this->customer;
            $newcomer = Customer::factory()->create(['name' => 'Newcomer']);
            $gone = Customer::factory()->create(['name' => 'Gone']);
            $visit = fn (Customer $customer, string $at, OrderStatus $status = OrderStatus::Delivered) => Order::factory()->create([
                'branch_id' => $this->branch->id,
                'customer_id' => $customer->id,
                'status' => $status,
                'created_at' => CarbonImmutable::parse($at, 'Asia/Bahrain')->utc(),
            ]);
            $visit($regular, '2026-10-20 09:00');
            $visit($regular, '2026-11-01 09:00');
            $visit($regular, '2026-11-02 09:00');
            $visit($newcomer, '2026-11-02 11:00');
            $visit($newcomer, '2026-11-02 12:00', OrderStatus::Cancelled);
            $visit($gone, '2026-09-15 09:00');
            Order::factory()->create(['branch_id' => $this->branch->id, 'customer_id' => null, 'created_at' => now()]);
        });
        Sanctum::actingAs($this->owner);

        $this->getJson('/api/v1/reports/customers')
            ->assertOk()
            ->assertJsonPath('data.customers.visited', 2)
            ->assertJsonPath('data.customers.new', 1)
            ->assertJsonPath('data.customers.returning', 1)
            ->assertJsonPath('data.customers.visits', 3)
            ->assertJsonPath('data.customers.without_customer', 1)
            ->assertJsonPath('data.top.0.id', $this->customer->id)
            ->assertJsonPath('data.top.0.visits', 2)
            ->assertJsonPath('data.top.1.name', 'Newcomer')
            ->assertJsonPath('data.lapsed_days', 30)
            ->assertJsonCount(1, 'data.lapsed')
            ->assertJsonPath('data.lapsed.0.name', 'Gone')
            ->assertJsonPath('data.lapsed.0.last_visit_at', '2026-09-15T09:00:00+03:00');
    }

    public function test_the_reports_need_the_sales_reports_permission(): void
    {
        Sanctum::actingAs($this->cashier);

        $this->getJson('/api/v1/reports/cash-control')->assertForbidden();
        $this->getJson('/api/v1/reports/operations')->assertForbidden();
        $this->getJson('/api/v1/reports/customers')->assertForbidden();

        Sanctum::actingAs($this->manager);
        $this->getJson('/api/v1/reports/operations')->assertOk();
        $this->getJson("/api/v1/reports/operations?branch_id={$this->otherBranch->id}")->assertForbidden();
    }
}
