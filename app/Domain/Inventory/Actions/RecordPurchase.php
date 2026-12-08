<?php

namespace App\Domain\Inventory\Actions;

use App\Domain\Expenses\Actions\RecordExpense;
use App\Domain\Expenses\Models\ExpenseCategory;
use App\Domain\Inventory\Enums\StockMovementReason;
use App\Domain\Inventory\Models\InventoryItem;
use App\Domain\Inventory\Models\Purchase;
use App\Domain\Inventory\Support\Quantity;
use App\Domain\Inventory\Support\StockLedger;
use App\Domain\Platform\Audit\AuditTrail;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * Records materials bought and received at a branch: stock goes up, each material's cost becomes the
 * price just paid, and the purchase is recorded as expenses — one per expense category of the materials
 * bought, paid or owed to the supplier when no payment method is given.
 */
class RecordPurchase
{
    public function __construct(
        private StockLedger $ledger,
        private RecordExpense $recordExpense,
        private AuditTrail $auditTrail,
    ) {}

    /**
     * @param  array{branch_id: string, supplier_id?: ?string, expense_category_id?: ?string, payment_method?: ?string, purchased_on?: ?string, note?: ?string, lines: list<array{inventory_item_id: string, quantity: int|float|string, unit_cost: int}>}  $data
     *
     * @throws ValidationException
     */
    public function handle(User $actor, array $data): Purchase
    {
        $purchasedOn = $data['purchased_on'] ?? CarbonImmutable::now($actor->tenant->timezone)->toDateString();
        $lines = array_map(function (array $line): array {
            $quantity = Quantity::toMilli($line['quantity']);

            return [
                'inventory_item_id' => $line['inventory_item_id'],
                'quantity_milli' => $quantity,
                'unit_cost' => (int) $line['unit_cost'],
                'line_total' => intdiv(2 * $quantity * (int) $line['unit_cost'] + 1000, 2000),
            ];
        }, $data['lines']);

        return DB::transaction(function () use ($actor, $data, $purchasedOn, $lines): Purchase {
            $total = array_sum(array_column($lines, 'line_total'));

            $purchase = new Purchase;
            $purchase->forceFill([
                'branch_id' => $data['branch_id'],
                'supplier_id' => $data['supplier_id'] ?? null,
                'purchased_on' => $purchasedOn,
                'total' => $total,
                'note' => $data['note'] ?? null,
                'created_by' => $actor->id,
            ])->save();
            $purchase->lines()->createMany($lines);

            foreach ($lines as $line) {
                $this->ledger->move($data['branch_id'], $line['inventory_item_id'], $line['quantity_milli'], StockMovementReason::Purchase, $actor->id, [
                    'purchase_id' => $purchase->id,
                ]);
                InventoryItem::query()->whereKey($line['inventory_item_id'])->update(['unit_cost' => $line['unit_cost']]);
            }

            foreach ($this->totalsByCategory($lines, $data['expense_category_id'] ?? null) as $categoryId => $amount) {
                $expense = $this->recordExpense->handle($actor, [
                    'branch_id' => $data['branch_id'],
                    'expense_category_id' => $categoryId,
                    'supplier_id' => $data['supplier_id'] ?? null,
                    'amount' => $amount,
                    'spent_on' => $purchasedOn,
                    'description' => $data['note'] ?? __('Materials purchase'),
                    'payment_method' => $data['payment_method'] ?? null,
                ]);
                $expense->forceFill(['purchase_id' => $purchase->id])->save();
            }

            $this->auditTrail->record('purchase.recorded', $purchase, $actor, 'Purchase recorded', ['total' => $total, 'lines' => count($lines)]);

            return $purchase;
        });
    }

    /**
     * What the purchase cost per expense category: each line goes to its material's category, else to the
     * one given with the purchase, else to the materials category. A free purchase is still recorded, at 1.
     *
     * @param  list<array{inventory_item_id: string, line_total: int}>  $lines
     * @return array<string, int>
     */
    private function totalsByCategory(array $lines, ?string $fallbackCategoryId): array
    {
        $categories = InventoryItem::query()->whereKey(array_column($lines, 'inventory_item_id'))->pluck('expense_category_id', 'id');
        $totals = [];

        foreach ($lines as $line) {
            $categoryId = $categories[$line['inventory_item_id']] ?? $fallbackCategoryId ?? self::suppliesCategory()->id;
            $totals[$categoryId] = ($totals[$categoryId] ?? 0) + $line['line_total'];
        }

        $paid = array_filter($totals, fn (int $amount) => $amount > 0);

        return $paid !== [] ? $paid : [array_key_first($totals) => 1];
    }

    /**
     * The category materials are bought under, made when the car wash has none.
     */
    public static function suppliesCategory(): ExpenseCategory
    {
        $supplies = ExpenseCategory::query()
            ->where('is_active', true)
            ->orderBy('sort_order')
            ->get()
            ->first(fn (ExpenseCategory $category) => str_contains($category->name, 'مواد') || str_contains(strtolower($category->name), 'suppl'));

        return $supplies ?? ExpenseCategory::query()->create([
            'name' => app()->getLocale() === 'ar' ? 'مواد غسيل وتلميع' : 'Washing and polishing supplies',
            'sort_order' => (int) ExpenseCategory::query()->max('sort_order') + 1,
        ]);
    }
}
