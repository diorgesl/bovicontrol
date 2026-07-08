#!/bin/bash
set -e
BASE="/Users/diorgera/Projetos/bovicontrol/backend"

# === TASK 4: MASTER MIGRATIONS ===

cat > "$BASE/database/migrations/master/2026_07_06_000002_create_users_table.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::connection('master')->create('users', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->string('name', 255);
            $table->string('email', 255)->unique();
            $table->string('password', 255);
            $table->string('phone', 30)->nullable();
            $table->string('avatar_url', 500)->nullable();
            $table->timestampTz('email_verified_at')->nullable();
            $table->timestampTz('last_login_at')->nullable();
            $table->string('last_login_ip', 45)->nullable();
            $table->jsonb('settings')->default('{}');
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
        });
    }
    public function down(): void { Schema::connection('master')->dropIfExists('users'); }
};
PHPEOF

cat > "$BASE/database/migrations/master/2026_07_06_000003_create_plans_table.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::connection('master')->create('plans', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->string('name', 100);
            $table->string('slug', 50)->unique();
            $table->text('description')->nullable();
            $table->decimal('price_monthly', 10, 2);
            $table->decimal('price_yearly', 10, 2)->nullable();
            $table->integer('max_users')->default(5);
            $table->integer('max_farms')->default(1);
            $table->integer('max_animals')->default(500);
            $table->jsonb('features')->default('[]');
            $table->boolean('is_active')->default(true);
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
        });
    }
    public function down(): void { Schema::connection('master')->dropIfExists('plans'); }
};
PHPEOF

cat > "$BASE/database/migrations/master/2026_07_06_000004_create_subscriptions_table.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::connection('master')->create('subscriptions', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('tenant_id');
            $table->uuid('plan_id');
            $table->string('status', 50)->default('active');
            $table->timestampTz('starts_at');
            $table->timestampTz('ends_at')->nullable();
            $table->timestampTz('trial_ends_at')->nullable();
            $table->timestampTz('cancelled_at')->nullable();
            $table->string('stripe_id', 255)->nullable();
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->foreign('tenant_id')->references('id')->on('tenants');
            $table->foreign('plan_id')->references('id')->on('plans');
            $table->index('tenant_id');
        });
    }
    public function down(): void { Schema::connection('master')->dropIfExists('subscriptions'); }
};
PHPEOF

cat > "$BASE/database/migrations/master/2026_07_06_000005_create_feature_flags_table.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::connection('master')->create('feature_flags', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->string('name', 100)->unique();
            $table->text('description')->nullable();
            $table->boolean('is_global_active')->default(false);
            $table->jsonb('tenant_overrides')->default('{}');
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
        });
    }
    public function down(): void { Schema::connection('master')->dropIfExists('feature_flags'); }
};
PHPEOF

cat > "$BASE/database/migrations/master/2026_07_06_000006_create_audit_log_table.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::connection('master')->create('audit_log', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('tenant_id')->nullable();
            $table->uuid('user_id')->nullable();
            $table->string('action', 100);
            $table->string('entity_type', 100);
            $table->uuid('entity_id')->nullable();
            $table->jsonb('old_values')->nullable();
            $table->jsonb('new_values')->nullable();
            $table->string('ip_address', 45)->nullable();
            $table->text('user_agent')->nullable();
            $table->timestampTz('created_at')->useCurrent();
            $table->index('tenant_id');
            $table->index('action');
            $table->index('created_at', 'idx_audit_log_created_desc');
        });
    }
    public function down(): void { Schema::connection('master')->dropIfExists('audit_log'); }
};
PHPEOF

cat > "$BASE/database/migrations/master/2026_07_06_000007_create_tenant_user_table.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::connection('master')->create('tenant_user', function (Blueprint $table) {
            $table->uuid('tenant_id');
            $table->uuid('user_id');
            $table->string('role', 50)->default('operator');
            $table->jsonb('permissions')->default('[]');
            $table->timestampTz('invited_at')->nullable();
            $table->timestampTz('accepted_at')->nullable();
            $table->timestampTz('created_at')->useCurrent();
            $table->primary(['tenant_id', 'user_id']);
            $table->foreign('tenant_id')->references('id')->on('tenants')->cascadeOnDelete();
            $table->foreign('user_id')->references('id')->on('users')->cascadeOnDelete();
        });
    }
    public function down(): void { Schema::connection('master')->dropIfExists('tenant_user'); }
};
PHPEOF

# === TASK 4: TENANT MIGRATIONS ===

cat > "$BASE/database/migrations/tenant/2026_07_06_100001_create_companies_table.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('companies', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->string('name', 255);
            $table->string('trading_name', 255)->nullable();
            $table->string('document', 18)->nullable();
            $table->string('email', 255)->nullable();
            $table->string('phone', 30)->nullable();
            $table->string('logo_url', 500)->nullable();
            $table->jsonb('address')->nullable();
            $table->jsonb('settings')->default('{}');
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
        });
    }
    public function down(): void { Schema::dropIfExists('companies'); }
};
PHPEOF

cat > "$BASE/database/migrations/tenant/2026_07_06_100002_create_farms_table.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
return new class extends Migration {
    public function up(): void {
        Schema::create('farms', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->uuid('company_id');
            $table->string('name', 255);
            $table->string('code', 50)->nullable();
            $table->decimal('total_area_ha', 10, 2)->nullable();
            $table->decimal('usable_area_ha', 10, 2)->nullable();
            $table->integer('capacity')->nullable();
            $table->jsonb('address')->nullable();
            $table->jsonb('coordinates')->nullable();
            $table->string('status', 50)->default('active');
            $table->jsonb('settings')->default('{}');
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();
            $table->softDeletes('deleted_at');
            $table->uuid('created_by');
            $table->foreign('company_id')->references('id')->on('companies');
            $table->index('company_id');
            $table->index('status');
            $table->unique(['company_id', 'code']);
        });
    }
    public function down(): void { Schema::dropIfExists('farms'); }
};
PHPEOF

