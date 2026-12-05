<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * The stretches of a booked visit, in order, each with the kind of work and its minutes, so the place
     * is held on the right bay. Null on older bookings; worked out from their services instead.
     */
    public function up(): void
    {
        Schema::table('appointments', function (Blueprint $table) {
            $table->json('bay_segments')->nullable()->after('ends_at');
        });
    }

    public function down(): void
    {
        Schema::table('appointments', function (Blueprint $table) {
            $table->dropColumn('bay_segments');
        });
    }
};
