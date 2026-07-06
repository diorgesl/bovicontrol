# Documento de Banco de Dados

**Documento:** 11-database.md

**Versão:** 1.0.0

**Status:** Draft

**Sprint:** 3 - Banco de Dados

**Autor:** Diorges Rocha + Claude

**Data:** Julho/2026

---

# 1. Objetivo e Escopo

## 1.1 Objetivo

Este documento define a modelagem completa do banco de dados do BoviControl, cobrindo o banco master (dados globais) e os bancos de tenant (dados de negócio).

Ele serve como referência única para:
- Criação de migrations
- Implementação de repositórios
- Consultas e otimizações
- Integração entre domínios

## 1.2 Relação com Outros Documentos

| Documento | Relação |
|---|---|
| `10-arquitetura.md` | Estratégia multi-tenant, domínios, eventos |
| `12-api.md` | Endpoints consomem as tabelas aqui definidas |
| `07-mvp.md` | Escopo funcional que determina quais tabelas entram na V1 |
| `09-product-requirements-document.md` | Requisitos que as tabelas implementam |

---

# 2. Estratégia de Banco de Dados

## 2.1 Modelo Database-per-Tenant

Ratificando a decisão do documento de arquitetura:

```
┌──────────────────────────────────────────────┐
│           PostgreSQL Instance                  │
│                                                │
│  ┌──────────────┐  ┌──────────────┐           │
│  │    Master     │  │  Tenant DBs  │           │
│  │              │  │              │           │
│  │ tenants      │  │ tenant_001   │           │
│  │ users        │  │   └─ public  │           │
│  │ plans        │  │      ├─ lots │           │
│  │ subscriptions│  │      ├─ animals        │
│  │ audit_log    │  │      ├─ costs         │
│  └──────────────┘  │      └─ ...           │
│                    │              │           │
│                    │ tenant_002   │           │
│                    │   └─ public  │           │
│                    │ tenant_N...  │           │
│                    └──────────────┘           │
└──────────────────────────────────────────────┘
```

## 2.2 Separação Master vs. Tenant

| Escopo | Banco | Conteúdo |
|---|---|---|
| **Master** | `bovicontrol_master` | Dados que transcendem tenants: tenants, usuários globais, planos, assinaturas, feature flags globais |
| **Tenant** | `bovicontrol_t_{id}` | Dados de negócio: lotes, animais, finanças, documentos, indicadores. Totalmente isolado por empresa. |

## 2.3 Versionamento de Schema

- Migrations versionadas e imutáveis (Laravel Migrations)
- Numeração sequencial com timestamp: `2026_07_06_000001_create_tenants_table.php`
- Migrations master e tenant em diretórios separados
- Migrations de tenant executadas em todos os bancos tenant existentes

---

# 3. Convenções

## 3.1 Nomenclatura

| Elemento | Convenção | Exemplo |
|---|---|---|
| Tabela | `snake_case`, plural | `animals`, `weight_records` |
| Coluna | `snake_case`, singular | `weight_kg`, `purchase_date` |
| Chave primária | `id` (UUID) | `id UUID PRIMARY KEY` |
| Chave estrangeira | `{tabela_singular}_id` | `lot_id`, `farm_id` |
| Índice | `idx_{tabela}_{coluna}` | `idx_animals_lot_id` |
| Índice único | `uq_{tabela}_{coluna}` | `uq_animals_rfid` |
| Tabela pivô | `{a}_{b}` (ordem alfabética) | `lot_supplier`, `role_user` |

## 3.2 Tipos de Dados Padrão

| Domínio de Negócio | Tipo PostgreSQL | Laravel | Exemplo |
|---|---|---|---|
| Identificador | `UUID` | `uuid` | `550e8400-e29b-...` |
| Monetário | `NUMERIC(19,4)` | `decimal` | `15450.0000` (R$ 15.450,00) |
| Peso (kg) | `NUMERIC(10,3)` | `decimal` | `520.500` (520,5 kg) |
| Peso (arroba) | `NUMERIC(10,3)` | `decimal` | `34.700` (34,7 @) |
| Percentual | `NUMERIC(8,4)` | `decimal` | `0.1250` (12,5%) |
| Quantidade | `INTEGER` | `integer` | `350` |
| Pequeno texto | `VARCHAR(255)` | `string` | nome, código |
| Texto longo | `TEXT` | `text` | observações |
| Data | `DATE` | `date` | `2026-07-06` |
| Timestamp | `TIMESTAMPTZ` | `timestampTz` | `2026-07-06T12:00:00-03:00` |
| Booleano | `BOOLEAN` | `boolean` | `true` |
| JSON | `JSONB` | `jsonb` | metadados, configurações |
| Enum | `VARCHAR(50)` + CHECK | `string` | status, categorias |

## 3.3 Colunas Obrigatórias

Toda tabela de negócio deve incluir:

```sql
id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
deleted_at      TIMESTAMPTZ,                          -- Soft delete
created_by      UUID NOT NULL                         -- Usuário responsável
```

**Exceções:** tabelas pivô (somente `created_at`), tabelas de sistema (outbox, audit_log), tabelas de leitura materializada.

## 3.4 Soft Delete

- Coluna `deleted_at` em TODA tabela de negócio
- Registro NUNCA é fisicamente removido
- Escopo global no Eloquent: `WHERE deleted_at IS NULL`
- Índices parciais: `CREATE INDEX ... WHERE deleted_at IS NULL`

---

# 4. Banco Master — Schema

## 4.1 Diagrama do Banco Master

```
┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│   tenants    │     │    users     │     │    plans     │
├──────────────┤     ├──────────────┤     ├──────────────┤
│ id (PK)      │     │ id (PK)      │     │ id (PK)      │
│ name         │     │ name         │     │ name         │
│ slug         │     │ email        │     │ slug         │
│ domain       │     │ password     │     │ description  │
│ status       │     │ phone        │     │ price_monthly│
│ plan_id (FK) │     │ avatar_url   │     │ price_yearly │
│ expires_at   │     │ email_verif..│     │ features (JB)│
│ settings (JB)│     │ last_login   │     │ is_active    │
│ created_at   │     │ created_at   │     │ created_at   │
└──────┬───────┘     └──────┬───────┘     └──────────────┘
       │                    │                    │
       │    ┌───────────────┴──────┐            │
       │    │                      │            │
       └───▶│   tenant_user        │            │
            ├──────────────────────┤            │
            │ tenant_id (PK,FK)    │            │
            │ user_id (PK,FK)      │            │
            │ role                 │            │
            │ created_at           │            │
            └──────────────────────┘            │
                                                │
       ┌────────────────────────────────────────┘
       │
       ▼
┌──────────────┐     ┌──────────────────┐
│subscriptions │     │  feature_flags   │
├──────────────┤     ├──────────────────┤
│ id (PK)      │     │ id (PK)          │
│ tenant_id(FK)│     │ name             │
│ plan_id (FK) │     │ description      │
│ status       │     │ is_global_active │
│ starts_at    │     │ tenant_overrides │
│ ends_at      │     │ created_at       │
│ created_at   │     └──────────────────┘
└──────────────┘
```

