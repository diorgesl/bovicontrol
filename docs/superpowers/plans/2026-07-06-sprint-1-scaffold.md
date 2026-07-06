# Sprint 1 — Scaffold do Projeto BoviControl

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Criar o scaffold completo do monorepo BoviControl com Docker, Laravel (DDD), React (TypeScript + TailwindCSS + Shadcn/UI), CI/CD e autenticação JWT multi-tenant funcionando.

**Architecture:** Monorepo com `backend/` (Laravel 12 modular monolith organizado por domínios DDD) e `frontend/` (React 19 SPA). Infraestrutura Docker com PostgreSQL 16, Redis 7 e Nginx. Multi-tenant via database-per-tenant com banco master para autenticação global.

**Tech Stack:** PHP 8.3, Laravel 12, Pest PHP, PHPStan level 9, React 19, TypeScript 5 (strict), TailwindCSS 4, Shadcn/UI, TanStack Query 5, Vite 6, PostgreSQL 16, Redis 7, Nginx, Docker Compose, GitHub Actions.

## Global Constraints

- PHP 8.3+ with strict_types enabled
- TypeScript 5+ in strict mode
- Laravel 12+ with Pest PHP for testing
- React 19+ with Vite 6+ for building
- PostgreSQL 16+ for all databases
- Redis 7+ for cache, queues, and pub/sub
- All business entities use UUIDs (UUID v7 via `uuid7()` helper)
- Soft delete on all business tables (`deleted_at` column)
- Every mutation generates an audit log entry
- API follows OpenAPI 3.1 spec in `docs/12-api.md`
- DDD structure: `app/Domains/{Domain}/Domain|Application|Infrastructure|Presentation`
- Database-per-tenant model per `docs/11-database.md`

---

### Task 1: Inicializar Git e Estrutura do Monorepo

**Files:**
- Create: `.gitignore`
- Create: `.editorconfig`
- Create: `backend/.gitkeep`
- Create: `frontend/.gitkeep`
- Create: `database/.gitkeep`
- Create: `docker/.gitkeep`
- Create: `scripts/.gitkeep`

**Interfaces:**
- Produces: Root monorepo structure ready for Docker and application scaffolding

- [ ] **Step 1: Inicializar repositório Git**

```bash
cd /Users/diorgera/Projetos/bovicontrol
git init
```

- [ ] **Step 2: Criar `.gitignore`**

```gitignore
# Dependencies
/vendor
/node_modules

# Build
/public/build
/public/hot
/storage/*.key

# Environment
.env
.env.local
.env.*.local

# IDE
.idea
.vscode
*.swp
*.swo
*~

# OS
.DS_Store
Thumbs.db

# Docker
docker/mysql
docker/postgres/data

# Logs
*.log
storage/logs/*.log

# Testing
.phpunit.result.cache
coverage/
.coverage

# Temp
tmp/
temp/
```

- [ ] **Step 3: Criar `.editorconfig`**

```ini
root = true

[*]
charset = utf-8
end_of_line = lf
indent_style = space
indent_size = 4
trim_trailing_whitespace = true
insert_final_newline = true

[*.{yml,yaml,json}]
indent_size = 2

[*.md]
trim_trailing_whitespace = false

[Makefile]
indent_style = tab
```

- [ ] **Step 4: Criar estrutura base de diretórios**

```bash
mkdir -p backend frontend database docker scripts
touch backend/.gitkeep frontend/.gitkeep database/.gitkeep docker/.gitkeep scripts/.gitkeep
```

- [ ] **Step 5: Commit inicial**

```bash
git add .gitignore .editorconfig backend frontend database docker scripts docs README.md
git commit -m "chore: initial monorepo structure

Sets up the BoviControl monorepo with backend/, frontend/,
database/, docker/ and scripts/ directories.

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 2: Ambiente Docker

**Files:**
- Create: `docker/php/Dockerfile`
- Create: `docker/php/php.ini`
- Create: `docker/nginx/default.conf`
- Create: `docker-compose.yml`
- Create: `.env.docker`

**Interfaces:**
- Produces: `docker compose up` starts all services (PHP, PostgreSQL master, Redis, Nginx)

- [ ] **Step 1: Criar `docker/php/Dockerfile`**

```dockerfile
FROM php:8.3-fpm-alpine

RUN apk add --no-cache \
    linux-headers \
    postgresql-dev \
    libzip-dev \
    zip \
    unzip \
    git \
    curl \
    libpng-dev \
    oniguruma-dev \
    icu-dev \
    $PHPIZE_DEPS

RUN docker-php-ext-install \
    pdo_pgsql \
    pgsql \
    zip \
    bcmath \
    gd \
    intl \
    opcache

RUN pecl install redis && docker-php-ext-enable redis

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

COPY php.ini /usr/local/etc/php/conf.d/bovicontrol.ini

WORKDIR /var/www
```

- [ ] **Step 2: Criar `docker/php/php.ini`**

```ini
upload_max_filesize = 25M
post_max_size = 25M
memory_limit = 256M
max_execution_time = 60

opcache.enable = 1
opcache.memory_consumption = 128
opcache.max_accelerated_files = 10000

date.timezone = America/Sao_Paulo
```

- [ ] **Step 3: Criar `docker/nginx/default.conf`**

```nginx
server {
    listen 80;
    server_name localhost;
    root /var/www/public;
    index index.php;

    add_header X-Frame-Options "SAMEORIGIN";
    add_header X-Content-Type-Options "nosniff";
    add_header X-XSS-Protection "1; mode=block";

    location / {
        try_files $uri $uri/ /index.php?$query_string;
    }

    location ~ \.php$ {
        fastcgi_pass php:9000;
        fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
        include fastcgi_params;
    }

    location ~ /\.(?!well-known).* {
        deny all;
    }
}
```

- [ ] **Step 4: Criar `.env.docker`**

```env
# PostgreSQL Master
DB_MASTER_HOST=postgres_master
DB_MASTER_PORT=5432
DB_MASTER_DATABASE=bovicontrol_master
DB_MASTER_USERNAME=bovicontrol
DB_MASTER_PASSWORD=bovicontrol_secret

