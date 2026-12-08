<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * A car goes to ready when its wash is done, without a quality check.
     */
    public function up(): void
    {
        Schema::dropIfExists('order_quality_checks');
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::create('order_quality_checks', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('tenant_id');
            $table->foreignUuid('order_id')->constrained()->cascadeOnDelete();
            $table->foreignUuid('checked_by')->constrained('users');
            $table->boolean('passed');
            $table->json('results');
            $table->timestamp('created_at')->useCurrent();

            $table->foreign('tenant_id')->references('id')->on('tenants');
        });
    }
};
