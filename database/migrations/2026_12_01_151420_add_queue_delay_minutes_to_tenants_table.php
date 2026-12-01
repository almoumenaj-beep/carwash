<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * How long a car may stay in one stage of the queue (waiting, washing, ready) before it counts as delayed,
     * on the queue and on the home dashboard. Set by the owner; 20 minutes was the fixed value before.
     */
    public function up(): void
    {
        Schema::table('tenants', function (Blueprint $table) {
            $table->unsignedSmallInteger('queue_delay_minutes')->default(20)->after('appointment_grace_minutes');
        });
    }

    public function down(): void
    {
        Schema::table('tenants', function (Blueprint $table) {
            $table->dropColumn('queue_delay_minutes');
        });
    }
};
