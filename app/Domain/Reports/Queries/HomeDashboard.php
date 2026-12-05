<?php

namespace App\Domain\Reports\Queries;

use App\Domain\Appointments\Enums\AppointmentStatus;
use App\Domain\Appointments\Models\Appointment;
use App\Domain\Identity\Enums\Permission;
use App\Domain\Inventory\Models\InventoryItem;
use App\Domain\Inventory\Models\InventoryStock;
use App\Domain\Orders\Enums\OrderStatus;
use App\Domain\Orders\Models\Order;
use App\Domain\Sales\Models\CashShift;
use App\Domain\Sales\Models\Invoice;
use App\Models\User;
use Carbon\CarbonImmutable;

/**
 * What the home screen shows at a glance for one or more branches: the cars in the wash now and how many are
 * delayed, today's cars and average wait, today's sales against the same day last week with the last seven
 * days, today's bookings, and what needs someone's attention. Each part is null when the user lacks the
 * permission of the screen it summarises, so the home screen never shows more than those screens would.
 * The day runs midnight to midnight in the car wash's time zone; amounts are in minor units (BHD: fils).
 */
class HomeDashboard
{
    /** Most low-stock materials named; the count covers them all. */
    private const LOW_STOCK_NAMED = 5;

    /**
     * @param  list<string>  $branchIds
     * @return array<string, mixed>
     */
    public function for(User $user, array $branchIds, CarbonImmutable $now): array
    {
        $canSeeOrders = $user->can(Permission::OrdersView->value);
        $canSeeSales = $user->can(Permission::ReportsSales->value);

        return [
            'date' => $now->toDateString(),
            'operations' => $canSeeOrders ? $this->operations($branchIds, $now, $user->tenant->queue_delay_minutes) : null,
            'cars_today' => $canSeeOrders ? $this->carsToday($branchIds, $now) : null,
            'sales' => $canSeeSales ? $this->sales($branchIds, $now) : null,
            'bookings' => $user->can('viewAny', Appointment::class) ? $this->bookings($branchIds, $now) : null,
            'low_stock' => $user->can(Permission::InventoryView->value) ? $this->lowStock($branchIds) : null,
            'uncounted_shifts' => $canSeeSales ? $this->uncountedShifts($branchIds) : null,
        ];
    }

    /**
     * The cars still in the wash by stage; a car is delayed once it has been in its current stage for
     * its limit (see Order::delayLimitMinutes, from the owner's [$delayMinutes]), as on the queue.
     *
     * @param  list<string>  $branchIds
     * @return array{waiting: int, in_progress: int, ready: int, total: int, delayed: int, delay_minutes: int}
     */
    private function operations(array $branchIds, CarbonImmutable $now, int $delayMinutes): array
    {
        $orders = Order::query()
            ->whereIn('branch_id', $branchIds)
            ->whereIn('status', OrderStatus::activeValues())
            ->get(['id', 'status', 'created_at', 'started_at', 'ready_at', 'estimated_minutes']);

        $delayed = $orders->filter(fn (Order $order) => $this->stageStartedAt($order)
            ->lte($now->subMinutes($order->delayLimitMinutes($order->status, $delayMinutes))))->count();
        $count = fn (OrderStatus $status) => $orders->where('status', $status)->count();

        return [
            'waiting' => $count(OrderStatus::Waiting),
            'in_progress' => $count(OrderStatus::InProgress),
            'ready' => $count(OrderStatus::Ready),
            'total' => $orders->count(),
            'delayed' => $delayed,
            'delay_minutes' => $delayMinutes,
        ];
    }

    /**
     * When the order entered the stage it is in now.
     */
    private function stageStartedAt(Order $order): CarbonImmutable
    {
        $at = match ($order->status) {
            OrderStatus::InProgress => $order->started_at ?? $order->created_at,
            OrderStatus::Ready => $order->ready_at ?? $order->created_at,
            default => $order->created_at,
        };

        return CarbonImmutable::instance($at);
    }

