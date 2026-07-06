# Documento de Especificação da API

**Documento:** 12-api.md

**Versão:** 1.0.0

**Status:** Draft

**Sprint:** 3 - Banco de Dados

**Autor:** Diorges Rocha + Claude

**Data:** Julho/2026

---

# 1. Objetivo e Escopo

## 1.1 Objetivo

Este documento define a especificação completa da API REST e WebSocket do BoviControl. Ele serve como contrato primário entre backend, frontend web, aplicativo mobile e futuras integrações de terceiros.

Toda funcionalidade descrita nos documentos anteriores (`09-PRD`, `07-MVP`) que envolva comunicação cliente-servidor está especificada aqui.

## 1.2 Público-Alvo

- **Frontend (React)** — consumo direto dos endpoints
- **Mobile (React Native)** — mesma API, consumo offline-first
- **QA** — base para testes de integração e contrato
- **Terceiros** — API pública (futuro)
- **DevOps** — monitoramento de endpoints

## 1.3 Relação com Outros Documentos

| Documento | Relação |
|---|---|
| `10-arquitetura.md` | Container API, stack, segurança |
| `11-database.md` | Tabelas que os endpoints manipulam |
| `09-product-requirements-document.md` | Funcionalidades expostas |
| `07-mvp.md` | Escopo V1 dos endpoints |

---

# 2. Convenções da API

## 2.1 Princípios REST

| Princípio | Aplicação |
|---|---|
| **Stateless** | Cada requisição contém todas as informações necessárias (JWT + Tenant ID) |
| **Resource-oriented** | URLs representam recursos, não operações |
| **HTTP verbs** | GET (ler), POST (criar), PUT/PATCH (atualizar), DELETE (soft delete) |
| **Plural nouns** | `/lots`, `/animals`, `/costs` |
| **HATEOAS** | Links de navegação no envelope (nível 3 quando necessário) |

## 2.2 Versionamento

```
/api/v1/lots
/api/v2/lots  (futuro)
```

- Versão via path (`v1`, `v2`)
- Breaking changes = nova versão
- Versão antiga mantida por 6 meses após depreciação
- Header `X-API-Version` como fallback para clientes que preferem header

## 2.3 Formato

- **Content-Type:** `application/json`
- **Charset:** UTF-8
- **Datas:** ISO 8601 (`2026-07-06T12:00:00-03:00`)
- **Datas sem hora:** `2026-07-06`
- **Monetário:** string com 4 casas decimais (`"15450.0000"`)
- **IDs:** UUID v7 string (`"550e8400-e29b-41d4-a716-446655440000"`)
- **Booleans:** `true`/`false` (nunca `0`/`1`)

## 2.4 Nomenclatura de Campos

- **snake_case** em JSON (padrão PHP/Laravel)
- Frontend converte para camelCase via camada de adaptação

```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "lot_id": "660e8400-e29b-41d4-a716-446655440001",
  "weight_kg": 520.500,
  "weighed_at": "2026-07-06T12:00:00-03:00",
  "created_by": "770e8400-e29b-41d4-a716-446655440002"
}
```

## 2.5 Códigos de Status HTTP

| Código | Significado | Quando usar |
|---|---|---|
| `200` | OK | GET, PUT, PATCH bem-sucedidos |
| `201` | Created | POST que criou recurso |
| `204` | No Content | DELETE bem-sucedido (sem corpo) |
| `400` | Bad Request | Validação, payload inválido |
| `401` | Unauthorized | Token ausente, expirado ou inválido |
| `403` | Forbidden | Sem permissão para o recurso |
| `404` | Not Found | Recurso não encontrado |
| `409` | Conflict | Violação de unicidade ou estado |
| `422` | Unprocessable Entity | Erro de validação |
| `429` | Too Many Requests | Rate limit excedido |
| `500` | Internal Server Error | Erro inesperado |

## 2.6 Envelope de Resposta

### Sucesso — Item único

```json
{
  "data": {
    "id": "550e8400-...",
    "code": "L18",
    "status": "active"
  }
}
```

### Sucesso — Coleção

```json
{
  "data": [
    { "id": "...", "code": "L18" },
    { "id": "...", "code": "L19" }
  ],
  "meta": {
    "current_page": 1,
    "per_page": 20,
    "total": 45,
    "has_more": true
  },
  "links": {
    "first": "/api/v1/lots?page=1",
    "next": "/api/v1/lots?page=2",
    "prev": null,
    "last": "/api/v1/lots?page=3"
  }
}
```

### Erro

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "The given data was invalid.",
    "details": [
      {
        "field": "weight_kg",
        "message": "O peso deve ser maior que zero.",
        "code": "min"
      },
      {
        "field": "lot_id",
        "message": "O lote informado não existe.",
        "code": "exists"
      }
    ],
    "request_id": "880e8400-e29b-41d4-a716-446655440003"
  }
}
```

---

# 3. Autenticação e Autorização

## 3.1 Headers Obrigatórios

Toda requisição autenticada deve incluir:

```http
Authorization: Bearer <access_token>
X-Tenant-Id: 550e8400-e29b-41d4-a716-446655440000
Accept: application/json
Content-Type: application/json
```

## 3.2 Fluxo de Autenticação

```
┌──────────┐                      ┌──────────┐
│  Client  │                      │   API    │
└────┬─────┘                      └────┬─────┘
     │                                 │
     │ POST /api/v1/auth/login         │
     │ {email, password, tenant_id}    │
     │────────────────────────────────▶│
     │                                 │
     │ {access_token, refresh_token,   │
     │  expires_in: 900}               │
     │◀────────────────────────────────│
     │                                 │
     │ ... 15 minutos depois ...       │
     │                                 │
     │ GET /api/v1/lots                │
     │ Authorization: Bearer ...       │
     │────────────────────────────────▶│
     │                                 │
     │ 401 Unauthorized                │
     │◀────────────────────────────────│
     │                                 │
     │ POST /api/v1/auth/refresh       │
     │ {refresh_token}                 │
     │────────────────────────────────▶│
     │                                 │
     │ {access_token, refresh_token,   │
     │  expires_in: 900}               │
     │◀────────────────────────────────│
