<?php

namespace App\Domain\Platform\Support;

use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\Process;

/**
 * The version of the running code, shown in the footer of the screens. It is `major.minor` from the VERSION
 * file followed by the number of commits, so it rises with every change that is committed, e.g. 1.0.160.
 * The server's scripts write it to a file after each update; where there is no file (a developer's machine)
 * it is worked out from git.
 */
class AppVersion
{
    /**
     * @return array{version: string, commit: ?string, built_at: ?string}
     */
    public function describe(): array
    {
        $file = config('carwash.version_file');

        if (is_file($file)) {
            $stored = json_decode((string) file_get_contents($file), true);

            if (is_array($stored) && isset($stored['version'])) {
                return [
                    'version' => (string) $stored['version'],
                    'commit' => $stored['commit'] ?? null,
                    'built_at' => $stored['built_at'] ?? null,
                ];
            }
        }

        return Cache::remember('app-version', 300, fn (): array => $this->fromGit());
    }

    /**
     * Works the version out from git and writes it to the version file.
     *
     * @return array{version: string, commit: ?string, built_at: ?string}
     */
    public function write(): array
    {
        $version = $this->fromGit(now()->toIso8601String());

        File::ensureDirectoryExists(dirname(config('carwash.version_file')));
        File::put(config('carwash.version_file'), json_encode($version, JSON_PRETTY_PRINT)."\n");
        Cache::forget('app-version');

        return $version;
    }

    /**
     * @return array{version: string, commit: ?string, built_at: ?string}
     */
    private function fromGit(?string $builtAt = null): array
    {
        $count = $this->git('rev-list', '--count', 'HEAD');

        return [
            'version' => $this->base().'.'.($count ?? '0'),
            'commit' => $this->git('rev-parse', '--short', 'HEAD'),
            'built_at' => $builtAt,
        ];
    }

    /**
     * The `major.minor` the owner of the code sets by hand, in the VERSION file.
     */
    private function base(): string
    {
        $file = base_path('VERSION');

        return is_file($file) && trim((string) file_get_contents($file)) !== '' ? trim((string) file_get_contents($file)) : '1.0';
    }

    /**
     * What a git command prints, or null when git or the repository is not there.
     */
    private function git(string ...$arguments): ?string
    {
        try {
            $result = Process::path(base_path())->timeout(10)->run(['git', '-c', 'safe.directory=*', ...$arguments]);
        } catch (\Throwable) {
            return null;
        }

        return $result->successful() && trim($result->output()) !== '' ? trim($result->output()) : null;
    }
}
