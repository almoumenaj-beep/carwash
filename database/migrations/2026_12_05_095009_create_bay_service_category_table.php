<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * The kinds of work a bay takes (washing, polishing…). A bay with none takes every kind.
     */
    public function up(): void
    {
        Schema::create('bay_service_category', function (Blueprint $table) {
            $table->foreignUuid('bay_id')->constrained()->cascadeOnDelete();
            $table->foreignUuid('service_category_id')->constrained()->cascadeOnDelete();

            $table->primary(['bay_id', 'service_category_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('bay_service_category');
    }
};