## 4.2 Tabela: `tenants`

```sql
CREATE TABLE tenants (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(255) NOT NULL,              -- Nome da empresa
    slug            VARCHAR(100) NOT NULL UNIQUE,        -- subdomínio
    domain          VARCHAR(255),                        -- Domínio customizado (futuro)
    db_name         VARCHAR(100) NOT NULL UNIQUE,        -- Nome do banco tenant
    db_host         VARCHAR(255) NOT NULL,
    db_port         INTEGER NOT NULL DEFAULT 5432,
    plan_id         UUID REFERENCES plans(id),
    status          VARCHAR(50) NOT NULL DEFAULT 'active', -- active, suspended, cancelled
    settings        JSONB DEFAULT '{}',                  -- Configurações por tenant
    expires_at      TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_tenants_status ON tenants(status) WHERE deleted_at IS NULL;
CREATE INDEX idx_tenants_slug ON tenants(slug);
```

## 4.3 Tabela: `users`

```sql
CREATE TABLE users (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(255) NOT NULL,
    email           VARCHAR(255) NOT NULL UNIQUE,
    password        VARCHAR(255) NOT NULL,              -- bcrypt
    phone           VARCHAR(30),
    avatar_url      VARCHAR(500),
    email_verified_at TIMESTAMPTZ,
    last_login_at   TIMESTAMPTZ,
    last_login_ip   VARCHAR(45),
    settings        JSONB DEFAULT '{}',                  -- Preferências globais
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ
);

CREATE UNIQUE INDEX uq_users_email ON users(email) WHERE deleted_at IS NULL;
```

## 4.4 Tabela: `tenant_user`

```sql
CREATE TABLE tenant_user (
    tenant_id       UUID NOT NULL REFERENCES tenants(id),
    user_id         UUID NOT NULL REFERENCES users(id),
    role            VARCHAR(50) NOT NULL DEFAULT 'operator', -- tenant_admin, manager, operator, viewer
    permissions     JSONB DEFAULT '[]',                  -- Permissões extras
    invited_at      TIMESTAMPTZ,
    accepted_at     TIMESTAMPTZ,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    
    PRIMARY KEY (tenant_id, user_id)
);

CREATE INDEX idx_tenant_user_user ON tenant_user(user_id);
```

## 4.5 Tabela: `plans`

```sql
CREATE TABLE plans (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(100) NOT NULL,              -- Basic, Pro, Enterprise
    slug            VARCHAR(50) NOT NULL UNIQUE,
    description     TEXT,
    price_monthly   NUMERIC(10,2) NOT NULL,
    price_yearly    NUMERIC(10,2),
    max_users       INTEGER DEFAULT 5,
    max_farms       INTEGER DEFAULT 1,
    max_animals     INTEGER DEFAULT 500,
    features        JSONB NOT NULL DEFAULT '[]',         -- ["analytics","ai","api"]
    is_active       BOOLEAN NOT NULL DEFAULT true,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);
```

## 4.6 Tabela: `subscriptions`

```sql
CREATE TABLE subscriptions (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID NOT NULL REFERENCES tenants(id),
    plan_id         UUID NOT NULL REFERENCES plans(id),
    status          VARCHAR(50) NOT NULL DEFAULT 'active', -- active, past_due, cancelled, expired
    starts_at       TIMESTAMPTZ NOT NULL,
    ends_at         TIMESTAMPTZ,
    trial_ends_at   TIMESTAMPTZ,
    cancelled_at    TIMESTAMPTZ,
    stripe_id       VARCHAR(255),                       -- Referência externa
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_subscriptions_tenant ON subscriptions(tenant_id);
```

## 4.7 Tabela: `feature_flags`

```sql
CREATE TABLE feature_flags (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(100) NOT NULL UNIQUE,        -- Flag identifier
    description     TEXT,
    is_global_active BOOLEAN NOT NULL DEFAULT false,
    tenant_overrides JSONB DEFAULT '{}',                 -- {"tenant-id": true/false}
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);
```

## 4.8 Tabela: `audit_log` (Master)

```sql
CREATE TABLE audit_log (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    tenant_id       UUID,                               -- NULL para eventos globais
    user_id         UUID,
    action          VARCHAR(100) NOT NULL,               -- tenant.created, user.invited, etc.
    entity_type     VARCHAR(100) NOT NULL,               -- Tenant, User, Plan
    entity_id       UUID,
    old_values      JSONB,
    new_values      JSONB,
    ip_address      VARCHAR(45),
    user_agent      TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_audit_log_tenant ON audit_log(tenant_id);
CREATE INDEX idx_audit_log_action ON audit_log(action);
CREATE INDEX idx_audit_log_created ON audit_log(created_at DESC);
```

---

# 5. Banco Tenant — Visão Geral

## 5.1 Diagrama Entidade-Relacionamento Macro

