<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    /**
     * A package now takes as long as the services it includes: give the existing packages that time.
     */
    public function up(): void
    {
        $times = DB::table('service_package_items')
            ->join('services', 'services.id', '=', 'service_package_items.service_id')
            ->groupBy('service_package_items.package_id')
            ->selectRaw('service_package_items.package_id, SUM(services.duration_minutes) AS minutes')
            ->pluck('minutes', 'package_id');

        foreach ($times as $packageId => $minutes) {
            DB::table('services')->where('id', $packageId)->update(['duration_minutes' => (int) $minutes]);
        }
    }

    /**
     * Nothing to undo: the old times were not kept.
     */
    public function down(): void
    {
        //
    }
};
