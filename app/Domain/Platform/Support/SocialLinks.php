<?php

namespace App\Domain\Platform\Support;

/**
 * The car wash's social accounts as the owner types them (a link, or a username with or without @, or a
 * phone number for WhatsApp) turned into links customers can open.
 */
class SocialLinks
{
    /**
     * The platforms offered, in display order.
     *
     * @var list<string>
     */
    public const PLATFORMS = ['whatsapp', 'instagram', 'tiktok', 'snapchat', 'x', 'facebook', 'youtube'];

    /**
     * What a username is put after to make the link, per platform.
     *
     * @var array<string, string>
     */
    private const PROFILE_PREFIX = [
        'instagram' => 'https://instagram.com/',
        'tiktok' => 'https://www.tiktok.com/@',
        'snapchat' => 'https://www.snapchat.com/add/',
        'x' => 'https://x.com/',
        'facebook' => 'https://facebook.com/',
        'youtube' => 'https://www.youtube.com/@',
    ];

    /**
     * The rule for what may be saved for a platform: a phone number for WhatsApp, else a web link or a username.
     */
    public static function pattern(string $platform): string
    {
        return $platform === 'whatsapp'
            ? '/^\+?[0-9 ]{6,20}$/'
            : '/^(https?:\/\/\S+|@?[A-Za-z0-9._-]{1,100})$/';
    }

    /**
     * The links to show, platform => URL, for the accounts that are filled in.
     *
     * @param  array<string, ?string>|null  $accounts
     * @return array<string, string>
     */
    public function urls(?array $accounts): array
    {
        $urls = [];

        foreach (self::PLATFORMS as $platform) {
            $value = trim((string) ($accounts[$platform] ?? ''));
            if ($value === '') {
                continue;
            }

            $urls[$platform] = match (true) {
                (bool) preg_match('#^https?://#i', $value) => $value,
                $platform === 'whatsapp' => 'https://wa.me/'.preg_replace('/\D/', '', $value),
                default => self::PROFILE_PREFIX[$platform].ltrim($value, '@'),
            };
        }

        return $urls;
    }
}
