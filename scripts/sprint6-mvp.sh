#!/bin/bash
set -e
BASE="/Users/diorgera/Projetos/bovicontrol/backend"

# ==================== DEMO SEEDER ====================
cat > "$BASE/database/seeders/DemoDataSeeder.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace Database\Seeders;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class DemoDataSeeder extends Seeder
{
    public function run(): void
    {
        $companyId = (string) Str::uuid();
        $farmId = (string) Str::uuid();
        $systemUser = '00000000-0000-0000-0000-000000000099';

        // Company
        DB::table('companies')->insert([
            'id' => $companyId, 'name' => 'Agropecuária Boa Safra Ltda', 'trading_name' => 'Fazenda Boa Safra',
            'document' => '00.000.000/0001-00', 'email' => 'contato@boasafra.com.br',
            'phone' => '+55 67 3333-0000', 'created_at' => now(), 'updated_at' => now(), 'created_by' => $systemUser,
        ]);

        // Farm
        DB::table('farms')->insert([
            'id' => $farmId, 'company_id' => $companyId, 'name' => 'Fazenda Boa Safra',
            'code' => 'FBS-01', 'total_area_ha' => 1250.50, 'usable_area_ha' => 980.00,
            'capacity' => 3000, 'status' => 'active',
            'created_at' => now(), 'updated_at' => now(), 'created_by' => $systemUser,
        ]);

        // Lots
        $lots = [
            ['code' => 'L22', 'category' => 'fattening', 'start' => '2026-03-15', 'end' => '2026-08-15', 'qty' => 200, 'weight' => 480],
            ['code' => 'L23', 'category' => 'fattening', 'start' => '2026-04-01', 'end' => '2026-09-01', 'qty' => 180, 'weight' => 460],
            ['code' => 'L24', 'category' => 'rearing', 'start' => '2026-05-10', 'end' => '2026-10-10', 'qty' => 150, 'weight' => 350],
        ];

        foreach ($lots as $lot) {
            $lotId = (string) Str::uuid();
            $avgW = $lot['weight'];
            $qty = $lot['qty'];
            $purchaseCost = $qty * 3200;
            $costs = $qty * 850;
            $gmd = match($lot['category']) { 'fattening' => '1.250', 'rearing' => '0.850', default => '1.000' };
            $days = (int) now()->diffInDays($lot['start']);

            DB::table('lots')->insert([
                'id' => $lotId, 'farm_id' => $farmId, 'code' => $lot['code'],
                'category' => $lot['category'], 'purpose' => 'fattening', 'quantity' => $qty,
                'start_date' => $lot['start'], 'expected_end_date' => $lot['end'],
                'status' => 'active', 'avg_weight_kg' => $avgW, 'avg_weight_arroba' => round($avgW / 15, 3),
                'total_weight_kg' => $avgW * $qty, 'initial_avg_weight' => $avgW - 40,
                'gmd_kg' => $gmd, 'days_in_feedlot' => $days,
                'capital_invested' => $purchaseCost, 'total_costs' => $costs,
                'total_revenues' => 0, 'expected_profit' => ($qty * ($avgW + 30) / 15 * 320) - $purchaseCost - $costs,
                'roi_percent' => round((($qty * ($avgW + 30) / 15 * 320) - $purchaseCost - $costs) / $purchaseCost * 100, 2),
                'created_at' => now(), 'updated_at' => now(), 'created_by' => $systemUser,
            ]);

            // Animals per lot
            $breeds = ['Nelore', 'Angus', 'Nelore PO', 'Brahman'];
            for ($i = 1; $i <= min($qty, 25); $i++) {
                $tag = $lot['code'] . '-' . str_pad((string) $i, 3, '0', STR_PAD_LEFT);
                $initW = $avgW - 40 + rand(-20, 20);
                DB::table('animals')->insert([
                    'id' => (string) Str::uuid(), 'lot_id' => $lotId, 'farm_id' => $farmId,
                    'tag' => $tag, 'sex' => $i % 3 === 0 ? 'female' : 'male',
                    'breed' => $breeds[array_rand($breeds)], 'category' => 'yearling',
                    'origin' => 'purchased', 'initial_weight_kg' => $initW,
                    'current_weight_kg' => $avgW + rand(-30, 30),
                    'current_weight_arroba' => round(($avgW + rand(-30, 30)) / 15, 3),
                    'entry_date' => $lot['start'], 'purchase_cost' => 3200 + rand(-200, 300),
                    'status' => 'active', 'created_at' => now(), 'updated_at' => now(), 'created_by' => $systemUser,
                ]);
            }
        }

        // Categories already seeded by CategorySeeder

        // Suppliers
        $suppliers = [
            ['name' => 'João Fornecedor de Gado', 'category' => 'animal_supplier', 'document' => '000.000.000-00'],
            ['name' => 'Agropecuária Campos Verdes', 'category' => 'animal_supplier', 'document' => '00.000.000/0001-11'],
            ['name' => 'Nutrição Animal Ltda', 'category' => 'feed_supplier', 'document' => '00.000.000/0002-22'],
        ];
        foreach ($suppliers as $s) {
            DB::table('suppliers')->insert(array_merge($s, ['id' => (string) Str::uuid(), 'created_at' => now(), 'updated_at' => now(), 'created_by' => $systemUser]));
        }

        // Customers
        $customers = [
            ['name' => 'Frigorífico ABC S/A', 'customer_type' => 'slaughterhouse', 'document' => '00.000.000/0003-33'],
            ['name' => 'Frigorífico Boi Bom', 'customer_type' => 'slaughterhouse', 'document' => '00.000.000/0004-44'],
        ];
        foreach ($customers as $c) {
            DB::table('customers')->insert(array_merge($c, ['id' => (string) Str::uuid(), 'created_at' => now(), 'updated_at' => now(), 'created_by' => $systemUser]));
        }

        echo "Demo data seeded: 1 company, 1 farm, 3 lots, ~75 animals, 3 suppliers, 2 customers\n";
    }
}
PHPEOF

