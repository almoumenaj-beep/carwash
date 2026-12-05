<?php

namespace App\Domain\Reports\Queries;

use App\Domain\Orders\Enums\OrderStatus;
use App\Domain\Orders\Models\Order;
use Carbon\CarbonImmutable;
use Carbon\CarbonInterface;

/**
 * How the wash ran over a period, for the cars checked in then: how many came, were handed over or cancelled,
 * the average minutes in each stage (waiting for the wash, washing with its quality check, ready until handed
 * over), and how many handed-over cars stayed in some stage past its delay limit (see Order::delayLimitMinutes). The stage that takes
 * longest is where the wash is held up.
 */
class OperationsReport
{
    /**
     * @param  list<string>  $branchIds
     * @return array<string, mixed>
     */
    public function for(array $branchIds, CarbonImmutable $from, CarbonImmutable $to, int $delayMinutes): array
    {
        $orders = Order::query()
            ->whereIn('branch_id', $branchIds)
            ->where('created_at', '>=', $from->startOfDay()->utc())
            ->where('created_at', '<', $to->startOfDay()->addDay()->utc())
            ->get(['id', 'status', 'created_at', 'started_at', 'ready_at', 'delivered_at', 'estimated_minutes']);

        $delivered = $orders->where('status', OrderStatus::Delivered);
        $average = function (string $fromColumn, string $toColumn) use ($orders): ?int {
            $minutes = $orders
                ->filter(fn (Order $order) => $order->{$fromColumn} !== null && $order->{$toColumn} !== null)
                ->map(fn (Order $order) => $this->minutes($order->{$fromColumn}, $order->{$toColumn}));

            return $minutes->isEmpty() ? null : (int) round($minutes->avg());
        };
        $delayed = $delivered->filter(fn (Order $order) => $this->minutes($order->created_at, $order->started_at ?? $order->created_at) >= $delayMinutes
            || $this->minutes($order->started_at ?? $order->created_at, $order->ready_at ?? $order->started_at ?? $order->created_at)
                >= $order->delayLimitMinutes(OrderStatus::InProgress, $delayMinutes)
            || $this->minutes($order->ready_at ?? $order->delivered_at, $order->delivered_at) >= $delayMinutes);

        return [
            'from' => $from->toDateString(),
            'to' => $to->toDateString(),
            'cars' => [
                'checked_in' => $orders->count(),
                'delivered' => $delivered->count(),
                'cancelled' => $orders->where('status', OrderStatus::Cancelled)->count(),
                'in_queue' => $orders->filter(fn (Order $order) => $order->status->isActive())->count(),
            ],
            'average_minutes' => [
                'waiting' => $average('created_at', 'started_at'),
                'washing' => $average('started_at', 'ready_at'),
                'pickup' => $average('ready_at', 'delivered_at'),
                'total' => $average('created_at', 'delivered_at'),
            ],
            'delayed' => $delayed->count(),
            'delayed_bps' => $delivered->isEmpty() ? null : intdiv($delayed->count() * 10000, $delivered->count()),
            'delay_minutes' => $delayMinutes,
        ];
    }

    /**
     * Whole minutes between two moments, never negative.
     */
    private function minutes(CarbonInterface $from, CarbonInterface $to): float
    {
        return max(0, $from->diffInSeconds($to)) / 60;
    }
}
