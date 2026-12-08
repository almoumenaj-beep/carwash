<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Daily wages earned but not paid yet: they add up over the month and are paid with its payroll.
     * A wage paid on the day is an expense instead.
     */
    public function up(): void
    {
        Schema::create('owed_wages', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('tenant_id');
            $table->foreignUuid('user_id')->constrained()->cascadeOnDelete();
            $table->date('worked_on');
            $table->unsignedBigInteger('amount');
            $table->foreignUuid('recorded_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();

            $table->foreign('tenant_id')->references('id')->on('tenants');
            $table->index(['tenant_id', 'worked_on']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('owed_wages');
    }
};
