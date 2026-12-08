<?php

namespace App\Domain\Staff\Models;

use App\Domain\Platform\Tenancy\BelongsToTenant;
use App\Models\User;
use Database\Factories\OwedWageFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\UseFactory;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * A day's wage a staff member earned but was not paid yet. The month's owed wages are added to their pay
 * in that month's payroll; a wage paid on the day is recorded as an expense instead.
 */
#[Fillable(['user_id', 'worked_on', 'amount'])]
#[UseFactory(OwedWageFactory::class)]
class OwedWage extends Model
{
    /** @use HasFactory<OwedWageFactory> */
    use BelongsToTenant, HasFactory, HasUuids;

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'worked_on' => 'date',
            'amount' => 'integer',
        ];
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function recorder(): BelongsTo
    {
        return $this->belongsTo(User::class, 'recorded_by');
    }
}
