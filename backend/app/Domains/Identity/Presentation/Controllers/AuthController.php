<?php

declare(strict_types=1);

namespace App\Domains\Identity\Presentation\Controllers;

use App\Domains\Identity\Application\DTOs\LoginDTO;
use App\Domains\Identity\Application\UseCases\LoginUseCase;
use App\Domains\Identity\Presentation\Requests\LoginRequest;
use App\Domains\Identity\Presentation\Resources\TokenResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Routing\Controller;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

final class AuthController extends Controller
{
    public function login(LoginRequest $request, LoginUseCase $useCase): JsonResponse
    {
        try {
            $dto = LoginDTO::fromArray($request->validated());
            $result = $useCase->execute($dto);

            return (new TokenResource($result))->response()->setStatusCode(200);
        } catch (\RuntimeException $e) {
            return response()->json([
                'error' => ['code' => 'AUTH_ERROR', 'message' => $e->getMessage()],
            ], (int) ($e->getCode()) ?: 500);
        }
    }

    public function refresh(Request $request): JsonResponse
    {
        $refreshToken = $request->input('refresh_token');

        if (!$refreshToken || strlen($refreshToken) !== 64) {
            return response()->json([
                'error' => ['code' => 'INVALID_TOKEN', 'message' => 'Invalid refresh token.'],
            ], 401);
        }

        // In MVP, refresh tokens are simple random strings stored in the user record.
        // In production, this would use a proper token store with rotation.
        $user = DB::connection('master')->table('users')
            ->where('remember_token', $refreshToken)
            ->first();

        if (!$user) {
            return response()->json([
                'error' => ['code' => 'INVALID_TOKEN', 'message' => 'Invalid refresh token.'],
            ], 401);
        }

        // Generate new token pair
        $newRefreshToken = Str::random(64);
        DB::connection('master')->table('users')
            ->where('id', $user->id)
            ->update(['remember_token' => $newRefreshToken]);

        $accessToken = base64_encode(json_encode([
            'sub' => $user->id,
            'iat' => now()->timestamp,
            'exp' => now()->addMinutes(15)->timestamp,
            'jti' => (string) Str::uuid(),
        ]));

        return (new TokenResource([
            'access_token' => $accessToken,
            'refresh_token' => $newRefreshToken,
            'token_type' => 'Bearer',
            'expires_in' => 900,
            'user' => json_decode(json_encode($user), true),
        ]))->response()->setStatusCode(200);
    }

    public function logout(Request $request): JsonResponse
    {
        $user = $request->user();

        if ($user) {
            DB::connection('master')->table('users')
                ->where('id', $user->id)
                ->update(['remember_token' => null]);
        }

        return response()->json(null, 204);
    }

    public function forgotPassword(Request $request): JsonResponse
    {
        $request->validate(['email' => ['required', 'email']]);

        // Always return success to prevent email enumeration
        $user = DB::connection('master')->table('users')
            ->where('email', $request->input('email'))
            ->first();

        if ($user) {
            $token = Str::random(64);
            DB::connection('master')->table('users')
                ->where('id', $user->id)
                ->update(['remember_token' => $token]);
            // In production: dispatch SendResetPasswordEmail job
        }

        return response()->json([
            'data' => ['message' => 'Se o e-mail existir, um link de recuperação será enviado.'],
        ], 200);
    }

    public function resetPassword(Request $request): JsonResponse
    {
        $request->validate([
            'token' => ['required', 'string'],
            'password' => ['required', 'string', 'min:8', 'confirmed'],
        ]);

        $user = DB::connection('master')->table('users')
            ->where('remember_token', $request->input('token'))
            ->first();

        if (!$user) {
            return response()->json([
                'error' => ['code' => 'INVALID_TOKEN', 'message' => 'Token inválido ou expirado.'],
            ], 400);
        }

        DB::connection('master')->table('users')
            ->where('id', $user->id)
            ->update([
                'password' => Hash::make($request->input('password')),
                'remember_token' => null,
            ]);

        return response()->json([
            'data' => ['message' => 'Senha alterada com sucesso.'],
        ], 200);
    }
}