# ==================== TENANT PROVISIONING COMMAND ====================
cat > "$BASE/app/Console/Commands/ProvisionTenant.php" << 'PHPEOF'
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
PHPEOF

# Register command in routes/console.php
cat >> "$BASE/routes/console.php" << 'PHPEOF'

Artisan::command('bovicontrol:version', function () {
    $this->info('BoviControl v0.1.0-alpha — MVP');
    $this->info('Laravel ' . app()->version() . ' / PHP ' . PHP_VERSION);
    $this->info('Environment: ' . app()->environment());
})->purpose('Show BoviControl version');
PHPEOF

# ==================== API DOCS CONFIG ====================
cat > "$BASE/config/scramble.php" << 'PHPEOF'
<?php
return [
    'api_path' => 'api/v1',
    'api_domain' => env('APP_URL', 'http://localhost:8080'),
    'ui' => ['enabled' => true, 'path' => 'docs/api'],
    'info' => [
        'title' => 'BoviControl API',
        'description' => 'Plataforma de inteligência financeira para pecuária de corte.',
        'version' => '1.0.0',
    ],
    'servers' => [
        'local' => ['url' => 'http://localhost:8080', 'description' => 'Local'],
        'production' => ['url' => 'https://api.bovicontrol.com.br', 'description' => 'Production'],
    ],
];
PHPEOF

# ==================== DEPLOY DOCS ====================
mkdir -p /Users/diorgera/Projetos/bovicontrol/docs/deploy

cat > /Users/diorgera/Projetos/bovicontrol/docs/deploy/README.md << 'EOF'
# BoviControl — Deploy Guide

## Pré-requisitos

- Docker 24+ e Docker Compose v2+
- PostgreSQL 16+ (produção)
- Redis 7+ (produção)
- Node.js 22+ (build frontend)
- PHP 8.4+ (CLI apenas para tooling)

## Ambiente de Desenvolvimento

```bash
# 1. Clonar
git clone <repo-url> && cd bovicontrol

# 2. Setup
bash scripts/setup.sh

# 3. Iniciar
docker compose up -d

# 4. Verificar
curl http://localhost:8080/up  # health check

# 5. Frontend
cd frontend && npm install && npm run dev
# Acessar http://localhost:5173
```

## Primeiro Deploy

```bash
# Provisionar banco de produção
php artisan migrate --database=master
php artisan migrate

# Criar tenant demo
php artisan tenant:provision "Fazenda Demo" fazenda-demo --email=admin@demo.com.br

# Seed dados demo
php artisan db:seed --class=DemoDataSeeder

# Build frontend
cd frontend && npm run build

# Serve via Nginx (ver docker/nginx/default.conf)
```

## Variáveis de Ambiente (Produção)

```env
APP_ENV=production
APP_DEBUG=false
APP_URL=https://app.bovicontrol.com.br

DB_CONNECTION=pgsql
DB_HOST=<rds-host>
DB_PORT=5432
DB_DATABASE=bovicontrol_master
DB_USERNAME=<user>
DB_PASSWORD=<secure-password>

DB_MASTER_HOST=<rds-host>
DB_MASTER_PORT=5432
DB_MASTER_DATABASE=bovicontrol_master
DB_MASTER_USERNAME=<user>
DB_MASTER_PASSWORD=<secure-password>

REDIS_HOST=<elasticache-host>
REDIS_PORT=6379
REDIS_PASSWORD=<redis-password>

JWT_SECRET=<random-64-char-string>
```

## Health Checks

- `GET /up` — Laravel health (retorna 200)
- `GET /api/v1/health` — API health (DB + Redis + Queue)
EOF

echo "Sprint 6 files created."