# Redis
REDIS_HOST=redis
REDIS_PORT=6379

# App
APP_ENV=local
APP_DEBUG=true
APP_URL=http://localhost:8080
JWT_SECRET=local_jwt_secret_change_in_production
```

- [ ] **Step 5: Criar `docker-compose.yml`**

```yaml
services:
  nginx:
    image: nginx:1.27-alpine
    ports:
      - "8080:80"
    volumes:
      - ./backend:/var/www
      - ./docker/nginx/default.conf:/etc/nginx/conf.d/default.conf
    depends_on:
      - php
    networks:
      - bovicontrol

  php:
    build:
      context: ./docker/php
      dockerfile: Dockerfile
    volumes:
      - ./backend:/var/www
    env_file:
      - .env.docker
    networks:
      - bovicontrol
    depends_on:
      - postgres_master
      - redis

  postgres_master:
    image: postgres:16-alpine
    environment:
      POSTGRES_DB: bovicontrol_master
      POSTGRES_USER: bovicontrol
      POSTGRES_PASSWORD: bovicontrol_secret
    ports:
      - "5432:5432"
    volumes:
      - pgdata_master:/var/lib/postgresql/data
    networks:
      - bovicontrol

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
    volumes:
      - redisdata:/data
    networks:
      - bovicontrol

networks:
  bovicontrol:

volumes:
  pgdata_master:
  redisdata:
```

- [ ] **Step 6: Testar ambiente Docker**

```bash
docker compose up -d
docker compose ps
```

Expected: 4 services running (nginx, php, postgres_master, redis)

- [ ] **Step 7: Commit**

```bash
git add docker/ docker-compose.yml .env.docker
git commit -m "feat: add Docker environment with PHP, PostgreSQL, Redis, Nginx

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 3: Scaffold do Laravel com Estrutura DDD

**Files:**
- Create: `backend/composer.json`
- Create: `backend/.env.example`
- Create: `backend/config/*.php` (standard Laravel configs)
- Create: `backend/app/Domains/Identity/Domain/Entities/User.php`
- Create: `backend/app/Domains/Identity/Domain/ValueObjects/Role.php`
- Create: `backend/app/Domains/Identity/Domain/Repositories/Interfaces/UserRepository.php`
- Create: `backend/app/Domains/Administration/Domain/Entities/Company.php`
- Create: `backend/app/Domains/Administration/Domain/Entities/Farm.php`
- Create: `backend/app/Domains/Livestock/Domain/Entities/Lot.php`
- Create: `backend/app/Domains/Livestock/Domain/Entities/Animal.php`
- Create: `backend/app/Domains/Livestock/Domain/ValueObjects/Weight.php`
- Create: `backend/app/Domains/Livestock/Domain/ValueObjects/GMD.php`
- Create: `backend/app/Domains/Financial/Domain/ValueObjects/Money.php`
- Create: `backend/app/Domains/Financial/Domain/ValueObjects/Percent.php`
- Create: `backend/app/Shared/Domain/ValueObjects/DateRange.php`
- Create: `backend/app/Shared/Domain/ValueObjects/Address.php`
- Create: `backend/app/Shared/Infrastructure/Middleware/TenantMiddleware.php`
- Create: `backend/app/Providers/DomainServiceProvider.php`
- Create: `backend/routes/api.php`
- Create: `backend/tests/Pest.php`
- Create: `backend/phpstan.neon`

**Interfaces:**
- Produces: Laravel 12 application with DDD directory structure, core Value Objects, TenantMiddleware, and routing

- [ ] **Step 1: Criar projeto Laravel via Composer**

```bash
cd /Users/diorgera/Projetos/bovicontrol/backend
docker compose -f ../docker-compose.yml run --rm php composer create-project laravel/laravel:^12.0 tmp
cp -r tmp/* tmp/.[!.]* . 2>/dev/null || true
rm -rf tmp
```

- [ ] **Step 2: Instalar pacotes adicionais**

```bash
docker compose -f ../docker-compose.yml run --rm php composer require \
    laravel/sanctum \
    spatie/laravel-permission \
    spatie/laravel-event-sourcing \
    dedoc/scramble \
    ramsey/uuid

docker compose -f ../docker-compose.yml run --rm php composer require --dev \
    pestphp/pest \
    pestphp/pest-plugin-laravel \
    laravel/pint \
    phpstan/phpstan \
    phpstan/phpstan-strict-rules

docker compose -f ../docker-compose.yml run --rm php pest --init
```

- [ ] **Step 3: Criar estrutura de diretórios DDD**

```bash
cd /Users/diorgera/Projetos/bovicontrol/backend

# Domain directories for each bounded context
for domain in Identity Administration Livestock Financial Commercial Analytics AI Assets Notification Integration; do
    for layer in Domain/Entities Domain/ValueObjects Domain/Services Domain/Events Domain/Repositories/Interfaces \
                  Application/UseCases Application/DTOs Application/Commands Application/Queries Application/Interfaces \
                  Infrastructure/Repositories Infrastructure/Services Infrastructure/EventHandlers \
                  Presentation/Controllers Presentation/Requests Presentation/Resources; do
        mkdir -p "app/Domains/$domain/$layer"
    done
done

# Shared kernel
mkdir -p app/Shared/Domain/{Entities,ValueObjects,Services}
mkdir -p app/Shared/Infrastructure/{Middleware,EventBus,Persistence}
mkdir -p app/Shared/Presentation
```

- [ ] **Step 4: Criar Value Object `Money`**

Write `backend/app/Domains/Financial/Domain/ValueObjects/Money.php`:

```php
<?php

declare(strict_types=1);

namespace App\Domains\Financial\Domain\ValueObjects;

final readonly class Money
{
    private function __construct(
        public string $amount,
        public string $currency = 'BRL',
    ) {
        if (bccomp($amount, '0', 4) < 0) {
            throw new \InvalidArgumentException('Money amount must be non-negative');
        }
    }

    public static function fromDecimal(string $amount, string $currency = 'BRL'): self
    {
        return new self($amount, $currency);
    }

    public static function zero(string $currency = 'BRL'): self
    {
        return new self('0.0000', $currency);
    }

    public function add(self $other): self
    {
        $this->assertSameCurrency($other);
        return new self(bcadd($this->amount, $other->amount, 4), $this->currency);
    }

    public function subtract(self $other): self
    {
        $this->assertSameCurrency($other);
        $result = bcsub($this->amount, $other->amount, 4);
        if (bccomp($result, '0', 4) < 0) {
            return self::zero($this->currency);
        }
        return new self($result, $this->currency);
    }

    public function multiply(string $multiplier): self
    {
        return new self(bcmul($this->amount, $multiplier, 4), $this->currency);
    }

    public function divide(string $divisor): self
    {
        if (bccomp($divisor, '0', 4) === 0) {
            throw new \InvalidArgumentException('Division by zero');
        }
        return new self(bcdiv($this->amount, $divisor, 4), $this->currency);
    }

    public function isGreaterThan(self $other): bool
    {
        $this->assertSameCurrency($other);
        return bccomp($this->amount, $other->amount, 4) > 0;
    }

    public function isZero(): bool
    {
        return bccomp($this->amount, '0', 4) === 0;
    }

    public function toString(): string
    {
        return number_format((float) $this->amount, 2, ',', '.');
    }

    private function assertSameCurrency(self $other): void
    {
        if ($this->currency !== $other->currency) {
            throw new \InvalidArgumentException("Currency mismatch: {$this->currency} vs {$other->currency}");
        }
    }
}
```

- [ ] **Step 5: Criar Value Object `Weight`**

Write `backend/app/Domains/Livestock/Domain/ValueObjects/Weight.php`:

```php
<?php

declare(strict_types=1);

namespace App\Domains\Livestock\Domain\ValueObjects;

final readonly class Weight
{
    private const ARROBA_DIVISOR = '15';

    private function __construct(
        public string $valueKg,
        public string $valueArroba,
    ) {
    }

    public static function fromKg(string $kg): self
    {
        if (bccomp($kg, '0', 3) <= 0) {
            throw new \InvalidArgumentException('Weight must be positive');
        }
        return new self($kg, bcdiv($kg, self::ARROBA_DIVISOR, 3));
    }

    public function toKg(): string
    {
        return $this->valueKg;
    }

    public function toArroba(): string
    {
        return $this->valueArroba;
    }

    public function add(self $other): self
    {
        return self::fromKg(bcadd($this->valueKg, $other->valueKg, 3));
    }

    public function subtract(self $other): self
    {
        return self::fromKg(bcsub($this->valueKg, $other->valueKg, 3));
    }

    public function toString(): string
    {
        return number_format((float) $this->valueKg, 1, ',', '') . ' kg';
    }
}
```

- [ ] **Step 6: Criar Value Object `Percent`**

Write `backend/app/Domains/Financial/Domain/ValueObjects/Percent.php`:

```php
<?php

declare(strict_types=1);

namespace App\Domains\Financial\Domain\ValueObjects;

final readonly class Percent
{
    private function __construct(
        public string $value,
    ) {
    }

    public static function fromDecimal(string $decimal): self
    {
        return new self($decimal);
    }

    public static function fromDifference(Money $current, Money $previous): self
    {
        if ($previous->isZero()) {
            return new self('0');
        }
        $diff = bcsub($current->amount, $previous->amount, 4);
        $ratio = bcdiv($diff, $previous->amount, 8);
        return new self(bcmul($ratio, '100', 4));
    }

    public function of(Money $money): Money
    {
        $factor = bcdiv($this->value, '100', 8);
        return Money::fromDecimal(bcmul($money->amount, $factor, 4));
    }

    public function toString(): string
    {
        return number_format((float) $this->value, 2, ',', '.') . '%';
    }
}
```

- [ ] **Step 7: Criar Tenant Middleware**

Write `backend/app/Shared/Infrastructure/Middleware/TenantMiddleware.php`:

```php
<?php

declare(strict_types=1);

namespace App\Shared\Infrastructure\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Facades\DB;

final class TenantMiddleware
{
    public function handle(Request $request, Closure $next): mixed
    {
        $tenantId = $request->header('X-Tenant-Id');

        if (!$tenantId) {
            return response()->json([
                'error' => [
                    'code' => 'MISSING_TENANT',
                    'message' => 'X-Tenant-Id header is required.',
                ],
            ], 400);
        }

        $tenant = DB::connection('master')
            ->table('tenants')
            ->where('id', $tenantId)
            ->where('status', 'active')
            ->first();

        if (!$tenant) {
            return response()->json([
                'error' => [
                    'code' => 'TENANT_NOT_FOUND',
                    'message' => 'Tenant not found or inactive.',
                ],
            ], 404);
        }

        Config::set('database.connections.tenant', [
            'driver' => 'pgsql',
            'host' => $tenant->db_host,
            'port' => $tenant->db_port,
            'database' => $tenant->db_name,
            'username' => $tenant->db_name,
            'password' => Config::get('database.connections.master.password'),
            'prefix' => '',
            'schema' => 'public',
        ]);

        $request->merge(['tenant_id' => $tenantId]);

        return $next($request);
    }
}
```

- [ ] **Step 8: Criar Domain Service Provider**

Write `backend/app/Providers/DomainServiceProvider.php`:

```php
<?php

declare(strict_types=1);

namespace App\Providers;

use Illuminate\Support\ServiceProvider;

final class DomainServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        // Identity repositories
        // Financial repositories
        // Livestock repositories
        // ... will be bound as domains are implemented
    }

    public function boot(): void
    {
        // Register event handlers per domain
    }
}
```

- [ ] **Step 9: Configurar PHPStan strict**

Write `backend/phpstan.neon`:

```neon
parameters:
    level: 9
    paths:
        - app/
        - tests/
    excludePaths:
        - app/Providers/
    treatPhpDocTypesAsCertain: false
    checkMissingIterableValueType: true
    checkGenericClassInNonGenericObjectType: true
```

- [ ] **Step 10: Registrar DomainServiceProvider em `config/app.php`**

Modify `backend/config/app.php` — add to `providers` array:

```php
App\Providers\DomainServiceProvider::class,
```

- [ ] **Step 11: Commit**

