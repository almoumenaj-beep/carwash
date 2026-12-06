<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Default Dialling Code
    |--------------------------------------------------------------------------
    |
    | Phone numbers typed without a country code (e.g. "3333 4444") get this
    | prefix when they are normalised. The first market is Bahrain (+973).
    |
    */

    'default_dial_code' => env('DEFAULT_DIAL_CODE', '+973'),

    /*
    |--------------------------------------------------------------------------
    | Version File
    |--------------------------------------------------------------------------
    |
    | Where the build's version is written by `php artisan app:version`, which
    | the server's setup and update scripts run after every update. Without it
    | the version is worked out from git.
    |
    */

    'version_file' => env('APP_VERSION_FILE', storage_path('app/version.json')),

];
