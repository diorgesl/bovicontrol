<?php

declare(strict_types=1);

namespace App\Shared\Infrastructure\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

final class JwtAuthMiddleware
{
    public function handle(Request $request, Closure $next): mixed
    {
        $header = $request->header('Authorization');

        if (! $header || ! str_starts_with($header, 'Bearer ')) {
            return response()->json([
                'error' => ['code' => 'UNAUTHORIZED', 'message' => 'Token não informado.'],
            ], 401);
        }

        $token = substr($header, 7);
        $payload = json_decode(base64_decode($token), true);

        if (! $payload || ! isset($payload['sub'], $payload['exp'])) {
            return response()->json([
                'error' => ['code' => 'INVALID_TOKEN', 'message' => 'Token inválido.'],
            ], 401);
        }

        if ($payload['exp'] < now()->timestamp) {
            return response()->json([
                'error' => ['code' => 'TOKEN_EXPIRED', 'message' => 'Token expirado.'],
            ], 401);
        }

        $user = DB::connection('master')->table('users')->find($payload['sub']);

        if (! $user) {
            return response()->json([
                'error' => ['code' => 'USER_NOT_FOUND', 'message' => 'Usuário não encontrado.'],
            ], 401);
        }

        $request->merge([
            'tenant_id' => $payload['tenant'] ?? null,
            'user_role' => $payload['role'] ?? null,
        ]);
        $request->setUserResolver(fn () => $user);

        return $next($request);
    }
}