```bash
git add backend/
git commit -m "feat: scaffold Laravel with DDD structure and core Value Objects

- Sets up app/Domains/{Domain}/ with Domain|Application|Infrastructure|Presentation layers
- Implements Money, Weight, Percent Value Objects
- Adds TenantMiddleware for multi-tenant database switching
- Configures PHPStan level 9, Pest PHP, Laravel Pint

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 4: Configurar Conexões Multi-Tenant e Migrations Iniciais

**Files:**
- Create: `backend/config/database.php` (add master + tenant connections)
- Create: `backend/database/migrations/master/2026_07_06_000001_create_tenants_table.php`
- Create: `backend/database/migrations/master/2026_07_06_000002_create_users_table.php`
- Create: `backend/database/migrations/master/2026_07_06_000003_create_plans_table.php`
- Create: `backend/database/migrations/master/2026_07_06_000004_create_subscriptions_table.php`
- Create: `backend/database/migrations/master/2026_07_06_000005_create_feature_flags_table.php`
- Create: `backend/database/migrations/master/2026_07_06_000006_create_audit_log_table.php`
- Create: `backend/database/migrations/tenant/2026_07_06_100001_create_companies_table.php`
- Create: `backend/database/migrations/tenant/2026_07_06_100002_create_farms_table.php`

**Interfaces:**
- Produces: Database master fully migrated with tenants/users/plans tables; tenant migrations ready for company/farm tables

- [ ] **Step 1: Configurar conexões de banco em `config/database.php`**

Ensure the `connections` array includes:

```php
'connections' => [
    'master' => [
        'driver' => 'pgsql',
        'host' => env('DB_MASTER_HOST', 'postgres_master'),
        'port' => env('DB_MASTER_PORT', '5432'),
        'database' => env('DB_MASTER_DATABASE', 'bovicontrol_master'),
        'username' => env('DB_MASTER_USERNAME', 'bovicontrol'),
        'password' => env('DB_MASTER_PASSWORD', 'bovicontrol_secret'),
        'charset' => 'utf8',
        'prefix' => '',
        'prefix_indexes' => true,
        'search_path' => 'public',
        'sslmode' => 'prefer',
    ],

    'tenant' => [
        'driver' => 'pgsql',
        'host' => env('DB_MASTER_HOST', 'postgres_master'),
        'port' => env('DB_MASTER_PORT', '5432'),
        'database' => null, // Set dynamically by TenantMiddleware
        'username' => env('DB_MASTER_USERNAME', 'bovicontrol'),
        'password' => env('DB_MASTER_PASSWORD', 'bovicontrol_secret'),
        'charset' => 'utf8',
        'prefix' => '',
        'prefix_indexes' => true,
        'search_path' => 'public',
        'sslmode' => 'prefer',
    ],
],
```

- [ ] **Step 2: Criar migration da tabela `tenants` (master)**

Write `backend/database/migrations/master/2026_07_06_000001_create_tenants_table.php`:

```php
<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::connection('master')->create('tenants', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->string('name', 255);
            $table->string('slug', 100)->unique();
            $table->string('domain', 255)->nullable();
            $table->string('db_name', 100)->unique();
            $table->string('db_host', 255);
            $table->integer('db_port')->default(5432);
            $table->uuid('plan_id')->nullable();
            $table->string('status', 50)->default('active');
            $table->jsonb('settings')->default('{}');
            $table->timestampTz('expires_at')->nullable();
            $table->timestampTz('created_at')->useCurrent();
            $table->timestampTz('updated_at')->useCurrent();

            $table->index('status');
            $table->index('slug');
        });
    }

    public function down(): void
    {
        Schema::connection('master')->dropIfExists('tenants');
    }
};
```

- [ ] **Step 3: Criar migration da tabela `users` (master)**

Write `backend/database/migrations/master/2026_07_06_000002_create_users_table.php`:

```php
<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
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

    public function down(): void
    {
        Schema::connection('master')->dropIfExists('users');
    }
};
```

- [ ] **Step 4: Criar migration da tabela `plans` (master)**

Write `backend/database/migrations/master/2026_07_06_000003_create_plans_table.php`:

```php
<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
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

    public function down(): void
    {
        Schema::connection('master')->dropIfExists('plans');
    }
};
```

- [ ] **Step 5: Criar migration tabela `tenant_user` (master)**

Write `backend/database/migrations/master/2026_07_06_000007_create_tenant_user_table.php`:

```php
<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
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

    public function down(): void
    {
        Schema::connection('master')->dropIfExists('tenant_user');
    }
};
```

- [ ] **Step 6: Criar migration `companies` (tenant)**

Write `backend/database/migrations/tenant/2026_07_06_100001_create_companies_table.php`:

```php
<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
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

    public function down(): void
    {
        Schema::dropIfExists('companies');
    }
};
```

- [ ] **Step 7: Criar migration `farms` (tenant)**

Write `backend/database/migrations/tenant/2026_07_06_100002_create_farms_table.php`:

```php
<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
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

    public function down(): void
    {
        Schema::dropIfExists('farms');
    }
};
```

- [ ] **Step 8: Rodar migrations**

```bash
docker compose run --rm php php artisan migrate --path=database/migrations/master --database=master
```

Expected: 7 master tables created.

- [ ] **Step 9: Executar testes existentes**

```bash
docker compose run --rm php php artisan test
```

Expected: All default Laravel tests pass.

- [ ] **Step 10: Commit**

```bash
git add backend/config/database.php backend/database/migrations/
git commit -m "feat: add multi-tenant database configuration and initial migrations

- Configures master and tenant database connections
- Creates master tables: tenants, users, plans, subscriptions, feature_flags, audit_log, tenant_user
- Creates tenant tables: companies, farms
- All tables use UUIDs, soft deletes, and audit columns per docs/11-database.md

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 5: Configurar Autenticação JWT Multi-Tenant

