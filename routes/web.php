<?php

use App\Domain\Platform\Models\Tenant;
use App\Http\Controllers\CustomerPageController;
use Illuminate\Support\Facades\Route;

// The address of the car wash itself is its management app.
Route::redirect('/', '/app/');

// The web app is built from mobile/ into public/app, and its routes live after the # in the address.
Route::redirect('/app', '/app/');

// The first address of the customer page, kept so links already shared still work.
Route::get('/w/{tenant:slug}', fn (Tenant $tenant) => redirect()->route('customer.page', $tenant, 301));

// The car wash's public customer page, at the root of the site (/goldenshine): services and prices, offers,
// and booking a visit. Last, and without the site's own words, so it never takes another route's address.
Route::prefix('/{tenant:slug}')
    ->where(['tenant' => '(?!(?:'.implode('|', Tenant::RESERVED_SLUGS).')(?:/|$))[a-z0-9][a-z0-9-]*'])
    ->group(function (): void {
        Route::get('/', [CustomerPageController::class, 'show'])->name('customer.page');
        Route::get('/slots', [CustomerPageController::class, 'slots'])
            ->middleware('throttle:60,1')
            ->name('customer.slots');
        Route::post('/bookings', [CustomerPageController::class, 'book'])
            ->middleware('throttle:12,1')
            ->name('customer.book');
    });
