<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\Process;
use Tests\Concerns\BuildsCarWash;
use Tests\TestCase;

class AppVersionTest extends TestCase
{
    use BuildsCarWash;

    private string $versionFile;

    protected function setUp(): void
    {
        parent::setUp();

        $this->versionFile = storage_path('framework/testing/version.json');
        config(['carwash.version_file' => $this->versionFile]);
        File::delete($this->versionFile);
        Cache::forget('app-version');
    }

    protected function tearDown(): void
    {
        File::delete($this->versionFile);
        Cache::forget('app-version');

        parent::tearDown();
    }

    public function test_the_version_is_the_base_followed_by_the_number_of_commits(): void
    {
        Process::fake([
            '*rev-list*' => Process::result("160\n"),
            '*rev-parse*' => Process::result("434a751\n"),
        ]);

        $this->getJson('/api/v1/version')
            ->assertOk()
            ->assertJsonPath('data.version', '1.0.160')
            ->assertJsonPath('data.commit', '434a751');
    }

    public function test_the_command_writes_the_version_which_is_then_served_without_git(): void
    {
        Process::fake([
            '*rev-list*' => Process::result("161\n"),
            '*rev-parse*' => Process::result("abc1234\n"),
        ]);

        $this->artisan('app:version')->assertSuccessful();
        $this->assertFileExists($this->versionFile);

        Process::fake(['*' => Process::result('', 'not a git repository', 128)]);
        Cache::forget('app-version');

        $this->getJson('/api/v1/version')
            ->assertOk()
            ->assertJsonPath('data.version', '1.0.161')
            ->assertJsonPath('data.commit', 'abc1234');
    }

    public function test_without_git_the_version_still_shows(): void
    {
        Process::fake(['*' => Process::result('', 'not a git repository', 128)]);

        $this->getJson('/api/v1/version')->assertOk()->assertJsonPath('data.version', '1.0.0');
    }

    public function test_the_customer_page_footer_shows_the_version(): void
    {
        File::put($this->versionFile, json_encode(['version' => '1.0.42', 'commit' => 'abc1234', 'built_at' => null]));
        $this->buildCarWash();

        $this->get("/w/{$this->tenant->slug}")->assertOk()->assertSee('v1.0.42');
    }
}
