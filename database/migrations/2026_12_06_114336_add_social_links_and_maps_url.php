<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * How customers reach the car wash: its social accounts (per platform, a link or a username) and, per
     * branch, a link to its place on the map. Both are shown on the public customer page.
     */
    public function up(): void
    {
        Schema::table('tenants', function (Blueprint $table) {
            $table->json('social_links')->nullable();
        });

        Schema::table('branches', function (Blueprint $table) {
            $table->string('maps_url', 500)->nullable()->after('address');
        });
    }

    public function down(): void
    {
        Schema::table('tenants', function (Blueprint $table) {
            $table->dropColumn('social_links');
        });

        Schema::table('branches', function (Blueprint $table) {
            $table->dropColumn('maps_url');
        });
    }
};
