<?php

namespace App\Domain\Platform\Models;

use App\Domain\Platform\Enums\TenantStatus;
use App\Models\User;
use Database\Factories\TenantFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\UseFactory;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;
use NumberFormatter;

/**
 * A car wash business subscribed to the platform. Every operational record belongs to one tenant.
 */
#[Fillable(['name', 'slug', 'locale', 'currency', 'timezone', 'vat_rate_bps', 'prices_include_vat', 'vat_number', 'appointment_grace_minutes', 'queue_delay_minutes', 'points_enabled', 'points_earn_amount', 'points_redeem_points', 'points_redeem_value', 'points_expiry_months', 'memberships_enabled', 'message_templates', 'social_links'])]
#[UseFactory(TenantFactory::class)]
class Tenant extends Model
{
    /** @use HasFactory<TenantFactory> */
    use HasFactory, HasUuids, SoftDeletes;

    /**
     * Words that can not be a car wash's address, because the car wash's public page lives at the site's root
     * (/goldenshine) and these are the site's own paths.
     *
     * @var list<string>
     */
    public const RESERVED_SLUGS = [
        'api', 'app', 'w', 'up', 'admin', 'login', 'logout', 'storage', 'build', 'vendor', 'assets',
        'static', 'public', 'index', 'health', 'docs', 'sanctum', 'horizon', 'telescope',
    ];

    /**
     * Mirrors the database defaults so a freshly created tenant is usable before it is refreshed.
     *
     * @var array<string, mixed>
     */
    protected $attributes = [
        'status' => 'active',
        'locale' => 'ar',
        'vat_rate_bps' => 1000,
        'prices_include_vat' => true,
        'appointment_grace_minutes' => 30,
        'queue_delay_minutes' => 20,
        'points_enabled' => false,
        'memberships_enabled' => false,
        'points_earn_amount' => 1000,
        'points_redeem_points' => 100,
        'points_redeem_value' => 2000,
    ];

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'status' => TenantStatus::class,
            'vat_rate_bps' => 'integer',
            'prices_include_vat' => 'boolean',
            'appointment_grace_minutes' => 'integer',
            'queue_delay_minutes' => 'integer',
            'points_enabled' => 'boolean',
            'memberships_enabled' => 'boolean',
            'message_templates' => 'array',
            'social_links' => 'array',
            'points_earn_amount' => 'integer',
            'points_redeem_points' => 'integer',
            'points_redeem_value' => 'integer',
            'points_expiry_months' => 'integer',
        ];
    }

    public function isActive(): bool
    {
        return $this->status === TenantStatus::Active;
    }

    /**
     * The VAT rate as a percentage, e.g. 10.0.
     */
    public function vatRatePercent(): float
    {
        return $this->vat_rate_bps / 100;
    }

    /**
     * Decimal places of the tenant's currency (3 for BHD: 1 dinar = 1000 fils), per ISO 4217.
     */
    public function currencyDecimals(): int
    {
        return (new NumberFormatter("en@currency={$this->currency}", NumberFormatter::CURRENCY))
            ->getAttribute(NumberFormatter::FRACTION_DIGITS);
    }

    /**
     * Branches are tenant-scoped, so this relation is only usable while this tenant is the current tenant.
     *
     * @return HasMany<Branch, $this>
     */
    public function branches(): HasMany
    {
        return $this->hasMany(Branch::class);
    }

    /**
     * @return HasMany<User, $this>
     */
    public function users(): HasMany
    {
        return $this->hasMany(User::class);
    }
}
