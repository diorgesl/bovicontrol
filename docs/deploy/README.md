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
