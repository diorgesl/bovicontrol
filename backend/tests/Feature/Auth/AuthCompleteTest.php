<?php

declare(strict_types=1);

use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Tests\Traits\ResetsMasterDatabase;

uses(ResetsMasterDatabase::class);

beforeEach(function () {
    $this->seedMasterData();
});

function loginAndGetToken(): array
{
    $response = test()->postJson('/api/v1/auth/login', [
        'email' => 'joao@teste.com.br',
        'password' => 'password123',
        'tenant_slug' => 'fazenda-teste',
    ]);

    return [
        'access_token' => $response->json('data.access_token'),
        'refresh_token' => $response->json('data.refresh_token'),
        'tenant_id' => $response->json('data.user.tenant.id'),
    ];
}

test('refresh token returns new token pair', function () {
    $tokens = loginAndGetToken();

    $response = $this->postJson('/api/v1/auth/refresh', [
        'refresh_token' => $tokens['refresh_token'],
    ]);

    $response->assertStatus(200)
        ->assertJsonStructure([
            'data' => ['access_token', 'refresh_token', 'token_type', 'expires_in'],
        ]);
});

test('refresh fails with invalid token', function () {
    $response = $this->postJson('/api/v1/auth/refresh', [
        'refresh_token' => 'invalid-token-invalid',
    ]);

    $response->assertStatus(401);
});

test('logout returns 204', function () {
    $tokens = loginAndGetToken();

    $response = $this->postJson('/api/v1/auth/logout', [], [
        'Authorization' => 'Bearer '.$tokens['access_token'],
    ]);

    $response->assertStatus(204);
});

test('forgot password returns success message', function () {
    $response = $this->postJson('/api/v1/auth/forgot-password', [
        'email' => 'joao@teste.com.br',
    ]);

    $response->assertStatus(200)
        ->assertJson(['data' => ['message' => 'Se o e-mail existir, um link de recuperação será enviado.']]);
});

test('reset password with valid token', function () {
    $token = Str::random(64);

    DB::connection('master')->table('users')
        ->where('email', 'joao@teste.com.br')
        ->update(['remember_token' => $token]);

    $response = $this->postJson('/api/v1/auth/reset-password', [
        'token' => $token,
        'password' => 'new_password_123',
        'password_confirmation' => 'new_password_123',
    ]);

    $response->assertStatus(200);
});

test('reset password fails with invalid token', function () {
    $response = $this->postJson('/api/v1/auth/reset-password', [
        'token' => 'invalid-token-here',
        'password' => 'new_password_123',
        'password_confirmation' => 'new_password_123',
    ]);

    $response->assertStatus(400);
});
