<?php

namespace App\Http\Controllers\Api\V1;

use App\Domain\Identity\Enums\Permission;
use App\Domain\Reports\Queries\CashControl;
use App\Domain\Reports\Queries\CustomersReport;
use App\Domain\Reports\Queries\OperationsReport;
use App\Http\Controllers\Concerns\ResolvesReportPeriod;
use App\Http\Controllers\Controller;
use Carbon\CarbonImmutable;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

/**
 * The owner's reports over a period (`from`–`to`, default this month so far, at most a year) at a branch, or
 * at every branch the user works in when `branch_id` is left out: whether the money is sound, how the wash
 * ran, and who came. Each needs reports.sales; the customers report also customers.view, as it lists phones.
 */
class ManagementReportController extends Controller
{
    use ResolvesReportPeriod;

    /**
     * Drawers counted short or over, and the discounts and refunds given.
     */
    public function cashControl(Request $request, CashControl $cashControl): JsonResponse
    {
        [$branchIds, $from, $to] = $this->reportPeriod($request, Permission::ReportsSales);

        return response()->json(['data' => ['branch_id' => $request->input('branch_id'), ...$cashControl->for($branchIds, $from, $to)]]);
    }

    /**
     * Cars in and out, and the average minutes in each stage.
     */
    public function operations(Request $request, OperationsReport $operationsReport): JsonResponse
    {
        [$branchIds, $from, $to] = $this->reportPeriod($request, Permission::ReportsSales);

        return response()->json(['data' => [
            'branch_id' => $request->input('branch_id'),
            ...$operationsReport->for($branchIds, $from, $to, $request->user()->tenant->queue_delay_minutes),
        ]]);
    }

    /**
     * New and returning customers, the most frequent, and those who have not come back for `lapsed_days`
     * (default 30).
     */
    public function customers(Request $request, CustomersReport $customersReport): JsonResponse
    {
        [$branchIds, $from, $to] = $this->reportPeriod($request, Permission::ReportsSales);
        Gate::authorize(Permission::CustomersView->value);
        $request->validate(['lapsed_days' => ['sometimes', 'integer', 'between:7,365']]);

        return response()->json(['data' => [
            'branch_id' => $request->input('branch_id'),
            ...$customersReport->for(
                $branchIds,
                $from,
                $to,
                CarbonImmutable::now($request->user()->tenant->timezone),
                (int) $request->input('lapsed_days', 30),
            ),
        ]]);
    }
}