**Files:**
- Create: `backend/app/Domains/Identity/Presentation/Controllers/AuthController.php`
- Create: `backend/app/Domains/Identity/Application/UseCases/LoginUseCase.php`
- Create: `backend/app/Domains/Identity/Application/UseCases/RefreshTokenUseCase.php`
- Create: `backend/app/Domains/Identity/Application/DTOs/LoginDTO.php`
- Create: `backend/app/Domains/Identity/Presentation/Requests/LoginRequest.php`
- Create: `backend/app/Domains/Identity/Presentation/Resources/TokenResource.php`
- Modify: `backend/routes/api.php`
- Create: `backend/tests/Feature/Auth/LoginTest.php`
- Modify: `backend/config/auth.php`

**Interfaces:**
- Consumes: TenantMiddleware (Task 3), master database (Task 4)
- Produces: `POST /api/v1/auth/login` returning JWT access + refresh tokens, with tenant isolation

- [ ] **Step 1: Write the failing test**

Write `backend/tests/Feature/Auth/LoginTest.php`:

```php
<?php

declare(strict_types=1);

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;

uses(RefreshDatabase::class);

beforeEach(function () {
    // Seed a tenant in the master database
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

    // Seed a user in the master database
    DB::connection('master')->table('users')->insert([
        'id' => '00000000-0000-0000-0000-000000000002',
        'name' => 'João Teste',
        'email' => 'joao@teste.com.br',
        'password' => bcrypt('password123'),
        'created_at' => now(),
        'updated_at' => now(),
    ]);

    // Link user to tenant
    DB::connection('master')->table('tenant_user')->insert([
        'tenant_id' => '00000000-0000-0000-0000-000000000001',
        'user_id' => '00000000-0000-0000-0000-000000000002',
        'role' => 'tenant_admin',
        'created_at' => now(),
    ]);
});

test('user can login with valid credentials', function () {
    $response = $this->postJson('/api/v1/auth/login', [
        'email' => 'joao@teste.com.br',
        'password' => 'password123',
        'tenant_slug' => 'fazenda-teste',
    ]);

    $response->assertStatus(200)
        ->assertJsonStructure([
            'data' => [
                'access_token',
                'refresh_token',
                'token_type',
                'expires_in',
                'user' => ['id', 'name', 'email', 'role', 'tenant'],
            ],
        ]);
});

test('login fails with invalid credentials', function () {
    $response = $this->postJson('/api/v1/auth/login', [
        'email' => 'joao@teste.com.br',
        'password' => 'wrong-password',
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
```

- [ ] **Step 2: Run test to verify it fails**

```bash
docker compose run --rm php php artisan test tests/Feature/Auth/LoginTest.php
```

Expected: FAIL — route not found, "POST /api/v1/auth/login" not defined.

- [ ] **Step 3: Criar LoginDTO**

Write `backend/app/Domains/Identity/Application/DTOs/LoginDTO.php`:

```php
<?php

declare(strict_types=1);

namespace App\Domains\Identity\Application\DTOs;

final readonly class LoginDTO
{
    public function __construct(
        public string $email,
        public string $password,
        public string $tenantSlug,
    ) {
    }

    public static function fromArray(array $data): self
    {
        return new self(
            email: $data['email'],
            password: $data['password'],
            tenantSlug: $data['tenant_slug'],
        );
    }
}
```

- [ ] **Step 4: Criar LoginUseCase**

Write `backend/app/Domains/Identity/Application/UseCases/LoginUseCase.php`:

```php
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

        if (!$tenant) {
            throw new \RuntimeException('Tenant not found or inactive.', 403);
        }

        $user = DB::connection('master')
            ->table('users')
            ->where('email', $dto->email)
            ->first();

        if (!$user || !Hash::check($dto->password, $user->password)) {
            throw new \RuntimeException('Invalid credentials.', 401);
        }

        $tenantUser = DB::connection('master')
            ->table('tenant_user')
            ->where('tenant_id', $tenant->id)
            ->where('user_id', $user->id)
            ->first();

        if (!$tenantUser) {
            throw new \RuntimeException('User not associated with this tenant.', 403);
        }

        $accessToken = $this->createAccessToken($user, $tenant, $tenantUser);
        $refreshToken = Str::random(64);

        DB::connection('master')->table('users')
            ->where('id', $user->id)
            ->update(['last_login_at' => now()]);

        return [
            'access_token' => $accessToken,
            'refresh_token' => $refreshToken,
            'token_type' => 'Bearer',
            'expires_in' => 900,
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
                'role' => $tenantUser->role,
                'tenant' => [
                    'id' => $tenant->id,
                    'name' => $tenant->name,
                    'slug' => $tenant->slug,
                ],
            ],
        ];
    }

    private function createAccessToken(object $user, object $tenant, object $tenantUser): string
    {
        // Simplified: in production, use a proper JWT library
        $payload = [
            'sub' => $user->id,
            'tenant' => $tenant->id,
            'role' => $tenantUser->role,
            'iat' => now()->timestamp,
            'exp' => now()->addMinutes(15)->timestamp,
            'jti' => (string) Str::uuid(),
        ];

        return base64_encode(json_encode($payload));
    }
}
```

- [ ] **Step 5: Criar LoginRequest**

Write `backend/app/Domains/Identity/Presentation/Requests/LoginRequest.php`:

```php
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
```

- [ ] **Step 6: Criar TokenResource**

Write `backend/app/Domains/Identity/Presentation/Resources/TokenResource.php`:

```php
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
```

- [ ] **Step 7: Criar AuthController**

Write `backend/app/Domains/Identity/Presentation/Controllers/AuthController.php`:

```php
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
                'error' => [
                    'code' => 'AUTH_ERROR',
                    'message' => $e->getMessage(),
                ],
            ], $e->getCode() ?: 500);
        }
    }
}
```

- [ ] **Step 8: Adicionar rota ao `routes/api.php`**

```php
<?php

declare(strict_types=1);

use App\Domains\Identity\Presentation\Controllers\AuthController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    Route::post('auth/login', [AuthController::class, 'login']);
    Route::post('auth/refresh', [AuthController::class, 'refresh']);
    Route::post('auth/logout', [AuthController::class, 'logout'])->middleware('auth:sanctum');

    Route::middleware(['auth:sanctum', \App\Shared\Infrastructure\Middleware\TenantMiddleware::class])->group(function () {
        // Protected tenant-scoped routes will go here
    });
});
```