```

## 3.3 Token Claims (JWT Payload)

```json
{
  "sub": "user-uuid",
  "tenant": "tenant-uuid",
  "role": "tenant_admin",
  "permissions": ["lots.create", "animals.read", "costs.*"],
  "iat": 1720270800,
  "exp": 1720271700,
  "jti": "unique-token-id"
}
```

## 3.4 RBAC — Mapeamento por Role

| Role | Permissões |
|---|---|
| `tenant_admin` | `*` (todas as operações no tenant) |
| `manager` | `lots.*`, `animals.*`, `costs.*`, `revenues.*`, `sales.*`, `purchases.*`, `reports.*`, `indicators.read` |
| `operator` | `lots.read`, `animals.*`, `weights.*`, `costs.create`, `costs.read`, `health.*` |
| `viewer` | `*.read` (somente leitura em todos os recursos) |
| `consultant` | `*.read` (multi-tenant, acesso leitura) |

---

# 4. Paginação, Filtros e Ordenação

## 4.1 Paginação

### Cursor-based (recomendado para feeds/timeline)

```http
GET /api/v1/animals?cursor=550e8400-...&limit=50
```

```json
{
  "data": [...],
  "meta": {
    "cursor": "550e8400-...",
    "has_more": true,
    "limit": 50
  }
}
```

### Offset (para listagens com navegação numérica)

```http
GET /api/v1/lots?page=2&per_page=20
```

- `per_page`: 1–100 (default: 20)
- `page`: 1-based

## 4.2 Filtros

```http
GET /api/v1/animals?filter[status]=active&filter[lot_id]=uuid&filter[search]=Nelore
```

Operadores suportados:

| Operador | Formato | Exemplo |
|---|---|---|
| Igual | `filter[field]=value` | `filter[status]=active` |
| Lista | `filter[field]=a,b,c` | `filter[status]=active,sold` |
| Range | `filter[field]=min,max` | `filter[weight_kg]=400,500` |
| Data desde | `filter[field_from]=date` | `filter[created_from]=2026-01-01` |
| Data até | `filter[field_to]=date` | `filter[created_to]=2026-06-30` |
| Busca | `filter[search]=termo` | `filter[search]=L18` |

## 4.3 Ordenação

```http
GET /api/v1/animals?sort=-weight_kg&sort=tag
```

- `-` prefixo = decrescente
- Múltiplos `sort` params = ordenação composta

## 4.4 Includes (Eager Loading)

```http
GET /api/v1/lots/550e8400-...?include=farm,last_weight
```

```json
{
  "data": {
    "id": "...",
    "code": "L18",
    "farm": { "id": "...", "name": "Fazenda São João" },
    "last_weight": { "weight_kg": 520.5, "weighed_at": "..." }
  }
}
```

## 4.5 Campos Esparsos

```http
GET /api/v1/lots?fields=id,code,status,quantity,avg_weight_kg
```

---

# 5. Endpoints — Identity & Auth

## 5.1 Login

```http
POST /api/v1/auth/login
```

**Request:**
```json
{
  "email": "joao@fazenda.com.br",
  "password": "********",
  "tenant_slug": "fazenda-sao-joao"
}
```

**Response `200`:**
```json
{
  "data": {
    "access_token": "eyJhbGciOi...",
    "refresh_token": "8a7d9f6e...",
    "token_type": "Bearer",
    "expires_in": 900,
    "user": {
      "id": "uuid",
      "name": "João Silva",
      "email": "joao@fazenda.com.br",
      "role": "tenant_admin",
      "tenant": {
        "id": "uuid",
        "name": "Fazenda São João",
        "slug": "fazenda-sao-joao"
      }
    }
  }
}
```

**Erros:** `401` credenciais inválidas, `403` tenant suspenso.

---

## 5.2 Refresh Token

```http
POST /api/v1/auth/refresh
```

**Request:**
```json
{
  "refresh_token": "8a7d9f6e..."
}
```

**Response `200`:** mesmo schema do login (novo par de tokens).

---

## 5.3 Logout

```http
POST /api/v1/auth/logout
```

**Headers:** `Authorization: Bearer ...`

**Response `204`** (token adicionado à blacklist).

---

## 5.4 Forgot Password

```http
POST /api/v1/auth/forgot-password
```

**Request:**
```json
{
  "email": "joao@fazenda.com.br"
}
```

**Response `200`:**
```json
{
  "data": {
    "message": "Se o e-mail existir, um link de recuperação será enviado."
  }
}
```

---

## 5.5 Reset Password

```http
POST /api/v1/auth/reset-password
```

**Request:**
```json
{
  "token": "reset-token-from-email",
  "password": "nova-senha-segura",
  "password_confirmation": "nova-senha-segura"
}
```

**Response `200`.**

---

## 5.6 Listar Usuários do Tenant

```http
GET /api/v1/users
```

**Query:** `?filter[role]=operator&filter[status]=active&sort=name`

**Response `200`:**
```json
{
  "data": [
    {
      "id": "uuid",
      "name": "Maria Santos",
      "email": "maria@fazenda.com.br",
      "phone": "+55 67 99999-0000",
      "role": "operator",
      "is_active": true,
      "last_login_at": "2026-07-05T08:30:00-03:00",
      "created_at": "2026-01-15T10:00:00-03:00"
    }
  ],
  "meta": { "total": 12, "per_page": 20, "current_page": 1, "has_more": false }
}
```

---

## 5.7 Criar Usuário (Convite)

```http
POST /api/v1/users
```

**Permissão:** `users.create` (tenant_admin, manager)

**Request:**
```json
{
  "name": "Maria Santos",
  "email": "maria@fazenda.com.br",
  "phone": "+55 67 99999-0000",
  "role": "operator",
  "send_invite": true
}
```

**Response `201`:** recurso criado. E-mail de convite enfileirado.

---

## 5.8 Ver Usuário

```http
GET /api/v1/users/{id}
```

---

## 5.9 Atualizar Usuário

```http
PUT /api/v1/users/{id}
```

**Request:**
```json
{
  "name": "Maria S. Silva",
  "role": "manager",
  "is_active": true
}
```

---

## 5.10 Desativar Usuário

```http
DELETE /api/v1/users/{id}
```

**Response `204`** (soft delete — usuário desativado, não removido).

---

# 6. Endpoints — Administration

## 6.1 Empresas

### Listar

```http
GET /api/v1/companies
```

Permissão: `companies.read`

### Criar

```http
POST /api/v1/companies
```

Permissão: `companies.create` (tenant_admin)

**Request:**
```json
{
  "name": "Agropecuária São João Ltda",
  "trading_name": "Fazenda São João",
  "document": "00.000.000/0001-00",
  "email": "contato@fazendasaojoao.com.br",
  "phone": "+55 67 3333-0000",
  "address": {
    "street": "Rodovia BR-163, Km 500",
    "number": "s/n",
    "city": "Campo Grande",
    "state": "MS",
    "zip": "79000-000"
  }
}
```

### Visualizar

```http
GET /api/v1/companies/{id}
```

### Atualizar

```http
PUT /api/v1/companies/{id}
```

### Excluir

```http
DELETE /api/v1/companies/{id}
```

**Response `204`** (soft delete).

---

## 6.2 Fazendas

### Listar

```http
GET /api/v1/farms
```

**Query:** `?filter[company_id]=uuid&filter[status]=active&sort=name`

### Criar

```http
POST /api/v1/farms
```

Permissão: `farms.create`

**Request:**
```json
{
  "company_id": "uuid",
  "name": "Fazenda Santa Rita",
  "code": "FSR-01",
  "total_area_ha": 1250.50,
  "usable_area_ha": 980.00,
  "capacity": 3000,
  "address": {
    "street": "Estrada Municipal, Km 12",
    "city": "Ribas do Rio Pardo",
    "state": "MS",
    "zip": "79180-000"
  },
  "coordinates": {
    "lat": -20.4435,
    "lng": -53.7593
  }
}
```

**Response `201`:**
```json
{
  "data": {
    "id": "uuid",
    "company_id": "uuid",
    "name": "Fazenda Santa Rita",
    "code": "FSR-01",
    "total_area_ha": 1250.50,
    "usable_area_ha": 980.00,
    "capacity": 3000,
    "status": "active",
    "address": {...},
    "coordinates": {...},
    "created_at": "2026-07-06T12:00:00-03:00"
  }
}
```

### Visualizar

```http
GET /api/v1/farms/{id}
```

**Query:** `?include=active_lots_count,total_animals`

```json
{
  "data": {
    "id": "uuid",
    "name": "Fazenda Santa Rita",
    "active_lots_count": 5,
    "total_animals": 1250,
    "...": "..."
  }
}
```

### Atualizar

```http
PUT /api/v1/farms/{id}
```

### Excluir

```http
DELETE /api/v1/farms/{id}
```

**Regra:** só pode excluir fazenda sem lotes ativos. `409` caso contrário.

---

# 7. Endpoints — Livestock

## 7.1 Lotes

### Listar

```http
GET /api/v1/lots
```

**Query:** `?filter[farm_id]=uuid&filter[status]=active&filter[category]=fattening&sort=-start_date&include=farm`

**Response `200`:**
```json
{
  "data": [
    {
      "id": "uuid",
      "farm_id": "uuid",
      "code": "L18",
      "category": "fattening",
      "purpose": "fattening",
      "quantity": 350,
      "avg_weight_kg": 520.500,
      "avg_weight_arroba": 34.700,
      "gmd_kg": 1.250,
      "days_in_feedlot": 45,
      "capital_invested": "245000.0000",
      "total_costs": "32500.0000",
      "expected_profit": "85000.0000",
      "roi_percent": 12.5000,
      "status": "active",
      "start_date": "2026-05-22",
      "expected_end_date": "2026-08-15",
      "farm": { "id": "uuid", "name": "Fazenda Santa Rita" },
      "created_at": "2026-05-22T10:00:00-03:00"
    }
  ],
  "meta": { "total": 8, "per_page": 20, "current_page": 1, "has_more": false }
}
```

### Criar

```http
POST /api/v1/lots
```

Permissão: `lots.create`

**Request:**
```json
{
  "farm_id": "uuid",
  "code": "L22",
  "description": "Lote de engorda - Compra Leilão Maio/26",
  "category": "fattening",
  "purpose": "fattening",
  "start_date": "2026-07-06",
  "expected_end_date": "2026-10-15",
  "notes": "Animais adquiridos no leilão virtual"
}
```

**Response `201`.**

**Regras:**
- `code` deve ser único por fazenda
- `start_date` não pode ser futura
- Evento disparado: `LotCreated`

### Visualizar

```http
GET /api/v1/lots/{id}
```

**Query:** `?include=farm,last_weights,indicators,summary`

```json
{
  "data": {
    "id": "uuid",
    "code": "L18",
    "...": "...",
    "summary": {
      "capital_invested": "245000.0000",
      "total_costs": "32500.0000",
      "total_revenues": "0.0000",
      "net_position": "-277500.0000",
      "roi_percent": null,
      "profit_per_head": null
    },
    "indicators": {
      "gmd_kg": 1.250,
      "days_in_feedlot": 45,
      "cost_per_day": "722.2200",
      "cost_per_kg_gained": "3.8500"
    }
  }
}
```

### Atualizar

```http
PUT /api/v1/lots/{id}
```

**Request:**
```json
{
  "description": "Lote de engorda - Atualizado",
  "expected_end_date": "2026-11-01",
  "notes": "Prazo estendido para buscar melhor janela de venda"
}
```

**Regras:**
- Lote fechado (`status = closed`) não pode ser editado: `409 Conflict`

### Encerrar Lote

```http
POST /api/v1/lots/{id}/close
```

Permissão: `lots.update`

**Request:**
```json
{
  "end_date": "2026-08-01",
  "notes": "Lote encerrado após venda total"
}
```

**Regras:**
- Todos os animais devem ter `status` final (sold, died, transferred)
- Caso contrário: `409 Conflict` com lista de animais pendentes
- Evento disparado: `LotClosed`

### Excluir

```http
DELETE /api/v1/lots/{id}
```

**Regra:** só pode excluir lote sem animais vinculados. `409` caso contrário.

---

## 7.2 Animais

### Listar

```http
GET /api/v1/animals
```

**Query:** `?filter[lot_id]=uuid&filter[status]=active&filter[search]=N123&sort=tag&per_page=50`

**Response `200`:**
```json
{
  "data": [
    {
      "id": "uuid",
      "lot_id": "uuid",
      "farm_id": "uuid",
      "tag": "N123",
      "rfid": null,
      "sex": "male",
      "breed": "Nelore",
      "category": "yearling",
      "initial_weight_kg": 380.000,
      "current_weight_kg": 462.500,
      "current_weight_arroba": 30.833,
      "entry_date": "2026-05-22",
      "last_weight_date": "2026-07-01",
      "status": "active",
      "created_at": "2026-05-22T10:30:00-03:00"
    }
  ],
  "meta": { "total": 350, "per_page": 50, "current_page": 1, "has_more": true }
}
```

### Criar

```http
POST /api/v1/animals
```

Permissão: `animals.create`

**Request (individual):**
```json
{
  "lot_id": "uuid",
  "farm_id": "uuid",
  "tag": "N123",
  "rfid": "9770000000000000000000",
  "sex": "male",
  "breed": "Nelore",
  "category": "yearling",
  "origin": "purchased",
  "supplier_id": "uuid",
  "purchase_date": "2026-05-20",
  "initial_weight_kg": 380.000,
  "entry_date": "2026-05-22",
  "purchase_cost": "3200.0000",
  "notes": "Animal adquirido no leilão"
}
```

**Response `201`.**

**Evento disparado:** `AnimalPurchased` (caso `origin = purchased`)

### Criação em Lote

```http
POST /api/v1/animals/bulk
```

**Request:**
```json
{
  "lot_id": "uuid",
  "farm_id": "uuid",
  "animals": [
    {
      "tag": "N124",
      "sex": "male",
      "breed": "Nelore",
      "category": "yearling",
      "initial_weight_kg": 385.000,
      "purchase_cost": "3250.0000"
    },
    {
      "tag": "N125",
      "sex": "male",
      "breed": "Nelore",
      "category": "yearling",
      "initial_weight_kg": 378.000,
      "purchase_cost": "3180.0000"
    }
  ]
}
```

**Response `201`:**
```json
{
  "data": {
    "created": 2,
    "failed": 0,
    "animals": [{ "id": "...", "tag": "N124" }, { "id": "...", "tag": "N125" }]
  }
}
```

**Limite:** máximo 200 animais por requisição.

### Visualizar

```http
GET /api/v1/animals/{id}
```

**Query:** `?include=lot,weights,health_records`

```json
{
  "data": {
    "id": "uuid",
    "tag": "N123",
    "...": "...",
    "lot": { "id": "uuid", "code": "L18" },
    "weights": [
      { "weight_kg": 380.000, "weighed_at": "2026-05-22" },
      { "weight_kg": 420.500, "weighed_at": "2026-06-15" },
      { "weight_kg": 462.500, "weighed_at": "2026-07-01" }
    ],
    "weight_progress": {
      "total_gain_kg": 82.500,
      "gmd_kg": 1.650,
      "days_tracked": 50
    }
  }
}
```

### Atualizar

```http
PUT /api/v1/animals/{id}
```

**Request:**
```json
{
  "tag": "N123-A",
  "rfid": "9770000000000000000001",
  "breed": "Nelore PO",
  "notes": "Atualização de identificação"
}
```

### Excluir

```http
DELETE /api/v1/animals/{id}
```

**Regra:** só pode excluir animal sem registros vinculados (vendas, pesagens pós-exclusão). `409` caso contrário. Soft delete.

---

## 7.3 Pesagens

### Listar Pesagens de um Animal

```http
GET /api/v1/animals/{id}/weights
```

**Query:** `?sort=-weighed_at&per_page=30`

### Registrar Pesagem Individual

```http
POST /api/v1/animals/{id}/weights
```

Permissão: `weights.create`

**Request:**
```json
{
  "weight_kg": 475.000,
  "weighed_at": "2026-07-06",
  "method": "manual",
  "notes": "Pesagem mensal"
}
```

**Response `201`:**
```json
{
  "data": {
    "id": "uuid",
    "animal_id": "uuid",
    "weight_kg": 475.000,
    "weight_arroba": 31.667,
    "weighed_at": "2026-07-06",
    "days_since_last": 5,
    "weight_gain_kg": 12.500,
    "gmd_kg": 2.500,
    "method": "manual",
    "created_at": "2026-07-06T12:00:00-03:00"
  }
}
```

**Evento disparado:** `AnimalWeighed`

**Regras:**
- `weighed_at` não pode ser futura
- `weight_kg` deve ser > 0
- Peso não pode variar mais de 30% em 30 dias (alerta, não bloqueio)

### Pesagem em Lote

```http
POST /api/v1/weights/bulk
```

Permissão: `weights.create`

**Request:**
```json
{
  "weighed_at": "2026-07-06",
  "method": "scale",
  "records": [
    { "animal_id": "uuid", "weight_kg": 475.000 },
    { "animal_id": "uuid", "weight_kg": 462.000 },
    { "animal_id": "uuid", "weight_kg": 489.500 }
  ]
}
```

**Response `201`:**
```json
{
  "data": {
    "created": 3,
    "failed": 0,
    "records": [...]
  }
}
```

**Limite:** 500 animais por requisição.

---

## 7.4 Sanidade

### Listar Registros

```http
GET /api/v1/health-records
```

**Query:** `?filter[animal_id]=uuid&filter[record_type]=vaccine&sort=-administered_at`

### Criar Registro

```http
POST /api/v1/health-records
```

Permissão: `health.create`

**Request:**
```json
{
  "animal_id": "uuid",
  "lot_id": "uuid",
  "record_type": "vaccine",
  "description": "Vacina contra Febre Aftosa",
  "product": "Aftovax 50ml",
  "dosage": "5ml",
  "administered_by": "Dr. Carlos Veterinário",
  "administered_at": "2026-07-06",
  "next_dose_at": "2026-11-06",
  "cost": "12.5000",
  "notes": "Dose de reforço"
}
```

### Registro em Lote

```http
POST /api/v1/health-records/bulk
```

```json
{
  "record_type": "vaccine",
  "description": "Vacina contra Febre Aftosa",
  "product": "Aftovax 50ml",
  "administered_by": "Dr. Carlos Veterinário",
  "administered_at": "2026-07-06",
  "animal_ids": ["uuid1", "uuid2", "uuid3"]
}
```

---

## 7.5 Mortalidade

### Registrar Morte

```http
POST /api/v1/mortality-records
```

Permissão: `mortality.create`

**Request:**
```json
{
  "animal_id": "uuid",
  "lot_id": "uuid",
  "death_date": "2026-07-05",
  "cause": "disease",
  "cause_detail": "Pneumonia confirmada por veterinário",
  "weight_at_death": 450.000,
  "notes": "Animal apresentou sintomas por 3 dias antes do óbito"
}
```

**Response `201`.**

**Evento disparado:** `AnimalDied`

**Efeitos:**
- Animal marcado como `status = died`
- Lote atualizado (quantidade -1)
- Perda financeira calculada automaticamente
- Notificação gerada para o gerente

---

## 7.6 Movimentações

### Transferir Animal

```http
POST /api/v1/movements
```

Permissão: `movements.create`

**Request:**
```json
{
  "animal_id": "uuid",
  "from_lot_id": "uuid",
  "to_lot_id": "uuid",
  "from_farm_id": "uuid",
  "to_farm_id": "uuid",
  "movement_type": "transfer",
  "movement_date": "2026-07-06",
  "reason": "Reagrupamento por peso"
}
```

**Evento disparado:** `AnimalMoved`

---

# 8. Endpoints — Financial

## 8.1 Categorias

### Listar

```http
GET /api/v1/categories
```

**Query:** `?filter[type]=cost&sort=name`

**Response `200`:**
```json
{
  "data": [
    { "id": "uuid", "name": "Frete", "type": "cost", "icon": "truck", "color": "#EF4444", "is_system": true },
    { "id": "uuid", "name": "Medicamentos", "type": "cost", "icon": "pill", "color": "#F59E0B", "is_system": true },
    { "id": "uuid", "name": "Ração", "type": "cost", "icon": "grain", "color": "#8B5CF6", "is_system": true }
  ]
}
```

### Criar

```http
POST /api/v1/categories
```

Permissão: `categories.create`

**Request:**
```json
{
  "name": "Consultoria Técnica",
  "type": "cost",
  "icon": "briefcase",
  "color": "#3B82F6"
}
```

**Response `201`.**

---

## 8.2 Custos

### Listar

```http
GET /api/v1/costs
```

**Query:** `?filter[lot_id]=uuid&filter[category_id]=uuid&filter[status]=pending&filter[cost_from]=2026-06-01&filter[cost_to]=2026-07-06&sort=-cost_date`

**Response `200`:**
```json
{
  "data": [
    {
      "id": "uuid",
      "lot_id": "uuid",
      "farm_id": "uuid",
      "category": { "id": "uuid", "name": "Ração", "type": "cost" },
      "description": "Compra de ração - 5 toneladas",
      "amount": "12500.0000",
      "cost_date": "2026-07-01",
      "due_date": "2026-07-15",
      "payment_date": null,
      "status": "pending",
      "payment_method": null,
      "supplier_id": "uuid",
      "document_number": "NF 12345",
      "is_recurring": false,
      "attachments": [],
      "created_at": "2026-07-01T08:00:00-03:00"
    }
  ],
  "meta": { "total": 45, "per_page": 20, "current_page": 1, "has_more": true },
  "aggregations": {
    "total_amount": "45780.5000",
    "pending_amount": "12300.0000",
    "paid_amount": "33480.5000"
  }
}
```

### Criar

```http
POST /api/v1/costs
```

Permissão: `costs.create`

**Request:**
```json
{
  "lot_id": "uuid",
  "farm_id": "uuid",
  "category_id": "uuid",
  "description": "Frete de ração",
  "amount": "2500.0000",
  "cost_date": "2026-07-06",
  "due_date": "2026-07-20",
  "supplier_id": "uuid",
  "payment_method": "pix",
  "document_number": "NF 12346",
  "notes": "Transportadora Rápido Log"
}
```

**Response `201`.**

**Evento disparado:** `ExpenseCreated`

### Atualizar

```http
PUT /api/v1/costs/{id}
```

**Regra:** custo pago (`status = paid`) não pode ter `amount` alterado. `409` caso contrário.

### Registrar Pagamento

```http
POST /api/v1/costs/{id}/pay
```

**Request:**
```json
{
  "payment_date": "2026-07-06",
  "payment_method": "pix",
  "amount": "2500.0000"
}
```

**Evento disparado:** `PaymentMade`

### Excluir

```http
DELETE /api/v1/costs/{id}
```

**Regra:** custo pago não pode ser excluído sem estorno. `409` caso contrário.

---

## 8.3 Receitas

### Listar

```http
GET /api/v1/revenues
```

**Query:** `?filter[lot_id]=uuid&filter[status]=received&sort=-revenue_date`

**Response:** schema similar a custos, com `aggregations` adequadas.

### Criar

```http
POST /api/v1/revenues
```

Permissão: `revenues.create`

**Request:**
```json
{
  "lot_id": "uuid",
  "farm_id": "uuid",
  "category_id": "uuid",
  "description": "Venda de 50 animais - Frigorífico ABC",
  "amount": "185000.0000",
  "revenue_date": "2026-07-06",
  "expected_date": "2026-07-06",
  "customer_id": "uuid",
  "payment_method": "bank_transfer",
  "document_number": "NF 54321"
}
```

**Evento disparado:** `RevenueCreated`

### Atualizar / Excluir

```http
PUT /api/v1/revenues/{id}
```

```http
DELETE /api/v1/revenues/{id}
```

---

## 8.4 Fluxo de Caixa

### Visualizar

```http
GET /api/v1/cash-flow
```

**Query:** `?farm_id=uuid&period_start=2026-06-01&period_end=2026-07-06&group_by=day`

**Response `200`:**
```json
{
  "data": {
    "period": { "start": "2026-06-01", "end": "2026-07-06" },
    "opening_balance": "125000.0000",
    "total_income": "185000.0000",
    "total_expense": "45780.5000",
    "closing_balance": "264219.5000",
    "entries": [
      {
        "date": "2026-07-01",
        "income": "0.0000",
        "expense": "15000.0000",
        "balance": "110000.0000"
      },
      {
        "date": "2026-07-06",
        "income": "185000.0000",
        "expense": "2500.0000",
        "balance": "264219.5000"
      }
    ]
  }
}
```

---

## 8.5 Contas a Pagar

```http
GET /api/v1/accounts-payable
```

**Query:** `?filter[status]=pending,overdue&sort=due_date`

**Response:**
```json
{
  "data": [
    {
      "id": "uuid",
      "description": "Frete de ração",
      "amount": "2500.0000",
      "due_date": "2026-07-20",
      "status": "pending",
      "supplier": { "id": "uuid", "name": "Transportadora Rápido Log" },
      "days_overdue": null
    }
  ],
  "aggregations": {
    "total_pending": "12300.0000",
    "total_overdue": "0.0000",
    "due_next_7_days": "8500.0000",
    "due_next_30_days": "3800.0000"
  }
}
```

---

## 8.6 Contas a Receber

```http
GET /api/v1/accounts-receivable
```

**Query:** `?filter[status]=pending,overdue&sort=expected_date`

Mesmo schema de contas a pagar, com `aggregations` adequadas.

---

# 9. Endpoints — Commercial

## 9.1 Fornecedores

### Listar

```http
GET /api/v1/suppliers
```

**Query:** `?filter[category]=animal_supplier&filter[search]=João&sort=name`

### Criar

```http
POST /api/v1/suppliers
```

Permissão: `suppliers.create`

**Request:**
```json
{
  "name": "João Fornecedor de Gado",
  "document": "000.000.000-00",
  "email": "joao@fornecedor.com.br",
  "phone": "+55 67 98888-0000",
  "contact_name": "João Silva",
  "category": "animal_supplier",
  "address": {
    "city": "Campo Grande",
    "state": "MS"
  },
  "notes": "Fornecedor de Nelore de qualidade"
}
```

### Visualizar

```http
GET /api/v1/suppliers/{id}
```

**Query:** `?include=purchases_summary,animals_summary`

```json
{
  "data": {
    "id": "uuid",
    "name": "João Fornecedor de Gado",
    "purchases_summary": {
      "total_purchases": 12,
      "total_amount": "480000.0000",
      "total_animals": 350,
      "average_roi_percent": 14.2000
    },
    "animals_summary": {
      "total_acquired": 350,
      "active": 280,
      "sold": 65,
      "died": 5,
      "average_gmd_kg": 1.180
    }
  }
}
```

### Atualizar / Excluir

```http
PUT /api/v1/suppliers/{id}
```

```http
DELETE /api/v1/suppliers/{id}
```

---

## 9.2 Clientes (Frigoríficos)

### Listar

```http
GET /api/v1/customers
```

**Query:** `?filter[customer_type]=slaughterhouse&sort=name`

### Criar

```http
POST /api/v1/customers
```

Permissão: `customers.create`

**Request:**
```json
{
  "name": "Frigorífico ABC S/A",
  "document": "00.000.000/0001-00",
  "email": "compra@frigoabc.com.br",
  "phone": "+55 67 3333-1111",
  "contact_name": "Carlos Comprador",
  "customer_type": "slaughterhouse",
  "address": {
    "city": "Campo Grande",
    "state": "MS"
  }
}
```

### Visualizar

```http
GET /api/v1/customers/{id}
```

**Query:** `?include=sales_summary`

```json
{
  "data": {
    "id": "uuid",
    "name": "Frigorífico ABC S/A",
    "sales_summary": {
      "total_sales": 8,
      "total_animals": 520,
      "total_weight_kg": 245600.500,
      "total_amount": "1850000.0000",
      "average_price_per_arroba": "320.5000"
    }
  }
}
```

---

## 9.3 Compras

### Listar

```http
GET /api/v1/purchases
```

**Query:** `?filter[supplier_id]=uuid&filter[farm_id]=uuid&sort=-purchase_date`

### Criar

```http
POST /api/v1/purchases
```

Permissão: `purchases.create`

**Request:**
```json
{
  "supplier_id": "uuid",
  "farm_id": "uuid",
  "purchase_date": "2026-07-06",
  "freight_cost": "3500.0000",
  "document_number": "NF 98765",
  "items": [
    {
      "description": "Gado Nelore - Lote 50 animais",
      "quantity": 50,
      "unit_price": "3200.0000",
      "total_price": "160000.0000",
      "category": "animal"
    }
  ],
  "notes": "Compra em leilão virtual"
}
```

**Evento disparado:** `PurchaseCompleted`

### Visualizar

```http
GET /api/v1/purchases/{id}
```

**Query:** `?include=supplier,farm,items`

---

## 9.4 Vendas

### Listar

```http
GET /api/v1/sales
```

**Query:** `?filter[lot_id]=uuid&filter[customer_id]=uuid&sort=-sale_date`

### Criar

```http
POST /api/v1/sales
```

Permissão: `sales.create`

**Request:**
```json
{
  "lot_id": "uuid",
  "customer_id": "uuid",
  "farm_id": "uuid",
  "sale_date": "2026-07-06",
  "price_per_arroba": "325.0000",
  "discounts": "1500.0000",
  "commissions": "3500.0000",
  "taxes": "2800.0000",
  "document_number": "NF 54321",
  "items": [
    {
      "animal_id": "uuid",
      "weight_kg": 520.500,
      "weight_arroba": 34.700,
      "price_amount": "11277.5000"
    },
    {
      "animal_id": "uuid",
      "weight_kg": 498.000,
      "weight_arroba": 33.200,
      "price_amount": "10790.0000"
    }
  ],
  "notes": "Venda programada - lote atingiu peso ideal"
}
```

**Response `201`:**
```json
{
  "data": {
    "id": "uuid",
    "quantity": 2,
    "total_weight_kg": 1018.500,
    "total_weight_arroba": 67.900,
    "price_per_arroba": "325.0000",
    "gross_amount": "22067.5000",
    "discounts": "1500.0000",
    "commissions": "3500.0000",
    "taxes": "2800.0000",
    "net_amount": "14267.5000",
    "profit_loss": "4267.5000",
    "...": "..."
  }
}
```

**Evento disparado:** `SaleCompleted`

**Efeitos:**
- Animais marcados como `status = sold`
- Receita criada automaticamente em Financial
- Lote atualizado (quantidade, total_weight)
- Indicadores recalculados
- Dashboard atualizado

### Visualizar

```http
GET /api/v1/sales/{id}
```

**Query:** `?include=customer,lot,items.animal`

---

# 10. Endpoints — Analytics

## 10.1 Dashboard

### Obter Configuração do Dashboard do Usuário

```http
GET /api/v1/dashboard
```

**Response `200`:**
```json
{
  "data": {
    "id": "uuid",
    "name": "Meu Dashboard",
    "config": {
      "layout": ["kpi_row", "chart_weight", "chart_financial", "alerts"],
      "filters": {
        "farm_id": "uuid",
        "lot_ids": ["uuid1", "uuid2"],
        "period": "last_30_days"
      }
    }
  }
}
```

### Dados de um Widget

```http
GET /api/v1/dashboard/widgets/{type}
```

**Query:** `?farm_id=uuid&lot_id=uuid&period_start=2026-06-01&period_end=2026-07-06`

Tipos de widget:

| Tipo | Descrição |
|---|---|
| `kpi_summary` | KPIs principais (ROI, GMD, Lucro, Capital) |
| `weight_evolution` | Evolução de peso (gráfico de linha) |
| `financial_flow` | Fluxo financeiro do período |
| `cost_breakdown` | Distribuição de custos (pizza/barras) |
| `lot_comparison` | Comparativo entre lotes |
| `alerts_panel` | Alertas ativos |
| `profit_forecast` | Projeção de lucro |
| `supplier_performance` | Performance por fornecedor |

**Response `200` (exemplo `kpi_summary`):**
```json
{
  "data": {
    "widget_type": "kpi_summary",
    "period": { "start": "2026-06-01", "end": "2026-07-06" },
    "indicators": {
      "roi_percent": 14.2000,
      "roi_change_percent": 3.1000,
      "gmd_kg": 1.250,
      "gmd_change_percent": -0.1500,
      "total_profit": "85000.0000",
      "profit_per_head": "242.8571",
      "capital_invested": "245000.0000",
      "cost_per_kg_gained": "3.8500"
    }
  }
}
```

---

## 10.2 Indicadores

### Listar Indicadores

```http
GET /api/v1/indicators
```

**Query:** `?filter[lot_id]=uuid&period=last_90_days`

### Indicadores de um Lote

```http
GET /api/v1/indicators/{lotId}
```

**Query:** `?period_start=2026-01-01&period_end=2026-07-06`

**Response `200`:**
```json
{
  "data": {
    "lot_id": "uuid",
    "lot_code": "L18",
    "current": {
      "roi_percent": 14.2000,
      "gmd_kg": 1.250,
      "profit_per_head": "242.8571",
      "profit_per_arroba": "15.8000",
      "cost_per_day": "722.2200",
      "days_in_feedlot": 45
    },
    "history": [
      { "period": "2026-05", "roi_percent": 10.5, "gmd_kg": 1.320 },
      { "period": "2026-06", "roi_percent": 12.8, "gmd_kg": 1.280 },
      { "period": "2026-07", "roi_percent": 14.2, "gmd_kg": 1.250 }
    ]
  }
}
```

---

## 10.3 Relatórios

### Listar Relatórios Salvos

```http
GET /api/v1/reports
```

### Gerar Relatório

```http
POST /api/v1/reports/generate
```

**Request:**
```json
{
  "report_type": "financial",
  "name": "Relatório Financeiro - Julho 2026",
  "format": "pdf",
  "config": {
    "lot_id": "uuid",
    "period_start": "2026-07-01",
    "period_end": "2026-07-31",
    "sections": ["summary", "costs", "indicators", "cashflow"]
  }
}
```

**Response `202`:**
```json
{
  "data": {
    "report_id": "uuid",
    "status": "processing",
    "message": "Relatório sendo gerado. Você receberá uma notificação quando estiver pronto.",
    "estimated_seconds": 15
  }
}
```

### Download do Relatório

```http
GET /api/v1/reports/{id}/download
```

**Response `200`:** arquivo binário (PDF, XLSX ou CSV).

---

# 11. Endpoints — AI

## 11.1 Recomendações

### Listar

```http
GET /api/v1/recommendations
```

**Query:** `?filter[lot_id]=uuid&filter[type]=sell`

**Response `200`:**
```json
{
  "data": [
    {
      "id": "uuid",
      "lot_id": "uuid",
      "type": "sell",
      "title": "Janela de venda ideal",
      "description": "O lote L18 atingiu 34.7@ e está próximo do peso ideal de abate. O GMD caiu 12% nos últimos 14 dias. Recomendamos vender em até 7 dias para maximizar o lucro em aproximadamente R$ 9.400.",
      "confidence": 0.87,
      "impact_estimate": "9400.0000",
      "is_dismissed": false,
      "created_at": "2026-07-06T08:00:00-03:00"
    }
  ]
}
```

### Dispensar Recomendação

```http
POST /api/v1/recommendations/{id}/dismiss
```

**Response `204`.**

---

## 11.2 Alertas

### Listar

```http
GET /api/v1/alerts
```

**Query:** `?filter[lot_id]=uuid&filter[severity]=critical,warning&filter[is_active]=true`

```json
{
  "data": [
    {
      "id": "uuid",
      "type": "gmd_drop",
      "severity": "warning",
      "title": "Queda de GMD detectada",
      "message": "Lote L18: GMD caiu de 1.32 para 0.98 kg/dia nos últimos 7 dias. Verifique alimentação e sanidade.",
      "lot_id": "uuid",
      "is_active": true,
      "created_at": "2026-07-05T14:00:00-03:00"
    }
  ]
}
```

### Resolver Alerta

```http
POST /api/v1/alerts/{id}/resolve
```

**Response `200`.**

---

## 11.3 Simulações

### Criar Simulação

```http
POST /api/v1/simulations
```

Permissão: `simulations.create`

**Request (exemplo "vender agora vs. depois"):**
```json
{
  "lot_id": "uuid",
  "name": "Cenário venda julho vs. agosto",
  "scenario_type": "sell_timing",
  "input_params": {
    "scenarios": [
      { "name": "Vender agora", "sell_date": "2026-07-10", "price_per_arroba": 325.00 },
      { "name": "Vender em 30 dias", "sell_date": "2026-08-10", "price_per_arroba": 330.00, "additional_costs": 8500.00 }
    ]
  }
}
```

**Response `201`:**
```json
{
  "data": {
    "id": "uuid",
    "scenario_type": "sell_timing",
    "result": {
      "scenarios": [
        {
          "name": "Vender agora",
          "estimated_weight_kg": 525.000,
          "estimated_weight_arroba": 35.000,
          "gross_revenue": "398125.0000",
          "net_profit": "82125.0000",
          "roi_percent": 15.8000
        },
        {
          "name": "Vender em 30 dias",
          "estimated_weight_kg": 555.000,
          "estimated_weight_arroba": 37.000,
          "gross_revenue": "420750.0000",
          "additional_costs": "8500.0000",
          "net_profit": "87650.0000",
          "roi_percent": 16.2000
        }
      ],
      "recommendation": "Vender em 30 dias projeta R$ 5.525 a mais de lucro líquido."
    }
  }
}
```

---

# 12. Endpoints — Assets & Suporte

## 12.1 Documentos

### Upload

```http
POST /api/v1/documents/upload
```

**Content-Type:** `multipart/form-data`

**Request:**
```
file: (binary)
entity_type: "lot"
entity_id: "uuid"
name: "Nota Fiscal Compra L18.pdf"
tags: ["nf", "compra"]
```

**Response `201`:**
```json
{
  "data": {
    "id": "uuid",
    "name": "Nota Fiscal Compra L18.pdf",
    "file_type": "pdf",
    "file_size": 245760,
    "entity_type": "lot",
    "entity_id": "uuid",
    "url": "https://storage.bovicontrol.com/tenant-uuid/documents/...",
    "tags": ["nf", "compra"],
    "created_at": "2026-07-06T12:00:00-03:00"
  }
}
```

**Limites:** 25 MB por arquivo. Tipos: PDF, JPG, PNG, XLSX, CSV, DOCX.

### Listar Documentos de uma Entidade

```http
GET /api/v1/documents
```

**Query:** `?entity_type=lot&entity_id=uuid&filter[file_type]=pdf`

### Download

```http
GET /api/v1/documents/{id}/download
```

### Excluir

```http
DELETE /api/v1/documents/{id}
```

---

## 12.2 Notificações

### Listar

```http
GET /api/v1/notifications
```

**Query:** `?filter[is_read]=false&sort=-created_at&per_page=20`

**Response `200`:**
```json
{
  "data": [
    {
      "id": "uuid",
      "type": "alert",
      "title": "Queda de GMD",
      "body": "Lote L18: GMD caiu para 0.98 kg/dia.",
      "channel": "in_app",
      "entity_type": "lot",
      "entity_id": "uuid",
      "action_url": "/lots/uuid",
      "is_read": false,
      "created_at": "2026-07-05T14:00:00-03:00"
    }
  ],
  "meta": {
    "total": 5,
    "unread_count": 3
  }
}
```

### Marcar como Lida

```http
PUT /api/v1/notifications/{id}/read
```

### Marcar Todas como Lidas

```http
POST /api/v1/notifications/read-all
```

---

## 12.3 Preferências de Notificação

### Obter Preferências

```http
GET /api/v1/preferences/notifications
```

### Atualizar Preferências

```http
PUT /api/v1/preferences/notifications
```

**Request:**
```json
{
  "preferences": [
    { "code": "lot.profit.alert", "in_app": true, "email": true, "push": true },
    { "code": "weight.reminder", "in_app": true, "email": false, "push": false }
  ]
}
```

---

# 13. WebSocket Events

## 13.1 Conexão

```javascript
// Frontend
const ws = new WebSocket('wss://api.bovicontrol.com/ws');
ws.send(JSON.stringify({
  type: 'subscribe',
  channel: 'tenant.{tenantId}',
  auth: { token: 'access_token' }
}));
```

## 13.2 Canais

| Canal | Escopo | Quem assina |
|---|---|---|
| `tenant.{tenantId}` | Eventos do tenant inteiro | Admin, Manager |
| `lot.{lotId}` | Eventos de um lote específico | Usuários vinculados ao lote |
| `user.{userId}` | Notificações pessoais | O próprio usuário |

## 13.3 Eventos Emitidos

### `lot.updated`

```json
{
  "event": "lot.updated",
  "channel": "lot.{lotId}",
  "data": {
    "lot_id": "uuid",
    "changes": {
      "quantity": { "old": 350, "new": 349 },
      "total_weight_kg": { "old": 182175.000, "new": 181725.000 }
    },
    "triggered_by": "animal_sold",
    "timestamp": "2026-07-06T12:00:00-03:00"
  }
}
```

### `animal.weighed`

```json
{
  "event": "animal.weighed",
  "channel": "lot.{lotId}",
  "data": {
    "animal_id": "uuid",
    "tag": "N123",
    "weight_kg": 475.000,
    "gmd_kg": 2.500,
    "timestamp": "2026-07-06T12:00:00-03:00"
  }
}
```

### `alert.created`

```json
{
  "event": "alert.created",
  "channel": "tenant.{tenantId}",
  "data": {
    "alert_id": "uuid",
    "type": "gmd_drop",
    "severity": "warning",
    "title": "Queda de GMD detectada",
    "message": "...",
    "lot_id": "uuid",
    "timestamp": "2026-07-05T14:00:00-03:00"
  }
}
```

### `dashboard.refreshed`

```json
{
  "event": "dashboard.refreshed",
  "channel": "tenant.{tenantId}",
  "data": {
    "widgets": ["kpi_summary", "weight_evolution"],
    "timestamp": "2026-07-06T12:00:01-03:00"
  }
}
```

### `notification.new`

```json
{
  "event": "notification.new",
  "channel": "user.{userId}",
  "data": {
    "notification_id": "uuid",
    "type": "alert",
    "title": "Queda de GMD",
    "body": "...",
    "action_url": "/lots/uuid"
  }
}
```

---

# 14. Rate Limiting e Segurança

## 14.1 Rate Limiting

| Tipo | Limite | Janela |
|---|---|---|
| Geral (por tenant) | 300 requisições | 1 minuto |
| Autenticação (login/refresh) | 10 requisições | 1 minuto |
| Upload | 30 requisições | 1 minuto |
| Bulk operations | 10 requisições | 1 minuto |
| Relatórios | 5 gerações | 1 hora |

**Header de resposta:**
```http
X-RateLimit-Limit: 300
X-RateLimit-Remaining: 287
X-RateLimit-Reset: 1720270860
```

**Resposta `429`:**
```json
{
  "error": {
    "code": "RATE_LIMIT_EXCEEDED",
    "message": "Muitas requisições. Tente novamente em 30 segundos.",
    "retry_after": 30
  }
}
```

## 14.2 Segurança Adicional

| Controle | Implementação |
|---|---|
| CORS | Whitelist de origens (app.bovicontrol.com) |
| CSP | Header Content-Security-Policy restritivo |
| HTTPS | Exclusivo (HSTS) |
| SQL Injection | Prevenido pelo ORM (prepared statements) |
| XSS | Output encoding + sanitização |
| CSRF | SameSite Strict + token (excluído para API stateless) |
| Request Size | Máximo 10 MB (exceto upload: 25 MB) |

---

# 15. Versionamento e Depreciação

## 15.1 Ciclo de Vida de uma Versão

```
┌──────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐
│  Active  │───▶│Deprecated│───▶│ Sunset   │───▶│ Removed  │
│  (0-6m)  │    │ (6-12m)  │    │ (12-18m) │    │  (18m+)  │
└──────────┘    └──────────┘    └──────────┘    └──────────┘
```

## 15.2 Headers de Depreciação

```http
Sunset: Sat, 01 Jan 2027 00:00:00 GMT
Deprecation: true
Link: </api/v2/lots>; rel="successor-version"
```

## 15.3 Changelog

| Versão | Data | Mudanças |
|---|---|---|
| `v1` | Jul/2026 | Versão inicial (MVP) |

---

# Referências

| Documento | Conteúdo |
|---|---|
| `10-arquitetura.md` | Stack, segurança, containers |
| `11-database.md` | Modelo de dados |
| `07-mvp.md` | Escopo funcional |
| `09-product-requirements-document.md` | Requisitos completos |

---

**Versão:** 1.0.0

**Status:** Draft

**Última atualização:** Julho/2026
