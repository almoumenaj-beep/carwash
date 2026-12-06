<?php

namespace App\Console\Commands;

use App\Domain\Platform\Support\AppVersion;
use Illuminate\Console\Attributes\Description;
use Illuminate\Console\Attributes\Signature;
use Illuminate\Console\Command;

/**
 * Writes the version of the code (VERSION plus the commit count) to the version file the screens read.
 * The server's setup and update scripts run it after pulling new code.
 */
#[Signature('app:version')]
#[Description('Work out the version from git and write it to the version file')]
class WriteAppVersion extends Command
{
    public function handle(AppVersion $appVersion): int
    {
        $version = $appVersion->write();

        $this->components->info("Version {$version['version']} ({$version['commit']})");

        return self::SUCCESS;
    }
}
