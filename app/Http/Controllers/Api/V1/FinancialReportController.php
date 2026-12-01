<?php

namespace App\Http\Controllers\Api\V1;

use App\Domain\Identity\Enums\Permission;
use App\Domain\Reports\Queries\CashFlow;
use App\Domain\Reports\Queries\ProfitAndLoss;
use App\Http\Controllers\Concerns\ResolvesReportPeriod;
use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Profit and loss, and cash flow, over a period (`from`–`to`, default this month so far, at most a year)
 * at a branch, or at every branch the user works in when `branch_id` is left out. Needs reports.profit.
 */
class FinancialReportController extends Controller
{
    use ResolvesReportPeriod;

    public function profitAndLoss(Request $request, ProfitAndLoss $profitAndLoss): JsonResponse
    {
        [$branchIds, $from, $to] = $this->reportPeriod($request, Permission::ReportsProfit);

        return response()->json(['data' => ['branch_id' => $request->input('branch_id'), ...$profitAndLoss->for($branchIds, $from, $to)]]);
    }

    public function cashFlow(Request $request, CashFlow $cashFlow): JsonResponse
    {
        [$branchIds, $from, $to] = $this->reportPeriod($request, Permission::ReportsProfit);

        return response()->json(['data' => ['branch_id' => $request->input('branch_id'), ...$cashFlow->for($branchIds, $from, $to)]]);
    }
}
