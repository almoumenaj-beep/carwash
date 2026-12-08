<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Each material is costed to its own expense category, so a purchase becomes one expense per category of
     * the materials bought. The expense now points at its purchase instead of the purchase at its one expense.
     * A material takes the category of the latest purchase it was on.
     */
    public function up(): void
    {
        Schema::table('inventory_items', function (Blueprint $table) {
            $table->foreignUuid('expense_category_id')->nullable()->after('unit')->constrained()->nullOnDelete();
        });

        Schema::table('expenses', function (Blueprint $table) {
            $table->foreignUuid('purchase_id')->nullable()->constrained()->nullOnDelete();
        });

        DB::table('purchases')->whereNotNull('expense_id')->orderBy('id')->each(function (object $purchase): void {
            DB::table('expenses')->where('id', $purchase->expense_id)->update(['purchase_id' => $purchase->id]);
        });

        DB::table('inventory_items')->orderBy('id')->each(function (object $item): void {
            $categoryId = DB::table('purchase_lines')
                ->join('purchases', 'purchases.id', '=', 'purchase_lines.purchase_id')
                ->join('expenses', 'expenses.id', '=', 'purchases.expense_id')
                ->where('purchase_lines.inventory_item_id', $item->id)
                ->orderByDesc('purchases.purchased_on')
                ->orderByDesc('purchases.created_at')
                ->value('expenses.expense_category_id');

            if ($categoryId !== null) {
                DB::table('inventory_items')->where('id', $item->id)->update(['expense_category_id' => $categoryId]);
            }
        });

        Schema::table('purchases', function (Blueprint $table) {
            $table->dropConstrainedForeignId('expense_id');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('purchases', function (Blueprint $table) {
            $table->foreignUuid('expense_id')->nullable()->constrained()->nullOnDelete();
        });

        DB::table('expenses')->whereNotNull('purchase_id')->orderBy('id')->each(function (object $expense): void {
            DB::table('purchases')->where('id', $expense->purchase_id)->update(['expense_id' => $expense->id]);
        });

        Schema::table('expenses', function (Blueprint $table) {
            $table->dropConstrainedForeignId('purchase_id');
        });

        Schema::table('inventory_items', function (Blueprint $table) {
            $table->dropConstrainedForeignId('expense_category_id');
        });
    }
};