```
┌──────────────────────────────────────────────────────────────┐
│                     TENANT DATABASE                           │
│                                                               │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │
│  │ Administration│  │  Livestock   │  │  Financial   │       │
│  │              │  │              │  │              │       │
│  │ companies    │  │ lots ◄──────┼──┤ costs        │       │
│  │ farms       │  │ animals      │  │ revenues     │       │
│  │ users       │  │ weight_rec.. │  │ cash_flows   │       │
│  │ roles       │  │ health_rec.. │  │ accounts_*   │       │
│  └──────┬───────┘  │ movements   │  │ categories   │       │
│         │          └──────┬───────┘  └──────┬───────┘       │
│         │                 │                 │                │
│         │    ┌────────────┼─────────────────┘               │
│         │    │            │                                  │
│  ┌──────┴────┴────────────┴───────┐  ┌──────────────┐       │
│  │         Commercial             │  │   Analytics  │       │
│  │                                │  │              │       │
│  │ suppliers  ◄── purchases       │  │ dashboards   │       │
│  │ customers  ◄── sales           │  │ indicators   │       │
│  │ purchase_items  sale_items     │  │ reports      │       │
│  └────────────────────────────────┘  └──────────────┘       │
│                                                               │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │
│  │   Assets     │  │Notification  │  │     AI       │       │
│  │              │  │              │  │              │       │
│  │ documents    │  │ notifications│  │recommendat.. │       │
│  │ images       │  │ templates    │  │ alerts       │       │
│  │ attachments  │  │ preferences  │  │ simulations  │       │
│  └──────────────┘  └──────────────┘  └──────────────┘       │
│                                                               │
│  ┌──────────────────────────────────────────────────────┐   │
│  │              Infraestrutura                           │   │
│  │                                                       │   │
│  │ outbox │ audit_logs │ feature_flags_overrides         │   │
│  │ sync_journal │ migrations_log                         │   │
│  └──────────────────────────────────────────────────────┘   │
└──────────────────────────────────────────────────────────────┘
```

---

# 6. Domínio Identity (por Tenant)

Usuários, perfis e permissões dentro do contexto do tenant.

## 6.1 Tabela: `users` (Tenant)

No banco tenant, a tabela `users` contém os dados do usuário específicos da empresa.

```sql
CREATE TABLE users (
    id              UUID PRIMARY KEY,                     -- Mesmo ID do master
    name            VARCHAR(255) NOT NULL,
    email           VARCHAR(255) NOT NULL,
    phone           VARCHAR(30),
    avatar_url      VARCHAR(500),
    role            VARCHAR(50) NOT NULL DEFAULT 'operator',
    permissions     JSONB DEFAULT '[]',                   -- Permissões extras
    is_active       BOOLEAN NOT NULL DEFAULT true,
    last_login_at   TIMESTAMPTZ,
    settings        JSONB DEFAULT '{}',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID
);

CREATE UNIQUE INDEX uq_tenant_users_email ON users(email) WHERE deleted_at IS NULL;
```

---

# 7. Domínio Administration

## 7.1 Tabela: `companies`

```sql
CREATE TABLE companies (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(255) NOT NULL,
    trading_name    VARCHAR(255),                         -- Nome fantasia
    document        VARCHAR(18),                          -- CNPJ/CPF
    email           VARCHAR(255),
    phone           VARCHAR(30),
    logo_url        VARCHAR(500),
    address         JSONB,                                -- {street, number, city, state, zip}
    settings        JSONB DEFAULT '{}',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);
```

## 7.2 Tabela: `farms`

```sql
CREATE TABLE farms (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    company_id      UUID NOT NULL REFERENCES companies(id),
    name            VARCHAR(255) NOT NULL,
    code            VARCHAR(50),                          -- Código interno
    total_area_ha   NUMERIC(10,2),                        -- Área total em hectares
    usable_area_ha  NUMERIC(10,2),                        -- Área útil
    capacity        INTEGER,                              -- Capacidade (cabeças)
    address         JSONB,
    coordinates     JSONB,                                -- {lat, lng}
    status          VARCHAR(50) NOT NULL DEFAULT 'active', -- active, inactive, leased
    settings        JSONB DEFAULT '{}',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);

CREATE INDEX idx_farms_company ON farms(company_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_farms_status ON farms(status) WHERE deleted_at IS NULL;
```

---

# 8. Domínio Livestock

O coração do sistema. Lotes e animais são as entidades centrais.

## 8.1 Tabela: `lots`

```sql
CREATE TABLE lots (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    farm_id         UUID NOT NULL REFERENCES farms(id),
    code            VARCHAR(50) NOT NULL,                 -- Identificador do lote (ex: "L18")
    description     VARCHAR(255),
    category        VARCHAR(50) NOT NULL,                 -- purchase, rearing, fattening, finishing
    purpose         VARCHAR(50) NOT NULL DEFAULT 'fattening', -- fattening, breeding, rearing
    quantity         INTEGER NOT NULL DEFAULT 0,          -- Quantidade atual de animais
    
    -- Datas
    start_date      DATE NOT NULL,                        -- Data de formação do lote
    expected_end_date DATE,                               -- Data prevista de venda
    end_date        DATE,                                 -- Data real de encerramento
    
    -- Status
    status          VARCHAR(50) NOT NULL DEFAULT 'active', -- active, closed, cancelled
    
    -- Pesos (atualizados por evento AnimalWeighed)
    avg_weight_kg       NUMERIC(10,3),                    -- Peso médio atual (kg)
    avg_weight_arroba   NUMERIC(10,3),                    -- Peso médio atual (@)
    total_weight_kg     NUMERIC(12,3),                    -- Peso total do lote
    initial_avg_weight  NUMERIC(10,3),                    -- Peso médio inicial
    
    -- Indicadores calculados
    gmd_kg              NUMERIC(8,3),                     -- Ganho Médio Diário (kg/dia)
    days_in_feedlot     INTEGER,                          -- Dias em engorda
    
    -- Financeiro calculado
    capital_invested    NUMERIC(19,4) DEFAULT 0,         -- Capital total investido
    total_costs         NUMERIC(19,4) DEFAULT 0,          -- Custos totais
    total_revenues      NUMERIC(19,4) DEFAULT 0,          -- Receitas totais
    expected_profit     NUMERIC(19,4),                    -- Lucro esperado
    roi_percent         NUMERIC(8,4),                     -- ROI atual
    
    -- Metadados
    notes           TEXT,
    settings        JSONB DEFAULT '{}',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);

CREATE INDEX idx_lots_farm ON lots(farm_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_lots_status ON lots(status) WHERE deleted_at IS NULL;
CREATE INDEX idx_lots_category ON lots(category) WHERE deleted_at IS NULL;
CREATE INDEX idx_lots_start_date ON lots(start_date);
CREATE UNIQUE INDEX uq_lots_code_farm ON lots(farm_id, code) WHERE deleted_at IS NULL;
```

## 8.2 Tabela: `animals`

