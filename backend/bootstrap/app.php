<?php
declare(strict_types=1);
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        $middleware->api(prepend: [
            \App\Shared\Infrastructure\Middleware\RequestIdMiddleware::class,
        ]);
        $middleware->alias([
            'rate_limit' => \App\Shared\Infrastructure\Middleware\RateLimitMiddleware::class,
        ]);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->render(function (\Throwable $e, Request $request) {
            if ($request->is('api/*') || $request->wantsJson()) {
                $status = method_exists($e, 'getStatusCode') ? $e->getStatusCode() : 500;
                if ($status < 400) $status = 500;
                return response()->json([
                    'error' => [
                        'code' => Str::upper(Str::snake(class_basename($e))),
                        'message' => $e->getMessage(),
                        'request_id' => $request->header('X-Request-Id'),
                    ],
                ], $status);
            }
            return null;
        });
    })->create();
