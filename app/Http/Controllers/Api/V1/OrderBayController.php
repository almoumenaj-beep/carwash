<?php

namespace App\Http\Controllers\Api\V1;

use App\Domain\Orders\Actions\MoveToNextBay;
use App\Domain\Orders\Models\Order;
use App\Http\Controllers\Controller;
use App\Http\Requests\MoveOrderBayRequest;
use App\Http\Resources\OrderResource;

class OrderBayController extends Controller
{
    /**
     * Move a car being worked on to the bay for the rest of its work (`next_bay` on the order).
     */
    public function store(MoveOrderBayRequest $request, Order $order, MoveToNextBay $moveToNextBay): OrderResource
    {
        $moveToNextBay->handle($request->user(), $order, $request->validated('bay_id'));

        return OrderResource::make($order->refresh()->load([...OrderController::RELATIONS, 'statusHistory.user', 'qualityChecks.checker']));
    }
}
