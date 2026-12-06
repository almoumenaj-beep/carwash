<?php

namespace Tests\Feature;

use App\Domain\Identity\Enums\DefaultRole;
use App\Domain\Platform\Models\Tenant;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\Concerns\InteractsWithTenants;
use Tests\TestCase;

class SettingsApiTest extends TestCase
{
    use InteractsWithTenants, RefreshDatabase;

    private Tenant $tenant;

    protected function setUp(): void
    {
        parent::setUp();

        $this->tenant = $this->createTenantWithRoles();
    }

    public function test_every_staff_member_reads_the_settings_with_bahraini_defaults(): void
    {
        Sanctum::actingAs($this->createStaff($this->tenant, DefaultRole::Washer));

        $this->getJson('/api/v1/settings')
            ->assertOk()
            ->assertJsonPath('data.currency', 'BHD')
            ->assertJsonPath('data.currency_decimals', 3)
            ->assertJsonPath('data.timezone', 'Asia/Bahrain')
            ->assertJsonPath('data.vat_rate', 10)
            ->assertJsonPath('data.prices_include_vat', true)
            ->assertJsonPath('data.appointment_grace_minutes', 30)
            ->assertJsonPath('data.queue_delay_minutes', 20);
    }

    public function test_the_owner_sets_when_a_car_in_the_queue_counts_as_delayed(): void
    {
        Sanctum::actingAs($this->createStaff($this->tenant, DefaultRole::Owner));

        $this->patchJson('/api/v1/settings', ['queue_delay_minutes' => 45])->assertOk()->assertJsonPath('data.queue_delay_minutes', 45);
        $this->patchJson('/api/v1/settings', ['queue_delay_minutes' => null])->assertUnprocessable()->assertJsonValidationErrors('queue_delay_minutes');
        $this->patchJson('/api/v1/settings', ['queue_delay_minutes' => 2])->assertUnprocessable()->assertJsonValidationErrors('queue_delay_minutes');
    }

    public function test_the_owner_saves_the_social_accounts_and_clears_one_by_leaving_it_empty(): void
    {
        Sanctum::actingAs($this->createStaff($this->tenant, DefaultRole::Owner));

        $this->patchJson('/api/v1/settings', ['social_links' => ['instagram' => ' @shinewash ', 'whatsapp' => '+973 3999 1111', 'tiktok' => '']])
            ->assertOk()
            ->assertJsonPath('data.social_links', ['instagram' => '@shinewash', 'whatsapp' => '+973 3999 1111']);
        $this->patchJson('/api/v1/settings', ['social_links' => ['instagram' => '']])
            ->assertOk()
            ->assertJsonPath('data.social_links', []);
    }

    public function test_a_social_account_must_be_a_web_link_or_a_username(): void
    {
        Sanctum::actingAs($this->createStaff($this->tenant, DefaultRole::Owner));

        $this->patchJson('/api/v1/settings', ['social_links' => ['instagram' => 'javascript:alert(1)']])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('social_links.instagram');
        $this->patchJson('/api/v1/settings', ['social_links' => ['whatsapp' => 'call me']])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('social_links.whatsapp');
        $this->patchJson('/api/v1/settings', ['social_links' => ['myspace' => 'x']])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('social_links');
    }

    public function test_the_booking_grace_time_is_set_or_switched_off(): void
    {
        Sanctum::actingAs($this->createStaff($this->tenant, DefaultRole::Owner));

        $this->patchJson('/api/v1/settings', ['appointment_grace_minutes' => 45])->assertOk()->assertJsonPath('data.appointment_grace_minutes', 45);
        $this->patchJson('/api/v1/settings', ['appointment_grace_minutes' => null])->assertOk()->assertJsonPath('data.appointment_grace_minutes', null);
        $this->patchJson('/api/v1/settings', ['appointment_grace_minutes' => 2])->assertUnprocessable()->assertJsonValidationErrors('appointment_grace_minutes');
    }

    public function test_owner_updates_the_settings_and_the_change_is_audited(): void
    {
        $owner = $this->createStaff($this->tenant, DefaultRole::Owner);
        Sanctum::actingAs($owner);

        $this->patchJson('/api/v1/settings', [
            'name' => 'Sparkle Wash',
            'vat_rate' => 12.5,
            'prices_include_vat' => false,
            'vat_number' => '200012345600002',
            'locale' => 'en',
        ])
            ->assertOk()
            ->assertJsonPath('data.name', 'Sparkle Wash')
            ->assertJsonPath('data.vat_rate', 12.5)
            ->assertJsonPath('data.prices_include_vat', false);

        $this->assertSame(1250, $this->tenant->fresh()->vat_rate_bps);
        $this->assertDatabaseHas('activity_log', ['event' => 'settings.updated', 'subject_id' => $this->tenant->id, 'causer_id' => $owner->id]);
    }

    public function test_the_currency_cannot_be_changed_through_settings(): void
    {
        Sanctum::actingAs($this->createStaff($this->tenant, DefaultRole::Owner));

        $this->patchJson('/api/v1/settings', ['currency' => 'USD', 'name' => 'Renamed'])->assertOk();

        $this->assertSame('BHD', $this->tenant->fresh()->currency);
    }

    public function test_settings_values_are_validated(): void
    {
        Sanctum::actingAs($this->createStaff($this->tenant, DefaultRole::Owner));

        $this->patchJson('/api/v1/settings', ['vat_rate' => 150, 'timezone' => 'Mars/Base', 'locale' => 'fr'])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['vat_rate', 'timezone', 'locale']);
    }

    public function test_the_owner_writes_the_message_templates_and_all_staff_read_them(): void
    {
        Sanctum::actingAs($this->createStaff($this->tenant, DefaultRole::Owner));

        $this->patchJson('/api/v1/settings', ['message_templates' => ['ready' => 'هلا {الاسم}', 'thanks' => 'شكراً', 'greeting' => null]])
            ->assertOk()
            ->assertJsonPath('data.message_templates.ready', 'هلا {الاسم}')
            ->assertJsonPath('data.message_templates.greeting', null);

        $this->patchJson('/api/v1/settings', ['message_templates' => ['other' => 'x']])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('message_templates');
        $this->patchJson('/api/v1/settings', ['message_templates' => ['ready' => str_repeat('x', 1001)]])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('message_templates.ready');

        Sanctum::actingAs($this->createStaff($this->tenant, DefaultRole::Washer));
        $this->getJson('/api/v1/settings')->assertJsonPath('data.message_templates.ready', 'هلا {الاسم}');
        $this->patchJson('/api/v1/settings', ['message_templates' => ['ready' => 'x']])->assertForbidden();
    }

    public function test_staff_without_settings_permission_cannot_change_settings(): void
    {
        Sanctum::actingAs($this->createStaff($this->tenant, DefaultRole::BranchManager, allBranches: true));

        $this->patchJson('/api/v1/settings', ['vat_rate' => 0])->assertForbidden();
        $this->assertSame(1000, $this->tenant->fresh()->vat_rate_bps);
    }
}
