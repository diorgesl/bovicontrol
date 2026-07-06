<?php

declare(strict_types=1);

namespace Tests\Traits;

use Illuminate\Support\Facades\DB;

trait ResetsMasterDatabase
{
    protected function seedMasterData(): void
    {
        DB::connection('master')->statement('TRUNCATE TABLE tenant_user, subscriptions, audit_log, tenants, users, plans, feature_flags CASCADE');

        DB::connection('master')->table('tenants')->insert([
            'id' => '00000000-0000-0000-0000-000000000001',
            'name' => 'Fazenda Teste',
            'slug' => 'fazenda-teste',
            'db_name' => 'bovicontrol_t_test',
            'db_host' => 'postgres_master',
            'db_port' => 5432,
            'status' => 'active',
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        DB::connection('master')->table('users')->insert([
            'id' => '00000000-0000-0000-0000-000000000002',
            'name' => 'João Teste',
            'email' => 'joao@teste.com.br',
            'password' => bcrypt('password123'),
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        DB::connection('master')->table('tenant_user')->insert([
            'tenant_id' => '00000000-0000-0000-0000-000000000001',
            'user_id' => '00000000-0000-0000-0000-000000000002',
            'role' => 'tenant_admin',
            'created_at' => now(),
        ]);
    }
}