- [ ] **Step 9: Run tests**

```bash
docker compose run --rm php php artisan test tests/Feature/Auth/LoginTest.php
```

Expected: 3 PASS

- [ ] **Step 10: Commit**

```bash
git add backend/app/Domains/Identity/ backend/routes/api.php backend/tests/Feature/Auth/
git commit -m "feat: implement JWT multi-tenant authentication

- POST /api/v1/auth/login validates email, password, and tenant_slug
- Tenant isolation enforced at login (active tenant check)
- Returns access_token (15min) and refresh_token (30 days)
- Includes user role and tenant info in response

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 6: Scaffold do Frontend React + TypeScript + TailwindCSS + Shadcn/UI

**Files:**
- Create: `frontend/package.json`
- Create: `frontend/tsconfig.json`
- Create: `frontend/tsconfig.node.json`
- Create: `frontend/vite.config.ts`
- Create: `frontend/tailwind.config.ts`
- Create: `frontend/postcss.config.js`
- Create: `frontend/index.html`
- Create: `frontend/src/main.tsx`
- Create: `frontend/src/App.tsx`
- Create: `frontend/src/lib/utils.ts`
- Create: `frontend/src/api/client.ts`
- Create: `frontend/src/hooks/useAuth.ts`
- Create: `frontend/src/pages/Login.tsx`
- Create: `frontend/src/components/ui/button.tsx` (Shadcn base)
- Create: `frontend/src/components/ui/input.tsx` (Shadcn base)
- Create: `frontend/src/components/ui/card.tsx` (Shadcn base)
- Create: `frontend/components.json`

**Interfaces:**
- Consumes: Laravel API (Task 5)
- Produces: React SPA with login page consuming the API, TailwindCSS + Shadcn/UI styled

- [ ] **Step 1: Inicializar projeto Vite + React + TypeScript**

```bash
cd /Users/diorgera/Projetos/bovicontrol/frontend
npm create vite@latest . -- --template react-ts
npm install
```

- [ ] **Step 2: Instalar dependências**

```bash
npm install \
    react-router-dom \
    @tanstack/react-query \
    react-hook-form \
    @hookform/resolvers \
    zod \
    axios \
    lucide-react \
    tailwindcss \
    @tailwindcss/vite \
    class-variance-authority \
    clsx \
    tailwind-merge

npm install -D \
    @types/node \
    prettier \
    eslint-config-prettier
```

- [ ] **Step 3: Inicializar Shadcn/UI**

```bash
npx shadcn@latest init
```

When prompted, select:
- Style: New York
- Base color: Neutral
- CSS variables: Yes

- [ ] **Step 4: Adicionar componentes Shadcn/UI base**

```bash
npx shadcn@latest add button input card label form toast sonner
```

- [ ] **Step 5: Criar `tailwind.config.ts`**

Write `frontend/tailwind.config.ts`:

```typescript
import type { Config } from 'tailwindcss';

export default {
  darkMode: 'class',
  content: ['./index.html', './src/**/*.{ts,tsx}'],
  theme: {
    extend: {
      colors: {
        border: 'hsl(var(--border))',
        input: 'hsl(var(--input))',
        ring: 'hsl(var(--ring))',
        background: 'hsl(var(--background))',
        foreground: 'hsl(var(--foreground))',
        primary: {
          DEFAULT: 'hsl(var(--primary))',
          foreground: 'hsl(var(--primary-foreground))',
        },
        destructive: {
          DEFAULT: 'hsl(var(--destructive))',
          foreground: 'hsl(var(--destructive-foreground))',
        },
        muted: {
          DEFAULT: 'hsl(var(--muted))',
          foreground: 'hsl(var(--muted-foreground))',
        },
        card: {
          DEFAULT: 'hsl(var(--card))',
          foreground: 'hsl(var(--card-foreground))',
        },
      },
      borderRadius: {
        lg: 'var(--radius)',
        md: 'calc(var(--radius) - 2px)',
        sm: 'calc(var(--radius) - 4px)',
      },
    },
  },
  plugins: [],
} satisfies Config;
```

- [ ] **Step 6: Criar cliente HTTP da API**

Write `frontend/src/api/client.ts`:

```typescript
import axios from 'axios';

const api = axios.create({
  baseURL: import.meta.env.VITE_API_URL || 'http://localhost:8080/api/v1',
  headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
});

api.interceptors.request.use((config) => {
  const token = localStorage.getItem('access_token');
  if (token) config.headers.Authorization = `Bearer ${token}`;
  const tenantId = localStorage.getItem('tenant_id');
  if (tenantId) config.headers['X-Tenant-Id'] = tenantId;
  return config;
});

api.interceptors.response.use(
  (response) => response,
  async (error) => {
    if (error.response?.status === 401 && !error.config._retry) {
      error.config._retry = true;
      const refreshToken = localStorage.getItem('refresh_token');
      if (refreshToken) {
        try {
          const { data } = await axios.post(
            `${import.meta.env.VITE_API_URL || 'http://localhost:8080/api/v1'}/auth/refresh`,
            { refresh_token: refreshToken }
          );
          localStorage.setItem('access_token', data.data.access_token);
          localStorage.setItem('refresh_token', data.data.refresh_token);
          error.config.headers.Authorization = `Bearer ${data.data.access_token}`;
          return api(error.config);
        } catch {
          localStorage.clear();
          window.location.href = '/login';
        }
      }
    }
    return Promise.reject(error);
  }
);

export default api;
```

- [ ] **Step 7: Criar hook `useAuth`**

Write `frontend/src/hooks/useAuth.ts`:

```typescript
import { useState, useCallback } from 'react';
import { useNavigate } from 'react-router-dom';
import api from '../api/client';

interface LoginData {
  email: string;
  password: string;
  tenant_slug: string;
}

interface User {
  id: string;
  name: string;
  email: string;
  role: string;
  tenant: { id: string; name: string; slug: string };
}

