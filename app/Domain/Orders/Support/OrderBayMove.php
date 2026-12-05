<?php

namespace App\Domain\Orders\Support;

use App\Domain\Orders\Enums\OrderStatus;
use App\Domain\Orders\Models\Order;
use App\Domain\Orders\Models\OrderItem;
use App\Domain\Platform\Models\Bay;
use App\Domain\Platform\Support\BayRouting;
use Illuminate\Support\Collection;

/**
 * Where a car being worked on goes when its bay cannot finish it, e.g. from the washing bay to the
 * polishing bay. Worked out from the services on the order (a package's services one by one).
 */
class OrderBayMove
{
    /**
     * The relations [next] reads, for eager loading.
     *
     * @var list<string>
     */
    public const RELATIONS = ['items.service.category', 'bay.serviceCategories', 'branch.bays.serviceCategories'];

    /**
     * @return array{category_name: string, bays: Collection<int, Bay>}|null
     */
    public function next(Order $order): ?array
    {
        if ($order->status !== OrderStatus::InProgress || $order->bay_id === null) {
            return null;
        }

        $order->loadMissing(self::RELATIONS);

        $categories = $order->items
            ->reject(fn (OrderItem $item) => $item->is_addon || $item->is_package || $item->service->is_addon)
            ->map(fn (OrderItem $item) => $item->service->category)
            ->filter()
            ->unique('id')
            ->sortBy([['sort_order', 'asc'], ['name', 'asc']])
            ->values();

        $bays = $order->branch->bays->sortBy([['sort_order', 'asc'], ['name', 'asc']])->values();
        $next = (new BayRouting($bays))->next($order->bay, $categories->pluck('id')->all());

        return $next === null
            ? null
            : ['category_name' => $categories->firstWhere('id', $next['category_id'])->name, 'bays' => $next['bays']];
    }
}