```sql
CREATE TABLE animals (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    lot_id          UUID NOT NULL REFERENCES lots(id),
    farm_id         UUID NOT NULL REFERENCES farms(id),
    
    -- Identificação
    tag             VARCHAR(50) NOT NULL,                 -- Brinco / identificação visual
    rfid            VARCHAR(100),                         -- RFID (opcional)
    external_id     VARCHAR(100),                         -- ID de sistema externo
    
    -- Características
    sex             VARCHAR(10) NOT NULL,                 -- male, female
    breed           VARCHAR(100),                         -- Raça (Nelore, Angus, etc.)
    category        VARCHAR(50) NOT NULL,                 -- calf, yearling, adult
    birth_date      DATE,                                 -- Data de nascimento (estimada)
    
    -- Origem
    origin          VARCHAR(50),                          -- purchased, born_on_farm, transferred
    supplier_id     UUID,                                 -- Fornecedor (se comprado)
    purchase_id     UUID,                                 -- Referência da compra
    
    -- Pesos
    initial_weight_kg   NUMERIC(10,3) NOT NULL,           -- Peso de entrada
    current_weight_kg   NUMERIC(10,3),                    -- Peso atual
    current_weight_arroba NUMERIC(10,3),                  -- Peso em arrobas
    
    -- Datas
    entry_date      DATE NOT NULL,                        -- Data de entrada no sistema
    purchase_date   DATE,                                 -- Data da compra
    last_weight_date DATE,                                -- Data da última pesagem
    exit_date       DATE,                                 -- Data de saída (venda/morte)
    
    -- Status
    status          VARCHAR(50) NOT NULL DEFAULT 'active', -- active, sold, died, transferred
    exit_reason     VARCHAR(50),                          -- sold, died, transferred
    
    -- Financeiro
    purchase_cost   NUMERIC(19,4),                        -- Custo de aquisição
    sale_price      NUMERIC(19,4),                        -- Preço de venda
    
    -- Metadados
    notes           TEXT,
    metadata        JSONB DEFAULT '{}',                   -- Dados extras (imagens, docs)
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);

CREATE INDEX idx_animals_lot ON animals(lot_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_animals_farm ON animals(farm_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_animals_status ON animals(status) WHERE deleted_at IS NULL;
CREATE INDEX idx_animals_tag ON animals(tag) WHERE deleted_at IS NULL;
CREATE UNIQUE INDEX uq_animals_tag_lot ON animals(lot_id, tag) WHERE deleted_at IS NULL;
CREATE UNIQUE INDEX uq_animals_rfid ON animals(rfid) WHERE deleted_at IS NULL AND rfid IS NOT NULL;
```

## 8.3 Tabela: `weight_records`

```sql
CREATE TABLE weight_records (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    animal_id       UUID NOT NULL REFERENCES animals(id),
    lot_id          UUID NOT NULL REFERENCES lots(id),
    farm_id         UUID NOT NULL REFERENCES farms(id),
    
    weight_kg       NUMERIC(10,3) NOT NULL,
    weight_arroba   NUMERIC(10,3) NOT NULL,              -- Calculado: kg / 15
    
    weighed_at      DATE NOT NULL,                        -- Data da pesagem
    days_since_last INTEGER,                              -- Dias desde pesagem anterior
    weight_gain_kg  NUMERIC(10,3),                        -- Ganho desde última pesagem
    gmd_kg          NUMERIC(8,3),                         -- GMD no período
    
    method          VARCHAR(50) DEFAULT 'manual',         -- manual, scale, rfid_scale
    
    notes           TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);

CREATE INDEX idx_weight_records_animal ON weight_records(animal_id);
CREATE INDEX idx_weight_records_lot ON weight_records(lot_id);
CREATE INDEX idx_weight_records_date ON weight_records(weighed_at);
CREATE INDEX idx_weight_records_animal_date ON weight_records(animal_id, weighed_at DESC);
```

## 8.4 Tabela: `movements`

Movimentações de animais entre fazendas ou lotes.

```sql
CREATE TABLE movements (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    animal_id       UUID NOT NULL REFERENCES animals(id),
    
    from_lot_id     UUID REFERENCES lots(id),
    to_lot_id       UUID NOT NULL REFERENCES lots(id),
    from_farm_id    UUID REFERENCES farms(id),
    to_farm_id      UUID NOT NULL REFERENCES farms(id),
    
    movement_type   VARCHAR(50) NOT NULL,                -- transfer, purchase_entry, sale_exit
    movement_date   DATE NOT NULL,
    
    reason          VARCHAR(255),
    notes           TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);

CREATE INDEX idx_movements_animal ON movements(animal_id);
CREATE INDEX idx_movements_date ON movements(movement_date);
```

## 8.5 Tabela: `health_records`

```sql
CREATE TABLE health_records (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    animal_id       UUID NOT NULL REFERENCES animals(id),
    lot_id          UUID REFERENCES lots(id),
    
    record_type     VARCHAR(50) NOT NULL,                -- vaccine, medication, procedure, exam
    description     VARCHAR(255) NOT NULL,
    product         VARCHAR(255),                         -- Nome do medicamento/vacina
    dosage          VARCHAR(100),
    
    administered_by VARCHAR(255),                         -- Veterinário responsável
    administered_at DATE NOT NULL,
    next_dose_at    DATE,                                 -- Próxima dose (vacinas)
    
    cost            NUMERIC(19,4),                        -- Custo do procedimento
    
    notes           TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);

CREATE INDEX idx_health_records_animal ON health_records(animal_id);
CREATE INDEX idx_health_records_lot ON health_records(lot_id);
CREATE INDEX idx_health_records_type ON health_records(record_type);
```

## 8.6 Tabela: `mortality_records`

```sql
CREATE TABLE mortality_records (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    animal_id       UUID NOT NULL REFERENCES animals(id),
    lot_id          UUID NOT NULL REFERENCES lots(id),
    
    death_date      DATE NOT NULL,
    cause           VARCHAR(100) NOT NULL,               -- disease, accident, unknown, other
    cause_detail    TEXT,
    
    weight_at_death NUMERIC(10,3),                       -- Peso na morte
    
    financial_loss  NUMERIC(19,4),                        -- Perda financeira estimada
    
    notes           TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);

CREATE INDEX idx_mortality_lot ON mortality_records(lot_id);
```

---

# 9. Domínio Financial

## 9.1 Tabela: `categories`

Categorias de custos e receitas (centro de custo).

```sql
CREATE TABLE categories (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    parent_id       UUID REFERENCES categories(id),
    name            VARCHAR(100) NOT NULL,
    type            VARCHAR(20) NOT NULL,                -- cost, revenue, both
    is_system       BOOLEAN DEFAULT false,               -- Categoria padrão do sistema
    icon            VARCHAR(50),
    color           VARCHAR(7),                          -- Hex color
    
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);
```

