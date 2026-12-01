<?php

namespace App\Http\Controllers\Api\V1;

use App\Domain\Platform\Models\Branch;
use App\Domain\Reports\Queries\HomeDashboard;
use App\Http\Controllers\Controller;
use Carbon\CarbonImmutable;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class DashboardController extends Controller
{
    /**
     * The home screen's summary at a branch, or at every branch the user works in when `branch_id` is
     * left out. Open to all staff; each part is left out (null) for those without its permission.
     */
    public function __invoke(Request $request, HomeDashboard $homeDashboard): JsonResponse
    {
        $request->validate(['branch_id' => ['sometimes', 'nullable', 'uuid']]);

        $user = $request->user();

        if ($request->filled('branch_id')) {
            $branch = Branch::query()->findOrFail($request->input('branch_id'));
            Gate::authorize('view', $branch);
            $branchIds = [$branch->id];
        } else {
            $branchIds = $user->accessibleBranches()->modelKeys();
        }

        return response()->json(['data' => [
            'branch_id' => $request->input('branch_id'),
            ...$homeDashboard->for($user, $branchIds, CarbonImmutable::now($user->tenant->timezone)),
        ]]);
    }
}
