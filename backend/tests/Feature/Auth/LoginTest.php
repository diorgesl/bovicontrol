<?php

declare(strict_types=1);

use Tests\Traits\ResetsMasterDatabase;

uses(ResetsMasterDatabase::class);

beforeEach(function () {
    $this->seedMasterData();
});

test('user can login with valid credentials', function () {
    $response = $this->postJson('/api/v1/auth/login', [
        'email' => 'joao@teste.com.br',
        'password' => 'password123',
        'tenant_slug' => 'fazenda-teste',
    ]);

    $response->assertStatus(200)
        ->assertJsonStructure([
            'data' => ['access_token', 'refresh_token', 'token_type', 'expires_in',
                'user' => ['id', 'name', 'email', 'role', 'tenant']],
        ]);
});

test('login fails with invalid credentials', function () {
    $response = $this->postJson('/api/v1/auth/login', [
        'email' => 'joao@teste.com.br',
        'password' => 'wrong_password',
        'tenant_slug' => 'fazenda-teste',
    ]);

    $response->assertStatus(401);
});

test('login fails with inactive tenant', function () {
    DB::connection('master')->table('tenants')
        ->where('id', '00000000-0000-0000-0000-000000000001')
        ->update(['status' => 'suspended']);

    $response = $this->postJson('/api/v1/auth/login', [
        'email' => 'joao@teste.com.br',
        'password' => 'password123',
        'tenant_slug' => 'fazenda-teste',
    ]);

    $response->assertStatus(403);
});