**Categorias padrão de custo (seed):**
| Nome | Tipo |
|---|---|
| Frete | cost |
| Medicamentos | cost |
| Vacinas | cost |
| Pastagem / Arrendamento | cost |
| Ração / Suplementação | cost |
| Combustível | cost |
| Mão de Obra | cost |
| Impostos | cost |
| Manutenção | cost |
| Outros Custos | cost |

**Categorias de receita (seed):**
| Nome | Tipo |
|---|---|
| Venda de Animais | revenue |
| Bonificações | revenue |
| Outras Receitas | revenue |

## 9.2 Tabela: `costs`

```sql
CREATE TABLE costs (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    lot_id          UUID REFERENCES lots(id),             -- NULL se custo geral
    farm_id         UUID REFERENCES farms(id),
    category_id     UUID NOT NULL REFERENCES categories(id),
    
    description     VARCHAR(255) NOT NULL,
    amount          NUMERIC(19,4) NOT NULL,
    
    cost_date       DATE NOT NULL,
    due_date        DATE,
    payment_date    DATE,
    
    status          VARCHAR(50) NOT NULL DEFAULT 'pending', -- pending, paid, cancelled
    payment_method  VARCHAR(50),                            -- pix, bank_transfer, cash, credit
    
    supplier_id     UUID,                                 -- Fornecedor (se aplicável)
    document_number VARCHAR(100),                         -- NF, recibo
    
    is_recurring    BOOLEAN DEFAULT false,                -- Custo recorrente
    recurring_rule  JSONB,                                -- {frequency, interval, ends_at}
    
    notes           TEXT,
    attachments     JSONB DEFAULT '[]',                   -- [{id, name, url}]
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);

CREATE INDEX idx_costs_lot ON costs(lot_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_costs_farm ON costs(farm_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_costs_category ON costs(category_id);
CREATE INDEX idx_costs_date ON costs(cost_date);
CREATE INDEX idx_costs_status ON costs(status);
CREATE INDEX idx_costs_due_date ON costs(due_date) WHERE status = 'pending';
```

## 9.3 Tabela: `revenues`

```sql
CREATE TABLE revenues (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    lot_id          UUID REFERENCES lots(id),
    farm_id         UUID REFERENCES farms(id),
    category_id     UUID NOT NULL REFERENCES categories(id),
    
    description     VARCHAR(255) NOT NULL,
    amount          NUMERIC(19,4) NOT NULL,
    
    revenue_date    DATE NOT NULL,
    expected_date   DATE,
    received_date   DATE,
    
    status          VARCHAR(50) NOT NULL DEFAULT 'pending', -- pending, received, cancelled
    payment_method  VARCHAR(50),
    
    customer_id     UUID,
    document_number VARCHAR(100),
    
    notes           TEXT,
    attachments     JSONB DEFAULT '[]',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);

CREATE INDEX idx_revenues_lot ON revenues(lot_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_revenues_farm ON revenues(farm_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_revenues_date ON revenues(revenue_date);
CREATE INDEX idx_revenues_status ON revenues(status);
```

## 9.4 Tabela: `cash_flows`

Fluxo de caixa consolidado (projeção e realizado).

```sql
CREATE TABLE cash_flows (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    farm_id         UUID REFERENCES farms(id),
    
    entry_type      VARCHAR(20) NOT NULL,                -- income, expense
    source_type     VARCHAR(50) NOT NULL,                -- cost, revenue, sale, purchase
    source_id       UUID NOT NULL,                       -- ID da origem (cost_id, revenue_id, etc.)
    
    description     VARCHAR(255) NOT NULL,
    amount          NUMERIC(19,4) NOT NULL,
    
    entry_date      DATE NOT NULL,
    
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by      UUID NOT NULL
);

CREATE INDEX idx_cash_flows_farm ON cash_flows(farm_id);
CREATE INDEX idx_cash_flows_date ON cash_flows(entry_date);
CREATE INDEX idx_cash_flows_source ON cash_flows(source_type, source_id);
```

## 9.5 Tabela: `accounts_payable`

Contas a pagar (derivadas de custos com data de vencimento).

```sql
CREATE TABLE accounts_payable (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    cost_id         UUID REFERENCES costs(id),
    
    description     VARCHAR(255) NOT NULL,
    amount          NUMERIC(19,4) NOT NULL,
    
    due_date        DATE NOT NULL,
    payment_date    DATE,
    
    status          VARCHAR(50) NOT NULL DEFAULT 'pending', -- pending, paid, overdue, cancelled
    
    supplier_id     UUID,
    
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);

CREATE INDEX idx_ap_status ON accounts_payable(status);
CREATE INDEX idx_ap_due_date ON accounts_payable(due_date) WHERE status IN ('pending', 'overdue');
```

## 9.6 Tabela: `accounts_receivable`

```sql
CREATE TABLE accounts_receivable (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    revenue_id      UUID REFERENCES revenues(id),
    
    description     VARCHAR(255) NOT NULL,
    amount          NUMERIC(19,4) NOT NULL,
    
    expected_date   DATE NOT NULL,
    received_date   DATE,
    
    status          VARCHAR(50) NOT NULL DEFAULT 'pending', -- pending, received, overdue, cancelled
    
    customer_id     UUID,
    
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);

CREATE INDEX idx_ar_status ON accounts_receivable(status);
CREATE INDEX idx_ar_expected_date ON accounts_receivable(expected_date) WHERE status IN ('pending', 'overdue');
```

---

# 10. Domínio Commercial

## 10.1 Tabela: `suppliers`

```sql
CREATE TABLE suppliers (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(255) NOT NULL,
    document        VARCHAR(18),                          -- CNPJ/CPF
    email           VARCHAR(255),
    phone           VARCHAR(30),
    contact_name    VARCHAR(255),
    
    address         JSONB,
    
    category        VARCHAR(50),                         -- animal_supplier, feed_supplier, vet
    
    notes           TEXT,
    is_active       BOOLEAN DEFAULT true,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);

CREATE INDEX idx_suppliers_name ON suppliers(name) WHERE deleted_at IS NULL;
CREATE INDEX idx_suppliers_category ON suppliers(category) WHERE deleted_at IS NULL;
```

## 10.2 Tabela: `customers`

```sql
CREATE TABLE customers (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            VARCHAR(255) NOT NULL,
    document        VARCHAR(18),
    email           VARCHAR(255),
    phone           VARCHAR(30),
    contact_name    VARCHAR(255),
    
    address         JSONB,
    
    customer_type   VARCHAR(50) NOT NULL DEFAULT 'slaughterhouse', -- slaughterhouse, broker, other
    
    notes           TEXT,
    is_active       BOOLEAN DEFAULT true,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);

CREATE INDEX idx_customers_type ON customers(customer_type) WHERE deleted_at IS NULL;
```