    /**
     * Today's check-ins and deliveries, and the average minutes a car checked in today waited in the queue
     * before its wash started (null until one has started).
     *
     * @param  list<string>  $branchIds
     * @return array{checked_in: int, delivered: int, average_wait_minutes: ?int}
     */
    private function carsToday(array $branchIds, CarbonImmutable $now): array
    {
        $orders = Order::query()
            ->whereIn('branch_id', $branchIds)
            ->where('created_at', '>=', $now->startOfDay()->utc())
            ->where('created_at', '<', $now->startOfDay()->addDay()->utc())
            ->get(['id', 'status', 'created_at', 'started_at']);

        $waits = $orders
            ->whereNotNull('started_at')
            ->map(fn (Order $order) => max(0, $order->created_at->diffInSeconds($order->started_at)));

        return [
            'checked_in' => $orders->where('status', '!=', OrderStatus::Cancelled)->count(),
            'delivered' => $orders->where('status', OrderStatus::Delivered)->count(),
            'average_wait_minutes' => $waits->isEmpty() ? null : (int) round($waits->avg() / 60),
        ];
    }

    /**
     * Today's sales, the same weekday last week, and each of the last seven days (oldest first, today last).
     *
     * @param  list<string>  $branchIds
     * @return array{today: int, same_day_last_week: int, last_7_days: list<array{date: string, total: int}>}
     */
    private function sales(array $branchIds, CarbonImmutable $now): array
    {
        $today = $now->startOfDay();
        $from = $today->subDays(7);
        $totals = [];

        for ($day = $from; $day->lte($today); $day = $day->addDay()) {
            $totals[$day->toDateString()] = 0;
        }

        Invoice::query()
            ->whereIn('branch_id', $branchIds)
            ->where('issued_at', '>=', $from->utc())
            ->where('issued_at', '<', $today->addDay()->utc())
            ->get(['issued_at', 'total'])
            ->each(function (Invoice $invoice) use (&$totals, $now): void {
                $totals[$invoice->issued_at->setTimezone($now->getTimezone())->toDateString()] += $invoice->total;
            });

        $lastWeek = $from->toDateString();

        return [
            'today' => $totals[$today->toDateString()],
            'same_day_last_week' => $totals[$lastWeek],
            'last_7_days' => collect($totals)
                ->except($lastWeek)
                ->map(fn (int $total, string $date) => ['date' => $date, 'total' => $total])
                ->values()
                ->all(),
        ];
    }

    /**
     * Today's bookings (not cancelled or missed), those from the website awaiting confirmation, and when the
     * next car that has not arrived yet is due.
     *
     * @param  list<string>  $branchIds
     * @return array{today: int, pending: int, next_at: ?string}
     */
    private function bookings(array $branchIds, CarbonImmutable $now): array
    {
        $appointments = Appointment::query()
            ->whereIn('branch_id', $branchIds)
            ->where('starts_at', '>=', $now->startOfDay()->utc())
            ->where('starts_at', '<', $now->startOfDay()->addDay()->utc())
            ->whereIn('status', [AppointmentStatus::Pending, AppointmentStatus::Booked, AppointmentStatus::CheckedIn])
            ->orderBy('starts_at')
            ->get(['id', 'status', 'starts_at']);

        $next = $appointments->first(
            fn (Appointment $appointment) => in_array($appointment->status, AppointmentStatus::open(), true) && $appointment->starts_at->gte($now),
        );

        return [
            'today' => $appointments->count(),
            'pending' => $appointments->where('status', AppointmentStatus::Pending)->count(),
            'next_at' => $next?->starts_at->setTimezone($now->getTimezone())->toIso8601String(),
        ];
    }

    /**
     * The active materials at or below their minimum stock across the branches, as on the inventory screen.
     *
     * @param  list<string>  $branchIds
     * @return array{count: int, names: list<string>}
     */
    private function lowStock(array $branchIds): array
    {
        $stock = InventoryStock::query()
            ->whereIn('branch_id', $branchIds)
            ->groupBy('inventory_item_id')
            ->selectRaw('inventory_item_id, SUM(quantity_milli) AS quantity_milli')
            ->pluck('quantity_milli', 'inventory_item_id');

        $low = InventoryItem::query()
            ->where('is_active', true)
            ->orderBy('name')
            ->get(['id', 'name', 'min_stock_milli'])
            ->filter(fn (InventoryItem $item) => (int) ($stock[$item->id] ?? 0) <= $item->min_stock_milli);

        return [
            'count' => $low->count(),
            'names' => $low->take(self::LOW_STOCK_NAMED)->pluck('name')->values()->all(),
        ];
    }

    /**
     * Shifts closed automatically whose drawer nobody has counted yet, as on the daily sales report.
     *
     * @param  list<string>  $branchIds
     */
    private function uncountedShifts(array $branchIds): int
    {
        return CashShift::query()
            ->whereIn('branch_id', $branchIds)
            ->where('auto_closed', true)
            ->whereNull('counted_cash')
            ->count();
    }
}
