<?php

namespace App\Http\Controllers\Api\V1;

use App\Domain\Platform\Support\AppVersion;
use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;

class VersionController extends Controller
{
    /**
     * The version of the running code, for the footer of the sign-in and home screens. Public.
     */
    public function __invoke(AppVersion $appVersion): JsonResponse
    {
        return response()->json(['data' => $appVersion->describe()]);
    }
}
