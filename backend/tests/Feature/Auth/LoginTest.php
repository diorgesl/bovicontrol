<?php
declare(strict_types=1);
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Support\Facades\DB;
uses(DatabaseTransactions::class);
beforeEach(function () {
    DB::connection('master')->table('tenant_user')->delete();
    DB::connection('master')->table('subscriptions')->delete();
    DB::connection('master')->table('tenants')->delete();
    DB::connection('master')->table('users')->delete();

    DB::connection('master')->table('tenants')->insert([
        'id' => '00000000-0000-0000-0000-000000000001',
        'name' => 'Fazenda Teste', 'slug' => 'fazenda-teste',
        'db_name' => 'bovicontrol_t_test', 'db_host' => 'postgres_master',
        'db_port' => 5432, 'status' => 'active',
        'created_at' => now(), 'updated_at' => now(),
    ]);
    DB::connection('master')->table('users')->insert([
        'id' => '00000000-0000-0000-0000-000000000002',
        'name' => 'João Teste', 'email' => 'joao@teste.com.br',
        'password' => bcrypt('password123'),
        'created_at' => now(), 'updated_at' => now(),
    ]);
    DB::connection('master')->table('tenant_user')->insert([
        'tenant_id' => '00000000-0000-0000-0000-000000000001',
        'user_id' => '00000000-0000-0000-0000-000000000002',
        'role' => 'tenant_admin', 'created_at' => now(),
    ]);
});
test('user can login with valid credentials', function () {
    $response = $this->postJson('/api/v1/auth/login', [
        'email' => 'joao@teste.com.br', 'password' => 'password123', 'tenant_slug' => 'fazenda-teste',
    ]);
    $response->assertStatus(200)->assertJsonStructure([
        'data' => ['access_token', 'refresh_token', 'token_type', 'expires_in',
            'user' => ['id', 'name', 'email', 'role', 'tenant']],
    ]);
});
test('login fails with invalid credentials', function () {
    $response = $this->postJson('/api/v1/auth/login', [
        'email' => 'joao@teste.com.br', 'password' => 'wrong_password', 'tenant_slug' => 'fazenda-teste',
    ]);
    $response->assertStatus(401);
});
test('login fails with inactive tenant', function () {
    DB::connection('master')->table('tenants')->where('id', '00000000-0000-0000-0000-000000000001')->update(['status' => 'suspended']);
    $response = $this->postJson('/api/v1/auth/login', [
        'email' => 'joao@teste.com.br', 'password' => 'password123', 'tenant_slug' => 'fazenda-teste',
    ]);
    $response->assertStatus(403);
});
