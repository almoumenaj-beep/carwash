<?php

namespace App\Http\Controllers\Concerns;

use App\Domain\Identity\Enums\Permission;
use App\Domain\Platform\Models\Branch;
use Carbon\CarbonImmutable;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\ValidationException;

/**
 * The branches and period a report over time covers: `branch_id` (default every branch the user works in) and
 * `from`–`to` as `Y-m-d` in the car wash's time zone (default this month so far, at most a year).
 */
trait ResolvesReportPeriod
{
    /**
     * @return array{0: list<string>, 1: CarbonImmutable, 2: CarbonImmutable}
     *
     * @throws ValidationException
     */
    protected function reportPeriod(Request $request, Permission $permission): array
    {
        Gate::authorize($permission->value);

        $request->validate([
            'branch_id' => ['sometimes', 'nullable', 'uuid'],
            'from' => ['sometimes', 'nullable', 'date_format:Y-m-d'],
            'to' => ['sometimes', 'nullable', 'date_format:Y-m-d', 'after_or_equal:from'],
        ]);

        $user = $request->user();
        if ($request->filled('branch_id')) {
            $branch = Branch::query()->findOrFail($request->input('branch_id'));
            Gate::authorize('view', $branch);
            $branchIds = [$branch->id];
        } else {
            $branchIds = $user->accessibleBranches()->modelKeys();
        }

        $timezone = $user->tenant->timezone;
        $today = CarbonImmutable::now($timezone)->startOfDay();
        $from = $request->filled('from') ? CarbonImmutable::createFromFormat('Y-m-d', $request->input('from'), $timezone)->startOfDay() : $today->startOfMonth();
        $to = $request->filled('to') ? CarbonImmutable::createFromFormat('Y-m-d', $request->input('to'), $timezone)->startOfDay() : $today;

        if ($from->addYear()->lte($to)) {
            throw ValidationException::withMessages(['to' => __('The report covers a year at most.')]);
        }

        return [$branchIds, $from, $to];
    }
}
