<?php

namespace App\Domain\Orders\Actions;

use App\Domain\Orders\Models\Order;
use App\Domain\Orders\Support\OrderAssignments;
use App\Domain\Orders\Support\OrderBayMove;
use App\Domain\Platform\Audit\AuditTrail;
use App\Domain\Platform\Models\Bay;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * Moves a car being worked on to the bay for the rest of its work, freeing the one it leaves.
 * The car stays in progress; it waits where it is while the other bay is busy.
 */
class MoveToNextBay
{
    public function __construct(
        private OrderBayMove $bayMove,
        private OrderAssignments $assignments,
        private AuditTrail $auditTrail,
    ) {}

    /**
     * @throws ValidationException
     */
    public function handle(User $actor, Order $order, string $bayId): Order
    {
        $next = $this->bayMove->next($order);
        $bay = $next === null ? null : $next['bays']->firstWhere('id', $bayId);

        if ($bay === null) {
            throw ValidationException::withMessages(['bay_id' => __('The car cannot be moved to this bay.')]);
        }

        return DB::transaction(function () use ($actor, $order, $bay): Order {
            Bay::query()->whereKey($bay->id)->lockForUpdate()->first();
            $this->assignments->ensureBayIsFree($order, $bay->id);

            $from = $order->bay->name;
            $order->bay_id = $bay->id;
            $order->save();

            $this->auditTrail->record('order.bay_moved', $order, $actor, 'Car moved to another bay', ['from' => $from, 'to' => $bay->name]);

            return $order;
        });
    }
}
