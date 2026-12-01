<?php

namespace App\Domain\Reports\Queries;

use App\Domain\Crm\Models\Customer;
use App\Domain\Orders\Enums\OrderStatus;
use App\Domain\Orders\Models\Order;
use App\Domain\Sales\Models\Invoice;
use Carbon\CarbonImmutable;
use Illuminate\Support\Collection;

/**
 * Who came over a period at the branches: the customers who visited, new ones and those coming back, the cars
 * checked in without a customer, the most frequent customers with what they spent, and the customers who have
 * not come back for [$lapsedDays] days, most recent first, so staff can invite them back. A visit is an order
 * that was not cancelled; amounts are in minor units (BHD: fils).
 */
class CustomersReport
{
    /** Most frequent customers listed. */
    private const TOP = 10;

    /** Most customers listed as not come back. */
    private const LAPSED = 50;

    /**
     * @param  list<string>  $branchIds
     * @return array<string, mixed>
     */
    public function for(array $branchIds, CarbonImmutable $from, CarbonImmutable $to, CarbonImmutable $now, int $lapsedDays): array
    {
        $start = $from->startOfDay()->utc();
        $end = $to->startOfDay()->addDay()->utc();
        $visits = fn () => Order::query()
            ->whereIn('branch_id', $branchIds)
            ->where('status', '!=', OrderStatus::Cancelled);

        /** @var Collection<string, object{customer_id: string, first_at: string, last_at: string, visits: int}> $lifetime */
        $lifetime = $visits()
            ->whereNotNull('customer_id')
            ->groupBy('customer_id')
            ->selectRaw('customer_id, MIN(created_at) AS first_at, MAX(created_at) AS last_at, COUNT(*) AS visits')
            ->toBase()
            ->get()
            ->keyBy('customer_id');

        $inPeriod = $visits()
            ->whereNotNull('customer_id')
            ->where('created_at', '>=', $start)
            ->where('created_at', '<', $end)
            ->groupBy('customer_id')
            ->selectRaw('customer_id, COUNT(*) AS visits')
            ->toBase()
            ->pluck('visits', 'customer_id')
            ->map(fn ($count) => (int) $count);

        $isNew = fn (string $customerId) => CarbonImmutable::parse($lifetime[$customerId]->first_at, 'UTC')->gte($start);
        $newCount = $inPeriod->keys()->filter($isNew)->count();

        return [
            'from' => $from->toDateString(),
            'to' => $to->toDateString(),
            'customers' => [
                'visited' => $inPeriod->count(),
                'new' => $newCount,
                'returning' => $inPeriod->count() - $newCount,
                'visits' => $inPeriod->sum(),
                'without_customer' => $visits()->whereNull('customer_id')->where('created_at', '>=', $start)->where('created_at', '<', $end)->count(),
            ],
            'top' => $this->top($branchIds, $inPeriod, $start, $end),
            'lapsed_days' => $lapsedDays,
            'lapsed' => $this->lapsed($lifetime, $now->subDays($lapsedDays)->utc(), $now->getTimezone()),
        ];
    }

    /**
     * The customers with the most visits in the period, and what they spent then (refunded invoices left out).
     *
     * @param  list<string>  $branchIds
     * @param  Collection<string, int>  $inPeriod
     * @return list<array{id: string, name: ?string, phone: string, visits: int, spent: int}>
     */
    private function top(array $branchIds, Collection $inPeriod, CarbonImmutable $start, CarbonImmutable $end): array
    {
        $topIds = $inPeriod->sortDesc()->take(self::TOP)->keys();
        $customers = Customer::query()->whereKey($topIds)->get(['id', 'name', 'phone'])->keyBy('id');
        $spent = Invoice::query()
            ->whereIn('branch_id', $branchIds)
            ->whereIn('customer_id', $topIds)
            ->whereNull('refunded_at')
            ->where('issued_at', '>=', $start)
            ->where('issued_at', '<', $end)
            ->groupBy('customer_id')
            ->selectRaw('customer_id, SUM(total) AS spent')
            ->pluck('spent', 'customer_id');

        return $topIds
            ->filter(fn (string $id) => $customers->has($id))
            ->map(fn (string $id) => [
                'id' => $id,
                'name' => $customers[$id]->name,
                'phone' => $customers[$id]->phone,
                'visits' => $inPeriod[$id],
                'spent' => (int) ($spent[$id] ?? 0),
            ])
            ->values()
            ->all();
    }

    /**
     * The customers whose last visit was before [$cutoff], most recent first.
     *
     * @param  Collection<string, object{customer_id: string, first_at: string, last_at: string, visits: int}>  $lifetime
     * @return list<array{id: string, name: ?string, phone: string, visits: int, last_visit_at: string}>
     */
    private function lapsed(Collection $lifetime, CarbonImmutable $cutoff, \DateTimeZone $timezone): array
    {
        $lapsed = $lifetime
            ->filter(fn (object $row) => CarbonImmutable::parse($row->last_at, 'UTC')->lt($cutoff))
            ->sortByDesc('last_at')
            ->take(self::LAPSED);
        $customers = Customer::query()->whereKey($lapsed->keys())->get(['id', 'name', 'phone'])->keyBy('id');

        return $lapsed
            ->filter(fn (object $row) => $customers->has($row->customer_id))
            ->map(fn (object $row) => [
                'id' => $row->customer_id,
                'name' => $customers[$row->customer_id]->name,
                'phone' => $customers[$row->customer_id]->phone,
                'visits' => (int) $row->visits,
                'last_visit_at' => CarbonImmutable::parse($row->last_at, 'UTC')->setTimezone($timezone)->toIso8601String(),
            ])
            ->values()
            ->all();
    }
}
