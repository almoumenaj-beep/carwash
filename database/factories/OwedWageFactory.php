<?php

namespace Database\Factories;

use App\Domain\Platform\Models\Tenant;
use App\Domain\Platform\Tenancy\TenantContext;
use App\Domain\Staff\Models\OwedWage;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<OwedWage>
 */
class OwedWageFactory extends Factory
{
    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'tenant_id' => fn () => app(TenantContext::class)->id() ?? Tenant::factory(),
            'user_id' => User::factory(),
            'worked_on' => now()->toDateString(),
            'amount' => fake()->numberBetween(5, 20) * 1000,
        ];
    }
}
