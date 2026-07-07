<?php
declare(strict_types=1);
namespace App\Shared\Infrastructure\Middleware;
use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

final class RequestIdMiddleware
{
    public function handle(Request $request, Closure $next): mixed
    {
        $requestId = $request->header('X-Request-Id', (string) Str::uuid());
        $request->headers->set('X-Request-Id', $requestId);
        $response = $next($request);
        $response->headers->set('X-Request-Id', $requestId);
        return $response;
    }
}