## 10.3 Tabela: `purchases`

```sql
CREATE TABLE purchases (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    supplier_id     UUID NOT NULL REFERENCES suppliers(id),
    farm_id         UUID NOT NULL REFERENCES farms(id),
    
    purchase_date   DATE NOT NULL,
    
    total_amount    NUMERIC(19,4) NOT NULL,
    freight_cost    NUMERIC(19,4) DEFAULT 0,
    
    status          VARCHAR(50) NOT NULL DEFAULT 'completed', -- draft, completed, cancelled
    
    document_number VARCHAR(100),
    
    notes           TEXT,
    attachments     JSONB DEFAULT '[]',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);

CREATE INDEX idx_purchases_supplier ON purchases(supplier_id);
CREATE INDEX idx_purchases_farm ON purchases(farm_id);
CREATE INDEX idx_purchases_date ON purchases(purchase_date);
```

## 10.4 Tabela: `purchase_items`

```sql
CREATE TABLE purchase_items (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    purchase_id     UUID NOT NULL REFERENCES purchases(id),
    animal_id       UUID REFERENCES animals(id),         -- Vinculado após cadastro
    
    description     VARCHAR(255) NOT NULL,
    quantity        INTEGER NOT NULL DEFAULT 1,
    unit_price      NUMERIC(19,4) NOT NULL,
    total_price     NUMERIC(19,4) NOT NULL,
    
    category        VARCHAR(50),                         -- animal, feed, medicine, other
    
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ
);

CREATE INDEX idx_purchase_items_purchase ON purchase_items(purchase_id);
```

## 10.5 Tabela: `sales`

```sql
CREATE TABLE sales (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    lot_id          UUID NOT NULL REFERENCES lots(id),
    customer_id     UUID NOT NULL REFERENCES customers(id),
    farm_id         UUID NOT NULL REFERENCES farms(id),
    
    sale_date       DATE NOT NULL,
    
    quantity        INTEGER NOT NULL,                    -- Quantidade de animais
    total_weight_kg NUMERIC(12,3) NOT NULL,
    total_weight_arroba NUMERIC(12,3) NOT NULL,
    
    price_per_arroba NUMERIC(19,4) NOT NULL,
    gross_amount    NUMERIC(19,4) NOT NULL,              -- Valor bruto
    
    discounts       NUMERIC(19,4) DEFAULT 0,
    bonuses         NUMERIC(19,4) DEFAULT 0,
    commissions     NUMERIC(19,4) DEFAULT 0,
    taxes           NUMERIC(19,4) DEFAULT 0,
    net_amount      NUMERIC(19,4) NOT NULL,              -- Valor líquido
    
    profit_loss     NUMERIC(19,4),                        -- Lucro/prejuízo da venda
    
    status          VARCHAR(50) NOT NULL DEFAULT 'completed',
    
    document_number VARCHAR(100),
    
    notes           TEXT,
    attachments     JSONB DEFAULT '[]',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);

CREATE INDEX idx_sales_lot ON sales(lot_id);
CREATE INDEX idx_sales_customer ON sales(customer_id);
CREATE INDEX idx_sales_farm ON sales(farm_id);
CREATE INDEX idx_sales_date ON sales(sale_date);
```

## 10.6 Tabela: `sale_items`

```sql
CREATE TABLE sale_items (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sale_id         UUID NOT NULL REFERENCES sales(id),
    animal_id       UUID NOT NULL REFERENCES animals(id),
    
    weight_kg       NUMERIC(10,3) NOT NULL,
    weight_arroba   NUMERIC(10,3) NOT NULL,
    price_amount    NUMERIC(19,4) NOT NULL,
    
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_sale_items_sale ON sale_items(sale_id);
CREATE INDEX idx_sale_items_animal ON sale_items(animal_id);
```

---

# 11. Domínio Analytics

Resultados pré-calculados para dashboards e relatórios.

## 11.1 Tabela: `indicators`

Indicadores agregados por lote, atualizados por eventos.

```sql
CREATE TABLE indicators (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    lot_id          UUID NOT NULL REFERENCES lots(id),
    farm_id         UUID NOT NULL REFERENCES farms(id),
    
    -- Datas de referência
    period_start    DATE NOT NULL,
    period_end      DATE NOT NULL,
    
    -- KPIs calculados
    roi_percent             NUMERIC(8,4),
    gross_margin_percent    NUMERIC(8,4),
    net_margin_percent      NUMERIC(8,4),
    profit_per_head         NUMERIC(19,4),
    profit_per_arroba       NUMERIC(19,4),
    gmd_kg                  NUMERIC(8,3),
    cost_per_day            NUMERIC(19,4),
    cost_per_kg_gained      NUMERIC(19,4),
    feed_conversion         NUMERIC(8,3),
    
    -- Dados das contas
    capital_invested        NUMERIC(19,4),
    total_costs             NUMERIC(19,4),
    total_revenues          NUMERIC(19,4),
    net_result              NUMERIC(19,4),
    
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    
    UNIQUE (lot_id, period_start, period_end)
);

CREATE INDEX idx_indicators_lot ON indicators(lot_id);
CREATE INDEX idx_indicators_farm ON indicators(farm_id);
CREATE INDEX idx_indicators_period ON indicators(period_end DESC);
```

## 11.2 Tabela: `dashboards`

Dashboards salvos por usuário.

```sql
CREATE TABLE dashboards (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL,
    name            VARCHAR(255) NOT NULL,
    config          JSONB NOT NULL,                       -- Layout, widgets, filtros
    is_default      BOOLEAN DEFAULT false,
    
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);

CREATE INDEX idx_dashboards_user ON dashboards(user_id) WHERE deleted_at IS NULL;
```

## 11.3 Tabela: `reports`

Relatórios salvos/agendados.

```sql
CREATE TABLE reports (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL,
    name            VARCHAR(255) NOT NULL,
    report_type     VARCHAR(50) NOT NULL,                 -- financial, livestock, combined
    config          JSONB NOT NULL,                       -- Filtros, agrupamentos, período
    format          VARCHAR(10) DEFAULT 'pdf',            -- pdf, xlsx, csv
    
    last_generated_at TIMESTAMPTZ,
    is_scheduled    BOOLEAN DEFAULT false,
    schedule_rule   JSONB,                                -- Cron expression, recipients
    
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);
```

