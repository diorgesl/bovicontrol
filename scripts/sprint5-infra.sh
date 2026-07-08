#!/bin/bash
set -e
BASE="/Users/diorgera/Projetos/bovicontrol/backend"
FE="/Users/diorgera/Projetos/bovicontrol/frontend"

# ==================== CORS CONFIG ====================
cat > "$BASE/config/cors.php" << 'EOF'
<?php
return [
    'paths' => ['api/*'],
    'allowed_methods' => ['*'],
    'allowed_origins' => [env('APP_URL', 'http://localhost:5173'), 'http://localhost:5173', 'http://localhost:8080'],
    'allowed_origins_patterns' => [],
    'allowed_headers' => ['*'],
    'exposed_headers' => ['X-Request-Id', 'X-RateLimit-Limit', 'X-RateLimit-Remaining', 'X-RateLimit-Reset'],
    'max_age' => 86400,
    'supports_credentials' => true,
];
EOF

# ==================== RATE LIMITING ====================
cat > "$BASE/app/Shared/Infrastructure/Middleware/RateLimitMiddleware.php" << 'PHPEOF'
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
PHPEOF

# ==================== REQUEST ID MIDDLEWARE ====================
cat > "$BASE/app/Shared/Infrastructure/Middleware/RequestIdMiddleware.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Shared\Infrastructure\Middleware;
use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

final class RequestIdMiddleware
{
    public function handle(Request $request, Closure $next): mixed
    {
        $requestId = $request->header('X-Request-Id', (string) Str::uuid());
        $request->headers->set('X-Request-Id', $requestId);
        $response = $next($request);
        $response->headers->set('X-Request-Id', $requestId);
        return $response;
    }
}
PHPEOF

# ==================== GLOBAL EXCEPTION HANDLER ====================
cat > "$BASE/bootstrap/app.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        $middleware->api(prepend: [
            \App\Shared\Infrastructure\Middleware\RequestIdMiddleware::class,
        ]);
        $middleware->alias([
            'rate_limit' => \App\Shared\Infrastructure\Middleware\RateLimitMiddleware::class,
        ]);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->render(function (\Throwable $e, Request $request) {
            if ($request->is('api/*') || $request->wantsJson()) {
                $status = method_exists($e, 'getStatusCode') ? $e->getStatusCode() : 500;
                if ($status < 400) $status = 500;
                return response()->json([
                    'error' => [
                        'code' => Str::upper(Str::snake(class_basename($e))),
                        'message' => $e->getMessage(),
                        'request_id' => $request->header('X-Request-Id'),
                    ],
                ], $status);
            }
            return null;
        });
    })->create();
PHPEOF

