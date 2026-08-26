<?php

declare(strict_types=1);

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class AdminUserSeeder extends Seeder
{
    public function run(): void
    {
        $tenantId = 'd1e5f6a7-b8c9-4d2e-8f3a-1b2c3d4e5f6a';

        // 1. Create or skip tenant
        $exists = DB::connection('master')->table('tenants')->where('id', $tenantId)->exists();
        if (! $exists) {
            DB::connection('master')->table('tenants')->insert([
                'id' => $tenantId,
                'name' => 'Fazenda Boa Safra',
                'slug' => 'boa-safra',
                'domain' => 'boasafra.bovicontrol.com.br',
                'db_name' => 'bovicontrol_tenant_boa_safra',
                'db_host' => 'postgres_master',
                'db_port' => 5432,
                'status' => 'active',
                'created_at' => now(),
                'updated_at' => now(),
            ]);
            echo "Tenant 'boa-safra' criado.\n";
        }

        // 2. Create admin user (uses default connection = same PostgreSQL DB)
        $user = User::where('email', 'admin@bovicontrol.com.br')->first();
        if (! $user) {
            $user = User::create([
                'name' => 'Admin BoviControl',
                'email' => 'admin@bovicontrol.com.br',
                'password' => 'bovicontrol2026',
                'email_verified_at' => now(),
                'role' => 'admin',
            ]);
            echo "Usuário admin criado.\n";
        }

        // 3. Link user to tenant (if not already linked)
        $linked = DB::connection('master')->table('tenant_user')
            ->where('tenant_id', $tenantId)
            ->where('user_id', $user->id)
            ->exists();
        if (! $linked) {
            DB::connection('master')->table('tenant_user')->insert([
                'tenant_id' => $tenantId,
                'user_id' => $user->id,
                'role' => 'admin',
                'created_at' => now(),
            ]);
            echo "Admin vinculado ao tenant 'boa-safra'.\n";
        }

        echo "Login: admin@bovicontrol.com.br / bovicontrol2026 / domínio: boa-safra\n";
    }
}
