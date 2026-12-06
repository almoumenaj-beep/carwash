<?php

use App\Http\Exceptions\ProblemDetails;
use App\Http\Middleware\SetRequestLocale;
use App\Http\Middleware\SetTenantContext;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Request;
use Illuminate\Routing\Middleware\SubstituteBindings;
use Symfony\Component\HttpFoundation\Response;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        // Global so that errors raised before routing (e.g. unknown URLs) are translated too.
        $middleware->append(SetRequestLocale::class);
        $middleware->api(append: SetTenantContext::class);

        // The API has no sign-in page to send a guest to: without this a request that does not ask for JSON ends in a 500.
        $middleware->redirectGuestsTo(fn (Request $request) => $request->is('api/*') ? null : '/app/');

        // The tenant must be known after authentication and before route model binding queries tenant data.
        $middleware->prependToPriorityList(before: SubstituteBindings::class, prepend: SetTenantContext::class);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->shouldRenderJsonWhen(
            fn (Request $request) => $request->is('api/*') || $request->expectsJson(),
        );

        $exceptions->respond(fn (Response $response, Throwable $exception, Request $request) => $request->is('api/*')
            ? ProblemDetails::from($response, $exception, $request)
            : $response);
    })->create();
