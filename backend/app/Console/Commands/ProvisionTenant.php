<?php
declare(strict_types=1);
namespace App\Console\Commands;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class ProvisionTenant extends Command
{
    protected $signature = 'tenant:provision {name} {slug} {--email=} {--admin-name=Admin}';
    protected $description = 'Provision a new tenant with database and admin user';

    public function handle(): int
    {
        $name = $this->argument('name');
        $slug = $this->argument('slug');
        $email = $this->option('email') ?? "admin@{$slug}.com.br";
        $adminName = $this->option('admin-name');
        $tenantId = (string) Str::uuid();
        $userId = (string) Str::uuid();
        $dbName = 'bovicontrol_t_' . $slug;

        $this->info("Provisioning tenant: {$name} ({$slug})");

        DB::connection('master')->beginTransaction();

        try {
            DB::connection('master')->table('tenants')->insert([
                'id' => $tenantId, 'name' => $name, 'slug' => $slug,
                'db_name' => $dbName, 'db_host' => config('database.connections.master.host'),
                'db_port' => 5432, 'status' => 'active', 'created_at' => now(), 'updated_at' => now(),
            ]);

            DB::connection('master')->table('users')->insert([
                'id' => $userId, 'name' => $adminName, 'email' => $email,
                'password' => bcrypt($password = Str::random(16)),
                'role' => 'tenant_admin', 'is_active' => true,
                'created_at' => now(), 'updated_at' => now(),
            ]);

            DB::connection('master')->table('tenant_user')->insert([
                'tenant_id' => $tenantId, 'user_id' => $userId, 'role' => 'tenant_admin', 'created_at' => now(),
            ]);

            DB::connection('master')->commit();

            $this->info("Tenant provisioned successfully!");
            $this->info("Admin email: {$email}");
            $this->info("Temporary password: {$password}");
            $this->info("Tenant ID: {$tenantId}");

            return self::SUCCESS;
        } catch (\Exception $e) {
            DB::connection('master')->rollBack();
            $this->error("Failed: {$e->getMessage()}");
            return self::FAILURE;
        }
    }
}