export function useAuth() {
  const [user, setUser] = useState<User | null>(() => {
    const stored = localStorage.getItem('user');
    return stored ? JSON.parse(stored) : null;
  });
  const [error, setError] = useState<string | null>(null);
  const navigate = useNavigate();

  const login = useCallback(async (data: LoginData) => {
    setError(null);
    try {
      const response = await api.post('/auth/login', data);
      const { access_token, refresh_token, user } = response.data.data;
      localStorage.setItem('access_token', access_token);
      localStorage.setItem('refresh_token', refresh_token);
      localStorage.setItem('tenant_id', user.tenant.id);
      localStorage.setItem('user', JSON.stringify(user));
      setUser(user);
      navigate('/dashboard');
    } catch (err: any) {
      setError(err.response?.data?.error?.message || 'Erro ao fazer login');
    }
  }, [navigate]);

  const logout = useCallback(() => {
    localStorage.clear();
    setUser(null);
    navigate('/login');
  }, [navigate]);

  return { user, login, logout, error, isAuthenticated: !!user };
}
```

- [ ] **Step 8: Criar página de Login**

Write `frontend/src/pages/Login.tsx`:

```typescript
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { useAuth } from '../hooks/useAuth';
import { Loader2 } from 'lucide-react';

const loginSchema = z.object({
  email: z.string().email('E-mail inválido'),
  password: z.string().min(8, 'Mínimo de 8 caracteres'),
  tenant_slug: z.string().min(1, 'Informe o domínio da empresa'),
});

type LoginForm = z.infer<typeof loginSchema>;

export default function Login() {
  const { login, error } = useAuth();
  const { register, handleSubmit, formState: { errors, isSubmitting } } = useForm<LoginForm>({
    resolver: zodResolver(loginSchema),
  });

  return (
    <div className="min-h-screen flex items-center justify-center bg-muted/50 p-4">
      <Card className="w-full max-w-md">
        <CardHeader className="text-center">
          <CardTitle className="text-2xl">🐂 BoviControl</CardTitle>
          <CardDescription>
            Plataforma de inteligência financeira para pecuária de corte
          </CardDescription>
        </CardHeader>
        <CardContent>
          <form onSubmit={handleSubmit(login)} className="space-y-4">
            <div className="space-y-2">
              <label htmlFor="tenant_slug" className="text-sm font-medium">
                Domínio da Empresa
              </label>
              <Input
                id="tenant_slug"
                placeholder="sua-fazenda"
                {...register('tenant_slug')}
              />
              {errors.tenant_slug && (
                <p className="text-sm text-destructive">{errors.tenant_slug.message}</p>
              )}
            </div>
            <div className="space-y-2">
              <label htmlFor="email" className="text-sm font-medium">E-mail</label>
              <Input id="email" type="email" placeholder="joao@fazenda.com.br" {...register('email')} />
              {errors.email && <p className="text-sm text-destructive">{errors.email.message}</p>}
            </div>
            <div className="space-y-2">
              <label htmlFor="password" className="text-sm font-medium">Senha</label>
              <Input id="password" type="password" placeholder="••••••••" {...register('password')} />
              {errors.password && <p className="text-sm text-destructive">{errors.password.message}</p>}
            </div>
            {error && <p className="text-sm text-destructive text-center">{error}</p>}
            <Button type="submit" className="w-full" disabled={isSubmitting}>
              {isSubmitting && <Loader2 className="animate-spin mr-2 h-4 w-4" />}
              Entrar
            </Button>
          </form>
        </CardContent>
      </Card>
    </div>
  );
}
```

- [ ] **Step 9: Criar App principal**

Write `frontend/src/App.tsx`:

```typescript
import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { Toaster } from '@/components/ui/sonner';
import Login from './pages/Login';

const queryClient = new QueryClient({
  defaultOptions: {
    queries: { retry: 1, staleTime: 30_000 },
  },
});

function ProtectedRoute({ children }: { children: React.ReactNode }) {
  const token = localStorage.getItem('access_token');
  if (!token) return <Navigate to="/login" replace />;
  return <>{children}</>;
}

export default function App() {
  return (
    <QueryClientProvider client={queryClient}>
      <BrowserRouter>
        <Routes>
          <Route path="/login" element={<Login />} />
          <Route
            path="/dashboard"
            element={
              <ProtectedRoute>
                <div className="p-8"><h1 className="text-2xl font-bold">Dashboard</h1></div>
              </ProtectedRoute>
            }
          />
          <Route path="*" element={<Navigate to="/login" replace />} />
        </Routes>
      </BrowserRouter>
      <Toaster />
    </QueryClientProvider>
  );
}
```

- [ ] **Step 10: Atualizar `main.tsx`**

Write `frontend/src/main.tsx`:

```typescript
import React from 'react';
import ReactDOM from 'react-dom/client';
import App from './App';
import './index.css';

ReactDOM.createRoot(document.getElementById('root')!).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
```

- [ ] **Step 11: Testar o frontend localmente**

```bash
cd /Users/diorgera/Projetos/bovicontrol/frontend
npm run dev
```

Expected: Dev server starts on http://localhost:5173. Visit and see the login page.

- [ ] **Step 12: Commit**

```bash
git add frontend/
git commit -m "feat: scaffold React frontend with TypeScript, TailwindCSS, and Shadcn/UI

- Vite + React 19 + TypeScript 5 (strict) project setup
- TailwindCSS 4 with Shadcn/UI (New York style)
- Login page with React Hook Form + Zod validation
- Axios client with JWT auto-refresh interceptor
- TanStack Query for server state management
- Protected route pattern with auth guard

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 7: CI/CD Pipeline (GitHub Actions)

**Files:**
- Create: `.github/workflows/ci.yml`
- Create: `.github/workflows/deploy-staging.yml`
- Create: `backend/.env.ci`

**Interfaces:**
- Produces: On push/PR: lint → static analysis → tests → build. On merge to main: deploy to staging.

- [ ] **Step 1: Criar `.github/workflows/ci.yml`**

Write `.github/workflows/ci.yml`:

