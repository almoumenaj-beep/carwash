<?php

namespace App\Domain\Reports\Queries;

use App\Domain\Sales\Models\CashShift;
use App\Domain\Sales\Models\Invoice;
use App\Domain\Sales\Models\Refund;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Support\Collection;

/**
 * Whether the money is sound over a period: the drawers counted short or over (and those never counted), and
 * the discounts and refunds given, by whom and why. Shifts count on the day they closed, discounts on the day
 * the invoice was issued, refunds on the day the money was given back. Amounts are in minor units (BHD: fils).
 */
class CashControl
{
    /** Most shifts, discounts and refunds listed one by one; the totals cover them all. */
    private const LISTED = 30;

    /**
     * @param  list<string>  $branchIds
     * @return array<string, mixed>
     */
    public function for(array $branchIds, CarbonImmutable $from, CarbonImmutable $to): array
    {
        $start = $from->startOfDay()->utc();
        $end = $to->startOfDay()->addDay()->utc();

        return [
            'from' => $from->toDateString(),
            'to' => $to->toDateString(),
            'drawers' => $this->drawers($branchIds, $start, $end, $from->getTimezone()),
            'discounts' => $this->discounts($branchIds, $start, $end, $from->getTimezone()),
            'refunds' => $this->refunds($branchIds, $start, $end, $from->getTimezone()),
        ];
    }

    /**
     * The shifts closed in the period: how many were counted, the cash missing and the cash over, and the
     * shifts that did not match or were never counted, largest difference first.
     *
     * @param  list<string>  $branchIds
     * @return array<string, mixed>
     */
    private function drawers(array $branchIds, CarbonImmutable $start, CarbonImmutable $end, \DateTimeZone $timezone): array
    {
        $shifts = CashShift::query()
            ->whereIn('branch_id', $branchIds)
            ->whereNotNull('closed_at')
            ->where('closed_at', '>=', $start)
            ->where('closed_at', '<', $end)
            ->with(['branch', 'opener', 'closer'])
            ->get();

        $counted = $shifts->whereNotNull('counted_cash');
        $flagged = $shifts
            ->filter(fn (CashShift $shift) => $shift->counted_cash === null || $shift->variance !== 0)
            ->sortByDesc(fn (CashShift $shift) => $shift->counted_cash === null ? PHP_INT_MAX : abs((int) $shift->variance))
            ->take(self::LISTED);

        return [
            'closed' => $shifts->count(),
            'counted' => $counted->count(),
            'uncounted' => $shifts->count() - $counted->count(),
            'short' => (int) -$counted->where('variance', '<', 0)->sum('variance'),
            'over' => (int) $counted->where('variance', '>', 0)->sum('variance'),
            'shifts' => $flagged
                ->map(fn (CashShift $shift) => [
                    'id' => $shift->id,
                    'branch_name' => $shift->branch->name,
                    'opened_by' => $shift->opener->name,
                    'closed_by' => $shift->closer?->name,
                    'closed_at' => $shift->closed_at->setTimezone($timezone)->toIso8601String(),
                    'expected_cash' => $shift->expected_cash,
                    'counted_cash' => $shift->counted_cash,
                    'variance' => $shift->variance,
                    'note' => $shift->close_note,
                ])
                ->values()
                ->all(),
        ];
    }

    /**
     * The discounts given on invoices issued in the period, in total and by the staff member who gave them,
     * with the largest listed with their reason.
     *
     * @param  list<string>  $branchIds
     * @return array<string, mixed>
     */
    private function discounts(array $branchIds, CarbonImmutable $start, CarbonImmutable $end, \DateTimeZone $timezone): array
    {
        $invoices = Invoice::query()
            ->whereIn('branch_id', $branchIds)
            ->where('issued_at', '>=', $start)
            ->where('issued_at', '<', $end)
            ->where('discount_total', '>', 0)
            ->with(['issuer', 'customer'])
            ->get();

        return [
            'count' => $invoices->count(),
            'total' => (int) $invoices->sum('discount_total'),
            'by_user' => $this->byUser($invoices, fn (Invoice $invoice) => $invoice->issuer, fn (Invoice $invoice) => $invoice->discount_total),
            'largest' => $invoices
                ->sortByDesc('discount_total')
                ->take(self::LISTED)
                ->map(fn (Invoice $invoice) => [
                    'id' => $invoice->id,
                    'at' => $invoice->issued_at->setTimezone($timezone)->toIso8601String(),
                    'by' => $invoice->issuer->name,
                    'amount' => $invoice->discount_total,
                    'before' => $invoice->subtotal,
                    'reason' => $invoice->discount_reason,
                    'customer' => $invoice->customer?->name,
                ])
                ->values()
                ->all(),
        ];
    }

    /**
     * The money given back in the period, in total and by the staff member who gave it, with the largest
     * listed with their reason.
     *
     * @param  list<string>  $branchIds
     * @return array<string, mixed>
     */
    private function refunds(array $branchIds, CarbonImmutable $start, CarbonImmutable $end, \DateTimeZone $timezone): array
    {
        $refunds = Refund::query()
            ->whereIn('branch_id', $branchIds)
            ->where('created_at', '>=', $start)
            ->where('created_at', '<', $end)
            ->with('creator')
            ->get();

        return [
            'count' => $refunds->count(),
            'total' => (int) $refunds->sum('amount'),
            'by_user' => $this->byUser($refunds, fn (Refund $refund) => $refund->creator, fn (Refund $refund) => $refund->amount),
            'largest' => $refunds
                ->sortByDesc('amount')
                ->take(self::LISTED)
                ->map(fn (Refund $refund) => [
                    'id' => $refund->id,
                    'at' => $refund->created_at->setTimezone($timezone)->toIso8601String(),
                    'by' => $refund->creator->name,
                    'amount' => $refund->amount,
                    'reason' => $refund->reason,
                ])
                ->values()
                ->all(),
        ];
    }

    /**
     * How many and how much per staff member, the most first.
     *
     * @template TModel
     *
     * @param  Collection<int, TModel>  $records
     * @param  callable(TModel): User  $user
     * @param  callable(TModel): int  $amount
     * @return list<array{id: string, name: string, count: int, amount: int}>
     */
    private function byUser(Collection $records, callable $user, callable $amount): array
    {
        return $records
            ->groupBy(fn ($record) => $user($record)->id)
            ->map(fn (Collection $group) => [
                'id' => $user($group->first())->id,
                'name' => $user($group->first())->name,
                'count' => $group->count(),
                'amount' => (int) $group->sum($amount),
            ])
            ->sortByDesc('amount')
            ->values()
            ->all();
    }
}