---

# 12. Domínios de Suporte

## 12.1 Domínio Assets

### Tabela: `documents`

```sql
CREATE TABLE documents (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    -- Polimórfico: pertence a qualquer entidade
    entity_type     VARCHAR(100) NOT NULL,                -- lot, animal, cost, sale
    entity_id       UUID NOT NULL,
    
    name            VARCHAR(255) NOT NULL,
    file_path       VARCHAR(500) NOT NULL,
    file_type       VARCHAR(50) NOT NULL,                 -- pdf, image, spreadsheet
    file_size       INTEGER,                              -- Bytes
    mime_type       VARCHAR(100),
    
    tags            JSONB DEFAULT '[]',
    
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);

CREATE INDEX idx_documents_entity ON documents(entity_type, entity_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_documents_type ON documents(file_type);
```

### Tabela: `images`

```sql
CREATE TABLE images (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    entity_type     VARCHAR(100) NOT NULL,
    entity_id       UUID NOT NULL,
    
    name            VARCHAR(255),
    file_path       VARCHAR(500) NOT NULL,
    thumbnail_path  VARCHAR(500),
    file_size       INTEGER,
    width           INTEGER,
    height          INTEGER,
    
    tags            JSONB DEFAULT '[]',
    
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    deleted_at      TIMESTAMPTZ,
    created_by      UUID NOT NULL
);

CREATE INDEX idx_images_entity ON images(entity_type, entity_id) WHERE deleted_at IS NULL;
```

## 12.2 Domínio Notification

### Tabela: `notifications`

```sql
CREATE TABLE notifications (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL,
    
    type            VARCHAR(50) NOT NULL,                 -- alert, reminder, info, warning
    title           VARCHAR(255) NOT NULL,
    body            TEXT NOT NULL,
    
    channel         VARCHAR(50) NOT NULL DEFAULT 'in_app', -- in_app, email, push
    
    -- Referência opcional
    entity_type     VARCHAR(100),
    entity_id       UUID,
    action_url      VARCHAR(500),
    
    is_read         BOOLEAN DEFAULT false,
    read_at         TIMESTAMPTZ,
    sent_at         TIMESTAMPTZ,
    
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by      UUID                               -- NULL para notificações do sistema
);

CREATE INDEX idx_notifications_user ON notifications(user_id, is_read);
CREATE INDEX idx_notifications_created ON notifications(created_at DESC);
```

### Tabela: `notification_templates`

```sql
CREATE TABLE notification_templates (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    code            VARCHAR(100) NOT NULL UNIQUE,          -- 'lot.profit.alert'
    name            VARCHAR(255) NOT NULL,
    
    subject_template VARCHAR(255),
    body_template   TEXT NOT NULL,
    
    channels        JSONB DEFAULT '["in_app"]',           -- Canais disponíveis
    
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);
```

### Tabela: `user_notification_preferences`

```sql
CREATE TABLE user_notification_preferences (
    user_id         UUID NOT NULL,
    notification_code VARCHAR(100) NOT NULL,
    
    in_app          BOOLEAN DEFAULT true,
    email           BOOLEAN DEFAULT false,
    push            BOOLEAN DEFAULT false,
    
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    
    PRIMARY KEY (user_id, notification_code)
);
```

## 12.3 Domínio AI

### Tabela: `recommendations`

```sql
CREATE TABLE recommendations (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    lot_id          UUID REFERENCES lots(id),
    
    type            VARCHAR(50) NOT NULL,                 -- sell, hold, buy, cost_reduction
    title           VARCHAR(255) NOT NULL,
    description     TEXT NOT NULL,
    
    confidence      NUMERIC(4,3),                         -- 0.000 a 1.000
    
    impact_estimate NUMERIC(19,4),                        -- Impacto financeiro estimado
    
    is_dismissed    BOOLEAN DEFAULT false,
    dismissed_by    UUID,
    dismissed_at    TIMESTAMPTZ,
    
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_recommendations_lot ON recommendations(lot_id) WHERE NOT is_dismissed;
```

### Tabela: `alerts`

```sql
CREATE TABLE alerts (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    lot_id          UUID REFERENCES lots(id),
    
    type            VARCHAR(50) NOT NULL,                 -- gmd_drop, cost_spike, sell_window
    severity        VARCHAR(20) NOT NULL DEFAULT 'warning', -- info, warning, critical
    
    title           VARCHAR(255) NOT NULL,
    message         TEXT NOT NULL,
    
    is_active       BOOLEAN DEFAULT true,
    resolved_at     TIMESTAMPTZ,
    
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_alerts_lot ON alerts(lot_id) WHERE is_active;
CREATE INDEX idx_alerts_severity ON alerts(severity) WHERE is_active;
```

### Tabela: `simulations`

```sql
CREATE TABLE simulations (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL,
    lot_id          UUID REFERENCES lots(id),
    
    name            VARCHAR(255),
    scenario_type   VARCHAR(50) NOT NULL,                 -- sell_now, sell_later, buy_more
    input_params    JSONB NOT NULL,                       -- Parâmetros da simulação
    result          JSONB NOT NULL,                       -- Resultado calculado
    
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by      UUID NOT NULL
);

CREATE INDEX idx_simulations_user ON simulations(user_id);
```

---

# 13. Tabelas de Infraestrutura

## 13.1 Tabela: `outbox`

Garantia de publicação de eventos (Transactional Outbox Pattern).

```sql
CREATE TABLE outbox (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    event_type      VARCHAR(200) NOT NULL,                -- AnimalWeighed, ExpenseCreated
    event_data      JSONB NOT NULL,                       -- Payload completo do evento
    aggregate_type  VARCHAR(100) NOT NULL,                -- Animal, Lot, Cost
    aggregate_id    UUID NOT NULL,
    
    status          VARCHAR(20) NOT NULL DEFAULT 'pending', -- pending, published, failed
    published_at    TIMESTAMPTZ,
    retry_count     INTEGER DEFAULT 0,
    last_error      TEXT,
    next_retry_at   TIMESTAMPTZ,
    
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_outbox_status ON outbox(status) WHERE status = 'pending';
CREATE INDEX idx_outbox_created ON outbox(created_at);
```

## 13.2 Tabela: `audit_logs` (Tenant)

Auditoria de todas as mutações no tenant.

