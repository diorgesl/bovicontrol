<?php
declare(strict_types=1);
namespace App\Shared\Infrastructure\Middleware;
use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;

final class RateLimitMiddleware
{
    public function handle(Request $request, Closure $next, string $limiter = 'api'): mixed
    {
        $key = $limiter . ':' . ($request->user()?->id ?: $request->ip());
        if (RateLimiter::tooManyAttempts($key, $max = $limiter === 'auth' ? 10 : 300)) {
            return response()->json([
                'error' => ['code' => 'RATE_LIMIT_EXCEEDED', 'message' => 'Muitas requisições. Tente novamente em ' . RateLimiter::availableIn($key) . ' segundos.', 'retry_after' => RateLimiter::availableIn($key)],
            ], 429);
        }
        RateLimiter::hit($key, 60);
        return $next($request);
    }
}