# ==================== .dockerignore ====================
cat > /Users/diorgera/Projetos/bovicontrol/.dockerignore << 'EOF'
.git
.gitignore
.env
.env.*
*.md
README.md
node_modules
vendor
.DS_Store
Thumbs.db
*.log
storage/logs/*
docker-compose.override.yml
.github
.claude
.superpowers
docs
scripts
EOF

# ==================== BACKUP SCRIPT ====================
cat > /Users/diorgera/Projetos/bovicontrol/scripts/backup.sh << 'BASH'
#!/bin/bash
set -e
BACKUP_DIR="./storage/backups/$(date +%Y-%m-%d)"
mkdir -p "$BACKUP_DIR"

echo "Backup iniciado em $(date)"
docker compose exec -T postgres_master pg_dump -U bovicontrol bovicontrol_master > "$BACKUP_DIR/master_$(date +%H%M).sql"

echo "Backup concluído: $BACKUP_DIR"
ls -lh "$BACKUP_DIR"
BASH
chmod +x /Users/diorgera/Projetos/bovicontrol/scripts/backup.sh

# ==================== FEATURE TESTS ====================
mkdir -p "$BASE/tests/Feature/Livestock" "$BASE/tests/Feature/Financial" "$BASE/tests/Feature/Commercial"

cat > "$BASE/tests/Feature/Livestock/LotAnimalFlowTest.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Foundation\Testing\RefreshDatabase;
uses(RefreshDatabase::class);

beforeEach(function () {
    // Seed test data using default connection
    DB::table('farms')->insert([
        'id' => 'f0000000-0000-0000-0000-000000000001', 'company_id' => 'c0000000-0000-0000-0000-000000000001',
        'name' => 'Fazenda Teste', 'status' => 'active', 'created_at' => now(), 'updated_at' => now(), 'created_by' => 'system',
    ]);
});

test('create lot and add animal flow', function () {
    // Create lot
    $response = $this->postJson('/api/v1/lots', [
        'farm_id' => 'f0000000-0000-0000-0000-000000000001', 'code' => 'L01',
        'category' => 'fattening', 'start_date' => now()->subDays(30)->toDateString(),
    ])->assertStatus(201);
    $lotId = $response->json('data.id');

    // Add animal
    $r = $this->postJson('/api/v1/animals', [
        'lot_id' => $lotId, 'farm_id' => 'f0000000-0000-0000-0000-000000000001',
        'tag' => 'N001', 'sex' => 'male', 'category' => 'yearling',
        'initial_weight_kg' => 400, 'entry_date' => now()->subDays(30)->toDateString(),
    ])->assertStatus(201);
    $animalId = $r->json('data.id');

    // Verify lot quantity updated
    $this->getJson("/api/v1/lots/{$lotId}")->assertJsonPath('data.quantity', 1);

    // Register weight
    $this->postJson("/api/v1/animals/{$animalId}/weights", [
        'weight_kg' => 450, 'weighed_at' => now()->toDateString(),
    ])->assertStatus(201);

    // Verify animal weight updated
    $this->getJson("/api/v1/animals/{$animalId}")->assertJsonPath('data.current_weight_kg', '450.000');

    // Verify lot avg weight updated
    $this->getJson("/api/v1/lots/{$lotId}")->assertJsonPath('data.avg_weight_kg', '450.000');
});

test('bulk animal creation', function () {
    $response = $this->postJson('/api/v1/lots', [
        'farm_id' => 'f0000000-0000-0000-0000-000000000001', 'code' => 'L02',
        'category' => 'fattening', 'start_date' => now()->toDateString(),
    ])->assertStatus(201);
    $lotId = $response->json('data.id');

    $this->postJson('/api/v1/animals/bulk', [
        'lot_id' => $lotId, 'farm_id' => 'f0000000-0000-0000-0000-000000000001',
        'animals' => [
            ['tag' => 'B001', 'sex' => 'male', 'category' => 'yearling', 'initial_weight_kg' => 380],
            ['tag' => 'B002', 'sex' => 'female', 'category' => 'yearling', 'initial_weight_kg' => 360],
            ['tag' => 'B003', 'sex' => 'male', 'category' => 'yearling', 'initial_weight_kg' => 400],
        ],
    ])->assertStatus(201)->assertJsonPath('data.created', 3);

    $this->getJson("/api/v1/lots/{$lotId}")->assertJsonPath('data.quantity', 3);
});

test('close lot requires all animals finalized', function () {
    $this->postJson('/api/v1/lots', [
        'farm_id' => 'f0000000-0000-0000-0000-000000000001', 'code' => 'L03',
        'category' => 'fattening', 'start_date' => now()->toDateString(),
    ])->assertStatus(201);
    $lotId = json_decode($this->response->getContent(), true)['data']['id'];

    $this->postJson('/api/v1/animals', [
        'lot_id' => $lotId, 'farm_id' => 'f0000000-0000-0000-0000-000000000001',
        'tag' => 'C001', 'sex' => 'male', 'category' => 'yearling',
        'initial_weight_kg' => 400, 'entry_date' => now()->toDateString(),
    ])->assertStatus(201);

    // Try closing with active animals — should fail
    $this->postJson("/api/v1/lots/{$lotId}/close", ['end_date' => now()->toDateString()])
        ->assertStatus(409);
});
PHPEOF

cat > "$BASE/tests/Feature/Financial/CostFlowTest.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Foundation\Testing\RefreshDatabase;
uses(RefreshDatabase::class);

beforeEach(function () {
    DB::table('farms')->insert([
        'id' => 'f0000000-0000-0000-0000-000000000001', 'company_id' => 'c0000000-0000-0000-0000-000000000001',
        'name' => 'Fazenda Teste', 'status' => 'active', 'created_at' => now(), 'updated_at' => now(), 'created_by' => 'system',
    ]);
    DB::table('categories')->insert([
        'id' => 'cat00000-0000-0000-0000-000000000001', 'name' => 'Ração', 'type' => 'cost',
        'created_at' => now(), 'updated_at' => now(), 'created_by' => 'system',
    ]);
});

test('create cost and link to lot', function () {
    // Create lot
    $this->postJson('/api/v1/lots', [
        'farm_id' => 'f0000000-0000-0000-0000-000000000001', 'code' => 'CF01',
        'category' => 'fattening', 'start_date' => now()->toDateString(),
    ])->assertStatus(201);
    $lotId = json_decode($this->response->getContent(), true)['data']['id'];

    // Create cost linked to lot
    $this->postJson('/api/v1/costs', [
        'lot_id' => $lotId, 'category_id' => 'cat00000-0000-0000-0000-000000000001',
        'description' => 'Ração mensal', 'amount' => 5000, 'cost_date' => now()->toDateString(),
    ])->assertStatus(201);

    // Verify lot costs updated
    $this->getJson("/api/v1/lots/{$lotId}")->assertJsonPath('data.total_costs', '5000.0000');
});

test('cannot delete paid cost', function () {
    $this->postJson('/api/v1/costs', [
        'category_id' => 'cat00000-0000-0000-0000-000000000001',
        'description' => 'Custo teste', 'amount' => 100, 'cost_date' => now()->toDateString(),
    ])->assertStatus(201);
    $costId = json_decode($this->response->getContent(), true)['data']['id'];

    $this->postJson("/api/v1/costs/{$costId}/pay", [
        'payment_date' => now()->toDateString(), 'payment_method' => 'pix',
    ])->assertStatus(200);

    $this->deleteJson("/api/v1/costs/{$costId}")->assertStatus(409);
});

test('cash flow returns correct values', function () {
    $this->postJson('/api/v1/costs', [
        'category_id' => 'cat00000-0000-0000-0000-000000000001',
        'description' => 'Custo 1', 'amount' => 1500, 'cost_date' => now()->toDateString(),
    ])->assertStatus(201);

    // Pay it
    $costId = json_decode($this->response->getContent(), true)['data']['id'];
    $this->postJson("/api/v1/costs/{$costId}/pay", [
        'payment_date' => now()->toDateString(), 'payment_method' => 'pix',
    ]);

    $this->getJson('/api/v1/cash-flow?period_start='.now()->subMonth()->toDateString().'&period_end='.now()->toDateString())
        ->assertStatus(200)
        ->assertJsonPath('data.total_expense', '1500.0000');
});
PHPEOF

cat > "$BASE/tests/Feature/Commercial/SaleFlowTest.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Foundation\Testing\RefreshDatabase;
uses(RefreshDatabase::class);

beforeEach(function () {
    DB::table('farms')->insert([
        'id' => 'f0000000-0000-0000-0000-000000000001', 'company_id' => 'c0000000-0000-0000-0000-000000000001',
        'name' => 'Fazenda Teste', 'status' => 'active', 'created_at' => now(), 'updated_at' => now(), 'created_by' => 'system',
    ]);
    DB::table('customers')->insert([
        'id' => 'cust0000-0000-0000-0000-000000000001', 'name' => 'Frigo ABC', 'customer_type' => 'slaughterhouse',
        'created_at' => now(), 'updated_at' => now(), 'created_by' => 'system',
    ]);
    DB::table('suppliers')->insert([
        'id' => 'sup00000-0000-0000-0000-000000000001', 'name' => 'Fornecedor XYZ', 'category' => 'animal_supplier',
        'created_at' => now(), 'updated_at' => now(), 'created_by' => 'system',
    ]);
});

test('sale marks animals as sold and updates lot revenue', function () {
    // Create lot + animals
    $this->postJson('/api/v1/lots', [
        'farm_id' => 'f0000000-0000-0000-0000-000000000001', 'code' => 'SL01',
        'category' => 'fattening', 'start_date' => now()->subDays(60)->toDateString(),
    ])->assertStatus(201);
    $lotId = json_decode($this->response->getContent(), true)['data']['id'];

    $this->postJson('/api/v1/animals', [
        'lot_id' => $lotId, 'farm_id' => 'f0000000-0000-0000-0000-000000000001',
        'tag' => 'S001', 'sex' => 'male', 'category' => 'yearling',
        'initial_weight_kg' => 480, 'entry_date' => now()->subDays(60)->toDateString(), 'purchase_cost' => 3500,
    ])->assertStatus(201);
    $animalId = json_decode($this->response->getContent(), true)['data']['id'];

    // Sell animal
    $this->postJson('/api/v1/sales', [
        'lot_id' => $lotId, 'customer_id' => 'cust0000-0000-0000-0000-000000000001',
        'farm_id' => 'f0000000-0000-0000-0000-000000000001',
        'sale_date' => now()->toDateString(), 'price_per_arroba' => 320,
        'items' => [['animal_id' => $animalId, 'weight_kg' => 540]],
    ])->assertStatus(201);

    // Verify animal is sold
    $this->getJson("/api/v1/animals/{$animalId}")->assertJsonPath('data.status', 'sold');

    // Verify lot quantity decremented
    $this->getJson("/api/v1/lots/{$lotId}")->assertJsonPath('data.quantity', 0);

    // Verify lot has revenue
    $lot = json_decode($this->getJson("/api/v1/lots/{$lotId}")->getContent(), true)['data'];
    expect((float) $lot['total_revenues'])->toBeGreaterThan(0);
});

test('purchase with items', function () {
    $this->postJson('/api/v1/purchases', [
        'supplier_id' => 'sup00000-0000-0000-0000-000000000001',
        'farm_id' => 'f0000000-0000-0000-0000-000000000001',
        'purchase_date' => now()->toDateString(),
        'items' => [
            ['description' => 'Gado Nelore 10 animais', 'quantity' => 10, 'unit_price' => 3200, 'total_price' => 32000, 'category' => 'animal'],
            ['description' => 'Frete', 'quantity' => 1, 'unit_price' => 2500, 'total_price' => 2500, 'category' => 'freight'],
        ],
    ])->assertStatus(201)
        ->assertJsonPath('data.total_amount', 34500);
});
PHPEOF

echo "Sprint 5 infra files created."