```sql
CREATE TABLE audit_logs (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id         UUID NOT NULL,
    
    event           VARCHAR(100) NOT NULL,                -- AnimalWeighed, CostCreated
    entity_type     VARCHAR(100) NOT NULL,                -- Animal, Cost, Lot
    entity_id       UUID NOT NULL,
    
    old_values      JSONB,
    new_values      JSONB,
    
    ip_address      VARCHAR(45),
    user_agent      TEXT,
    
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_audit_logs_entity ON audit_logs(entity_type, entity_id);
CREATE INDEX idx_audit_logs_user ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_event ON audit_logs(event);
CREATE INDEX idx_audit_logs_created ON audit_logs(created_at DESC);
```

## 13.3 Tabela: `sync_journal`

Controle de sincronização para clientes mobile.

```sql
CREATE TABLE sync_journal (
    id              BIGSERIAL PRIMARY KEY,                -- Sequencial para pull ordenado
    
    entity_type     VARCHAR(100) NOT NULL,
    entity_id       UUID NOT NULL,
    operation       VARCHAR(20) NOT NULL,                 -- created, updated, deleted
    
    synced_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_sync_journal_id ON sync_journal(id);
CREATE INDEX idx_sync_journal_entity ON sync_journal(entity_type);
```

## 13.4 Tabela: `feature_flags_overrides`

Overrides de feature flags por tenant.

```sql
CREATE TABLE feature_flags_overrides (
    flag_name       VARCHAR(100) NOT NULL,
    is_active       BOOLEAN NOT NULL,
    target_type     VARCHAR(50) DEFAULT 'tenant',         -- tenant, user, role
    target_id       UUID,
    
    created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
    
    UNIQUE (flag_name, target_type, target_id)
);
```

---

# 14. Estratégia de Índices

## 14.1 Regras de Indexação

| Regra | Motivo |
|---|---|
| Toda FK deve ter índice | Performance em JOINs |
| Toda coluna com `WHERE` frequente deve ter índice | Reduzir sequential scans |
| Índices compostos: tenant_id/data → colunas de busca | Padrão de acesso multi-tenant |
| Índices parciais com `WHERE deleted_at IS NULL` | A maioria das consultas ignora soft deleted |
| Índices para colunas de ordenação (created_at, date) | Paginação e listagens |

## 14.2 Índices de Busca Textual

```sql
-- Busca por nome, brinco, código
CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE INDEX idx_animals_tag_trgm ON animals USING gin (tag gin_trgm_ops);
CREATE INDEX idx_lots_code_trgm ON lots USING gin (code gin_trgm_ops);
CREATE INDEX idx_suppliers_name_trgm ON suppliers USING gin (name gin_trgm_ops);
```

## 14.3 Índices Parciais (Performance)

```sql
-- Evitar indexar registros deletados
CREATE INDEX idx_animals_active ON animals (lot_id, status) WHERE deleted_at IS NULL;
CREATE INDEX idx_lots_active ON lots (farm_id, status) WHERE deleted_at IS NULL AND status = 'active';
CREATE INDEX idx_costs_pending ON costs (due_date) WHERE status = 'pending' AND deleted_at IS NULL;
```

## 14.4 Índices para Analytics

```sql
-- Suporte a queries de dashboard
CREATE INDEX idx_indicators_lot_period ON indicators (lot_id, period_end DESC);
CREATE INDEX idx_weight_records_lot_date ON weight_records (lot_id, weighed_at DESC);
CREATE INDEX idx_cash_flows_farm_date ON cash_flows (farm_id, entry_date);
```

---

# 15. Estratégia de Migrations

## 15.1 Estrutura de Diretórios

```
backend/database/migrations/
├── master/                              # Migrations do banco master
│   ├── 2026_07_06_000001_create_tenants_table.php
│   ├── 2026_07_06_000002_create_users_table.php
│   ├── 2026_07_06_000003_create_plans_table.php
│   └── ...
│
└── tenant/                              # Migrations dos bancos tenant
    ├── 2026_07_06_100001_create_companies_table.php
    ├── 2026_07_06_100002_create_farms_table.php
    ├── 2026_07_06_101001_create_lots_table.php
    ├── 2026_07_06_101002_create_animals_table.php
    └── ...
```

## 15.2 Deploy com Zero Downtime

1. Migration NUNCA remove coluna — adiciona nova, código usa nova, depois limpa
2. Colunas novas sempre com `DEFAULT` ou nullable
3. Índices criados com `CONCURRENTLY` em produção
4. Migrations são idempotentes (verificam existência antes de criar)

## 15.3 Rollback Seguro

- Migrations de schema: rollback com `php artisan migrate:rollback`
- Migrations de dados: sem rollback automático (restore de backup se necessário)
- Nunca fazer rollback em produção sem backup recente

## 15.4 Seed Data

```php
// Dados de referência — imutáveis ou raramente alterados
- Categorias financeiras padrão
- Perfis e permissões padrão
- Templates de notificação
- Configurações iniciais
```

---

# 16. Backup e Disaster Recovery

## 16.1 Política de Backup

| O quê | Frequência | Retenção | Ferramenta |
|---|---|---|---|
| Banco Master | Diário (02:00 UTC) | 90 dias | `pg_dump` |
| Bancos Tenant | Diário (staggered 02:00-04:00) | 90 dias | `pg_dump -Fc` |
| WAL Archives | Contínuo | 7 dias | `archive_command` |

## 16.2 Point-in-Time Recovery (PITR)

- WAL archiving habilitado em produção
- Permite restore para qualquer ponto nos últimos 7 dias
- Procedimento documentado e testado mensalmente

## 16.3 Restore por Tenant

```bash
# Restore de um tenant específico
pg_restore -d bovicontrol_t_{id} -c /backups/2026-07-06/bovicontrol_t_{id}.dump
```

Isolamento por tenant permite restore individual sem afetar outros clientes.

## 16.4 Testes de Recovery

- Simulação de disaster recovery a cada 30 dias
- Métrica: tempo de restore < 30 minutos para tenant individual
- Alertas: falha de backup notifica time de engenharia imediatamente

---

# Referências

| Documento | Conteúdo |
|---|---|
| `10-arquitetura.md` | Estratégia multi-tenant, domínios, eventos |
| `12-api.md` | Endpoints que consomem estas tabelas |
| `07-mvp.md` | Escopo funcional da V1 |
| `09-product-requirements-document.md` | Requisitos completos |

---

**Versão:** 1.0.0

**Status:** Draft

**Próximo documento:** `12-api.md`

**Última atualização:** Julho/2026