# === TASK 5: AUTH FILES ===

mkdir -p "$BASE/app/Domains/Identity/Application/DTOs"
mkdir -p "$BASE/app/Domains/Identity/Application/UseCases"
mkdir -p "$BASE/app/Domains/Identity/Presentation/Controllers"
mkdir -p "$BASE/app/Domains/Identity/Presentation/Requests"
mkdir -p "$BASE/app/Domains/Identity/Presentation/Resources"
mkdir -p "$BASE/tests/Feature/Auth"

cat > "$BASE/app/Domains/Identity/Application/DTOs/LoginDTO.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Identity\Application\DTOs;
final readonly class LoginDTO
{
    public function __construct(
        public string $email,
        public string $password,
        public string $tenantSlug,
    ) {}
    public static function fromArray(array $data): self
    {
        return new self(
            email: $data['email'],
            password: $data['password'],
            tenantSlug: $data['tenant_slug'],
        );
    }
}
PHPEOF

cat > "$BASE/app/Domains/Identity/Application/UseCases/LoginUseCase.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Identity\Application\UseCases;
use App\Domains\Identity\Application\DTOs\LoginDTO;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;
final class LoginUseCase
{
    public function execute(LoginDTO $dto): array
    {
        $tenant = DB::connection('master')
            ->table('tenants')
            ->where('slug', $dto->tenantSlug)
            ->where('status', 'active')
            ->first();
        if (! $tenant) { throw new \RuntimeException('Tenant not found or inactive.', 403); }
        $user = DB::connection('master')
            ->table('users')
            ->where('email', $dto->email)
            ->first();
        if (! $user || ! Hash::check($dto->password, $user->password)) {
            throw new \RuntimeException('Invalid credentials.', 401);
        }
        $tenantUser = DB::connection('master')
            ->table('tenant_user')
            ->where('tenant_id', $tenant->id)
            ->where('user_id', $user->id)
            ->first();
        if (! $tenantUser) { throw new \RuntimeException('User not associated with this tenant.', 403); }
        $accessToken = $this->createAccessToken($user, $tenant, $tenantUser);
        $refreshToken = Str::random(64);
        DB::connection('master')->table('users')->where('id', $user->id)->update(['last_login_at' => now()]);
        return [
            'access_token' => $accessToken,
            'refresh_token' => $refreshToken,
            'token_type' => 'Bearer',
            'expires_in' => 900,
            'user' => ['id' => $user->id, 'name' => $user->name, 'email' => $user->email, 'role' => $tenantUser->role,
                'tenant' => ['id' => $tenant->id, 'name' => $tenant->name, 'slug' => $tenant->slug]],
        ];
    }
    private function createAccessToken(object $user, object $tenant, object $tenantUser): string
    {
        $payload = ['sub' => $user->id, 'tenant' => $tenant->id, 'role' => $tenantUser->role,
            'iat' => now()->timestamp, 'exp' => now()->addMinutes(15)->timestamp, 'jti' => (string) Str::uuid()];
        return base64_encode(json_encode($payload));
    }
}
PHPEOF

cat > "$BASE/app/Domains/Identity/Presentation/Requests/LoginRequest.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Identity\Presentation\Requests;
use Illuminate\Foundation\Http\FormRequest;
final class LoginRequest extends FormRequest
{
    public function rules(): array
    {
        return [
            'email' => ['required', 'email', 'max:255'],
            'password' => ['required', 'string', 'min:8'],
            'tenant_slug' => ['required', 'string', 'max:100'],
        ];
    }
}
PHPEOF

cat > "$BASE/app/Domains/Identity/Presentation/Resources/TokenResource.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Identity\Presentation\Resources;
use Illuminate\Http\Resources\Json\JsonResource;
final class TokenResource extends JsonResource
{
    public function toArray($request): array
    {
        return [
            'access_token' => $this['access_token'],
            'refresh_token' => $this['refresh_token'],
            'token_type' => $this['token_type'],
            'expires_in' => $this['expires_in'],
            'user' => $this['user'],
        ];
    }
}
PHPEOF

cat > "$BASE/app/Domains/Identity/Presentation/Controllers/AuthController.php" << 'PHPEOF'
<?php
declare(strict_types=1);
namespace App\Domains\Identity\Presentation\Controllers;
use App\Domains\Identity\Application\DTOs\LoginDTO;
use App\Domains\Identity\Application\UseCases\LoginUseCase;
use App\Domains\Identity\Presentation\Requests\LoginRequest;
use App\Domains\Identity\Presentation\Resources\TokenResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Routing\Controller;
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
            ], $e->getCode() ?: 500);
        }
    }
}
PHPEOF

# === AUTH TEST ===

cat > "$BASE/tests/Feature/Auth/LoginTest.php" << 'PHPEOF'
<?php
declare(strict_types=1);
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
uses(RefreshDatabase::class);
beforeEach(function () {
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
        'email' => 'joao@teste.com.br', 'password' => 'wrong', 'tenant_slug' => 'fazenda-teste',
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
PHPEOF

echo "All Task 4 + 5 files created."