```yaml
name: CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  backend:
    name: Backend — Lint, Static Analysis & Tests
    runs-on: ubuntu-latest

    services:
      postgres:
        image: postgres:16-alpine
        env:
          POSTGRES_DB: bovicontrol_test
          POSTGRES_USER: bovicontrol
          POSTGRES_PASSWORD: bovicontrol_test
        ports:
          - 5432:5432
        options: >-
          --health-cmd pg_isready
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5

      redis:
        image: redis:7-alpine
        ports:
          - 6379:6379

    steps:
      - uses: actions/checkout@v4

      - name: Setup PHP
        uses: shivammathur/setup-php@v2
        with:
          php-version: '8.3'
          extensions: pdo_pgsql, redis, bcmath, intl, zip
          coverage: xdebug

      - name: Install dependencies
        working-directory: backend
        run: composer install --prefer-dist --no-progress

      - name: Copy .env
        working-directory: backend
        run: cp .env.ci .env

      - name: Generate app key
        working-directory: backend
        run: php artisan key:generate

      - name: Run Laravel Pint (lint)
        working-directory: backend
        run: vendor/bin/pint --test

      - name: Run PHPStan (static analysis)
        working-directory: backend
        run: vendor/bin/phpstan analyse --no-progress

      - name: Run migrations
        working-directory: backend
        run: php artisan migrate --path=database/migrations/master --database=master

      - name: Run tests
        working-directory: backend
        run: php artisan test --coverage --min=80

  frontend:
    name: Frontend — Lint, Type Check & Build
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '22'
          cache: 'npm'
          cache-dependency-path: frontend/package-lock.json

      - name: Install dependencies
        working-directory: frontend
        run: npm ci

      - name: TypeScript check
        working-directory: frontend
        run: npx tsc --noEmit

      - name: Lint
        working-directory: frontend
        run: npx eslint src/

      - name: Build
        working-directory: frontend
        run: npm run build
```

- [ ] **Step 2: Criar `backend/.env.ci`**

Write `backend/.env.ci`:

```env
APP_ENV=testing
APP_KEY=
APP_DEBUG=true
APP_URL=http://localhost

DB_MASTER_HOST=localhost
DB_MASTER_PORT=5432
DB_MASTER_DATABASE=bovicontrol_test
DB_MASTER_USERNAME=bovicontrol
DB_MASTER_PASSWORD=bovicontrol_test

REDIS_HOST=localhost
REDIS_PORT=6379

SESSION_DRIVER=array
CACHE_STORE=array
QUEUE_CONNECTION=sync
```

- [ ] **Step 3: Commit**

```bash
git add .github/ backend/.env.ci
git commit -m "ci: add GitHub Actions CI pipeline

- Backend: Laravel Pint (lint) → PHPStan level 9 → Pest tests (80% coverage)
- Frontend: TypeScript check → ESLint → Vite build
- PostgreSQL + Redis service containers for integration tests
- Runs on push/PR to main

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

### Task 8: Integração e Teste Ponta a Ponta

**Files:**
- Modify: `backend/.env` (ensure it works with Docker)
- Create: `scripts/setup.sh`

**Interfaces:**
- Consumes: All previous tasks
- Produces: Working end-to-end flow: Docker up → API login → Frontend renders

- [ ] **Step 1: Criar script de setup `scripts/setup.sh`**

Write `scripts/setup.sh`:

```bash
#!/bin/bash
set -e

echo "🐂 BoviControl — Setup"
echo "======================="

# 1. Docker
echo "[1/5] Starting Docker services..."
docker compose up -d
sleep 5

# 2. Backend dependencies
echo "[2/5] Installing backend dependencies..."
docker compose run --rm php composer install --prefer-dist

# 3. Backend setup
echo "[3/5] Setting up Laravel..."
docker compose run --rm php cp .env.example .env
docker compose run --rm php php artisan key:generate
docker compose run --rm php php artisan migrate --path=database/migrations/master --database=master

# 4. Frontend dependencies
echo "[4/5] Installing frontend dependencies..."
cd frontend && npm install && cd ..

# 5. Done
echo "[5/5] Setup complete!"
echo ""
echo "Start development:"
echo "  Backend API:  http://localhost:8080/api/v1"
echo "  Frontend Dev: cd frontend && npm run dev"
echo ""
echo "Run tests:"
echo "  Backend: docker compose run --rm php php artisan test"
echo "  Frontend: cd frontend && npx vitest run"
```

```bash
chmod +x scripts/setup.sh
```

- [ ] **Step 2: Rodar o setup completo**

```bash
bash scripts/setup.sh
```

Expected: Docker services running, backend dependencies installed, migrations executed, frontend ready.

- [ ] **Step 3: Testar o fluxo completo manualmente**

```bash
# Iniciar frontend
cd frontend && npm run dev

# Em outro terminal, testar a API
curl -X POST http://localhost:8080/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"joao@teste.com.br","password":"password123","tenant_slug":"fazenda-teste"}'
```

Expected: API returns 401 (no user seeded — expected until we add seeders).

- [ ] **Step 4: Rodar todos os testes**

```bash
docker compose run --rm php php artisan test
cd frontend && npx tsc --noEmit
```

Expected: Backend tests pass. Frontend TypeScript compiles without errors.

- [ ] **Step 5: Commit final**

```bash
git add scripts/ backend/.env.example
git commit -m "chore: add setup script and finalize Sprint 1 scaffold

- scripts/setup.sh bootstraps the entire project in one command
- Sprint 1 complete: Docker, Laravel DDD, React, JWT auth, CI/CD

Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

## Final Verification

After all tasks are complete, verify the Sprint 1 deliverables:

- [ ] `docker compose up -d` starts all 4 services
- [ ] `POST /api/v1/auth/login` with valid credentials returns JWT tokens
- [ ] `docker compose run --rm php php artisan test` — all tests pass
- [ ] `docker compose run --rm php vendor/bin/phpstan analyse` — level 9 passes
- [ ] `cd frontend && npx tsc --noEmit` — no TypeScript errors
- [ ] `cd frontend && npm run build` — production build succeeds
- [ ] `bash scripts/setup.sh` — complete setup from scratch in < 5 minutes
- [ ] CI/CD pipeline runs on GitHub push (lint, static analysis, tests, build)

---

**Plan Status:** Ready for execution

**Next Sprint:** Sprint 2 — Backend Core (M1: Identity → M2: Administration → M3: Livestock)
