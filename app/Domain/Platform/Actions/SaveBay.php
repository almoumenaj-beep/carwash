<?php

namespace App\Domain\Platform\Actions;

use App\Domain\Platform\Audit\AuditTrail;
use App\Domain\Platform\Models\Bay;
use App\Domain\Platform\Models\Branch;
use App\Models\User;
use Illuminate\Support\Arr;

/**
 * Adds a bay to a branch or edits one. New bays go to the end of the branch's list unless placed explicitly.
 */
class SaveBay
{
    public function __construct(private AuditTrail $auditTrail) {}

    /**
     * @param  array{name?: string, sort_order?: int, is_active?: bool, service_category_ids?: list<string>}  $data
     */
    public function create(User $actor, Branch $branch, array $data): Bay
    {
        $bay = $branch->bays()->create([
            'sort_order' => ($branch->bays()->max('sort_order') ?? -1) + 1,
            ...Arr::except($data, 'service_category_ids'),
        ]);
        $bay->serviceCategories()->sync($data['service_category_ids'] ?? []);

        $this->auditTrail->record('bay.created', $bay, $actor, 'Bay added', ['name' => $bay->name, 'branch_id' => $branch->id]);

        return $bay;
    }

    /**
     * @param  array{name?: string, sort_order?: int, is_active?: bool, service_category_ids?: list<string>}  $data
     */
    public function update(User $actor, Bay $bay, array $data): Bay
    {
        $bay->fill(Arr::except($data, 'service_category_ids'));
        $changes = array_keys($bay->getDirty());
        $bay->save();

        if (array_key_exists('service_category_ids', $data)) {
            $synced = $bay->serviceCategories()->sync($data['service_category_ids']);
            if ($synced['attached'] !== [] || $synced['detached'] !== []) {
                $changes[] = 'service_category_ids';
            }
        }

        if ($changes !== []) {
            $this->auditTrail->record('bay.updated', $bay, $actor, 'Bay updated', ['changed' => $changes]);
        }

        return $bay;
    }
}
