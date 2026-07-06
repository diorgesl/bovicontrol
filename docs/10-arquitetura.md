# Documento de Arquitetura

**Documento:** 10-arquitetura.md

**Versão:** 1.0.0

**Status:** Draft

**Sprint:** 2 - Arquitetura

**Autor:** Diorges Rocha + Claude

**Data:** Julho/2026

---

# 1. Objetivo e Escopo

## 1.1 Objetivo

Este documento define a arquitetura técnica do BoviControl, estabelecendo as fundações sobre as quais todo o sistema será construído.

Ele descreve a estrutura, os padrões, as decisões e os fluxos que orientarão o desenvolvimento do produto, garantindo que todos os componentes do sistema operem de forma coesa, segura e escalável.

## 1.2 Público-Alvo

- **Engenharia** — referência primária para implementação
- **DevOps** — requisitos de infraestrutura e deploy
- **QA** — entendimento dos fluxos e integrações
- **Produto** — visibilidade das capacidades e limitações técnicas
- **Segurança** — superfície de ataque e controles

## 1.3 Relação com Outros Documentos

Este documento complementa:

- `00-product-vision.md` — visão estratégica
- `07-mvp.md` — escopo funcional da V1
- `09-product-requirements-document.md` — requisitos funcionais e não funcionais

E serve como base para:

- `11-database.md` — modelagem de dados
- `12-api.md` — especificação da API

---

# 2. Princípios Arquiteturais

As decisões abaixo foram estabelecidas durante o Product Discovery e são ratificadas neste documento. Nenhuma implementação deverá violar estes princípios.

## 2.1 Domain Driven Design (DDD)

**Decisão:** O sistema será organizado em Bounded Contexts, cada um com seu próprio modelo de domínio, linguagem ubíqua e responsabilidades bem definidas.

**Justificativa:** A complexidade do domínio pecuário-financeiro justifica a separação em contextos independentes. Isso permite que cada domínio evolua sem acoplar-se aos demais.

**Aplicação:**
- Cada domínio terá sua própria estrutura de diretórios
- Comunicação entre domínios via eventos (assíncrono) ou interfaces (síncrono quando inevitável)
- Cada domínio define seus agregados, entidades, value objects e serviços de domínio

## 2.2 Clean Architecture

**Decisão:** O código será organizado em camadas concêntricas com dependências apontando para dentro. A camada de domínio não dependerá de nenhuma camada externa.

**Justificativa:** Isolar a lógica de negócio de frameworks, banco de dados e detalhes de infraestrutura permite testabilidade, manutenibilidade e evolução independente de cada camada.

**Aplicação:**
- Domain (entidades, value objects, agregados, interfaces de repositório)
- Application (casos de uso, DTOs, interfaces de serviço)
- Infrastructure (repositórios concretos, serviços externos, ORM, filas)
- Presentation (controllers, requests, resources, middlewares)

## 2.3 SOLID

**Decisão:** Todos os componentes do sistema seguirão os cinco princípios SOLID.

**Justificativa:** Código que segue SOLID é mais fácil de testar, estender e manter. Essencial para um sistema que evoluirá por anos.

**Aplicação:**
- Single Responsibility: cada classe tem um único motivo para mudar
- Open/Closed: extensível sem modificação do código existente
- Liskov Substitution: subtipos substituíveis por seus tipos base
- Interface Segregation: interfaces enxutas e específicas
- Dependency Inversion: dependência de abstrações, não de implementações

## 2.4 Event Driven

**Decisão:** Comunicação entre domínios será feita primariamente por eventos assíncronos. Cada evento representa um fato de negócio que já aconteceu (estilo Event Notification).

**Justificativa:** Desacoplar domínios, permitir que novos consumidores sejam adicionados sem alterar produtores, e garantir que efeitos colaterais não bloqueiem o fluxo principal.

**Aplicação:**
- Eventos disparados após transações bem-sucedidas
- Handlers registrados por domínio consumidor
- Processamento assíncrono via filas (Redis Queue / Laravel Queues)
- Event Bus central como infraestrutura compartilhada

## 2.5 API First

**Decisão:** Toda funcionalidade será exposta via API antes da implementação da interface. A API é o contrato primário do sistema.

**Justificativa:** Permite que frontend web, mobile e integrações de terceiros consumam os mesmos endpoints. Garante que a interface nunca acesse o banco diretamente.

**Aplicação:**
- Especificação OpenAPI 3.1 para todos os endpoints
- Versionamento de API via URL (`/api/v1/`)
- Documentação automática com Swagger/Scramble
- Testes de contrato para garantir compatibilidade

## 2.6 Multi Tenant

**Decisão:** O sistema isolará completamente os dados de cada empresa (tenant). O modelo adotado será database-per-tenant.

**Justificativa:** Isolamento máximo de dados, simplicidade de backup/restore por cliente, e facilidade de escalabilidade horizontal no futuro. O overhead de gerenciar múltiplos bancos é aceitável para o mercado alvo (B2B com tickets médios a altos).

**Aplicação:**
- Cada empresa recebe um banco de dados PostgreSQL dedicado
- Banco `master` central para autenticação, planos e configurações globais
- Middleware de identificação de tenant via subdomínio ou header
- Migrations executadas em todos os bancos de tenants automaticamente

## 2.7 Test Driven Development (TDD)

**Decisão:** Nenhum código de produção será escrito sem um teste que falhe primeiro.

**Justificativa:** Garantir cobertura de testes desde o início, evitar regressões, e forçar design testável (baixo acoplamento, alta coesão).

**Aplicação:**
- Testes unitários para domínio e aplicação
- Testes de integração para infraestrutura
- Testes de feature para API (end-to-end)
- Testes de contrato entre serviços
- Cobertura mínima: 80%

## 2.8 CQRS (Command Query Responsibility Segregation)

**Decisão:** Postergado para a Versão 2. A V1 utilizará o mesmo modelo para leitura e escrita.

**Justificativa:** A complexidade adicional do CQRS não se justifica para o MVP. Os ganhos de performance e escalabilidade serão necessários quando o volume de leituras (dashboards, relatórios) for significativamente maior que o de escritas.

**Preparação para V2:**
- Separar handlers de query e command na camada de aplicação
- Evitar acoplamento direto entre leitura e escrita
- Modelar eventos desde a V1 para facilitar projeções futuras

## 2.9 Feature Flags

**Decisão:** Funcionalidades serão envolvidas em feature flags para permitir lançamentos graduais, testes A/B e kill switches.

**Justificativa:** Reduzir risco de deploys, permitir lançamentos dark, e habilitar funcionalidades por tenant.

**Aplicação:**
- Feature flags em nível de tenant e de usuário
- Serviço centralizado de feature flags
- Avaliação de flags no backend (API) e exposição ao frontend

---

# 3. Visão Arquitetural — Diagrama de Contexto (C4)

## 3.1 Diagrama de Contexto

```
┌─────────────────────────────────────────────────────────────────────┐
│                         BoviControl System                           │
│                                                                      │
│   ┌──────────┐   ┌──────────┐   ┌──────────┐   ┌──────────────┐   │
│   │ Produtor │   │Consultor │   │  Admin   │   │ Investidor   │   │
│   └────┬─────┘   └────┬─────┘   └────┬─────┘   └──────┬───────┘   │
│        │               │              │                 │           │
│        └───────────────┴──────────────┴─────────────────┘           │
│                              │                                       │
│                     Web / Mobile / API                               │
│                              │                                       │
│              ┌───────────────┴───────────────┐                      │
│              │        BoviControl            │                      │
│              │   Gestão Financeira Pecuária   │                      │
│              └───────────────┬───────────────┘                      │
│                              │                                       │
│     ┌────────────┬───────────┼───────────┬────────────┐            │
│     │            │           │           │            │            │
│  ┌──┴──┐   ┌────┴───┐  ┌───┴────┐ ┌───┴────┐  ┌────┴───┐       │
│  │Email│   │  SMS   │  │Balanças│ │  RFID  │  │  IoT   │       │
│  └─────┘   └────────┘  └────────┘ └────────┘  └────────┘       │
│                                                                      │
│     ┌──────────┐   ┌───────────┐   ┌──────────────┐               │
│     │ Gateways │   │Instituições│   │  Marketplaces │               │
│     │Pagamento │   │Financeiras│   │   Pecuários   │               │
│     └──────────┘   └───────────┘   └──────────────┘               │
└─────────────────────────────────────────────────────────────────────┘
```

## 3.2 Atores

| Ator | Descrição | Canais |
|---|---|---|
| Produtor / Pecuarista | Usuário principal. Gerencia fazendas, lotes, finanças. | Web, Mobile |
| Consultor Pecuário | Acessa dados de múltiplos clientes. Analisa indicadores. | Web |
| Médico Veterinário | Registra sanidade, vacinas, medicamentos. | Web, Mobile |
| Investidor | Visualiza dashboards e rentabilidade. Acesso somente leitura. | Web |
| Admin do Sistema | Gerencia tenants, planos, configurações globais. | Web |

## 3.3 Sistemas Externos

| Sistema | Integração | Direção | Versão |
|---|---|---|---|
| Serviço de E-mail (Resend / SES) | Envio de notificações, convites, relatórios | Saída | V1 |
| Gateway de Pagamento (Stripe) | Cobrança de assinaturas | Bidirecional | V1 |
| Balanças / RFID / IoT | Entrada de pesagens automáticas | Entrada | V2+ |
| Instituições Financeiras | Open Finance, conciliação bancária | Bidirecional | V2+ |
| Marketplaces Pecuários | Cotação de preços, leilões | Bidirecional | V3+ |
| Storage (S3 / R2) | Documentos, relatórios, imagens | Saída | V1 |

---

# 4. Domínios — Bounded Contexts (DDD)

## 4.1 Mapa de Domínios

O sistema será organizado em 11 Bounded Contexts, classificados por prioridade estratégica:

```
┌───────────────────────────────────────────────────────────┐
│                     CORE DOMAINS                           │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐               │
│  │Financial │  │Livestock │  │Commercial│               │
│  │          │  │          │  │          │               │
│  │ Caixa    │  │ Animais  │  │ Compra   │               │
│  │ Custos   │  │ Lotes    │  │ Venda    │               │
│  │ Receitas │  │ Pesagens │  │ Forneced.│               │
│  │ Fluxo    │  │ Sanidade │  │ Clientes │               │
│  └──────────┘  └──────────┘  └──────────┘               │
├───────────────────────────────────────────────────────────┤
│                  SUPPORTING DOMAINS                        │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐               │
│  │Analytics │  │   AI     │  │  Assets  │               │
│  │          │  │          │  │          │               │
│  │ KPIs     │  │Recomend. │  │ Docs     │               │
│  │Dashboard │  │ Alertas  │  │ Imagens  │               │
│  │Relatórios│  │Assistente│  │ Anexos   │               │
│  └──────────┘  └──────────┘  └──────────┘               │
│  ┌──────────────┐  ┌──────────────┐                      │
│  │  Identity    │  │  Notification│                      │
│  │              │  │              │                      │
│  │ Auth         │  │ E-mail       │                      │
│  │ Usuários     │  │ Push         │                      │
│  │ Perfis       │  │ In-App       │                      │
│  └──────────────┘  └──────────────┘                      │
├───────────────────────────────────────────────────────────┤
│                    GENERIC DOMAINS                         │
│  ┌──────────────────┐  ┌──────────────────┐              │
│  │  Administration  │  │   Integration    │              │
│  │                  │  │                  │              │
│  │ Empresas         │  │ APIs externas    │              │
│  │ Fazendas         │  │ Webhooks         │              │
│  │ Configurações    │  │ Import/Export    │              │
│  │ Auditoria        │  │ Conectores       │              │
│  └──────────────────┘  └──────────────────┘              │
└──────────────────────────────────────────────────────────┘
```

## 4.2 Context Mapping

Relações entre Bounded Contexts:

| Upstream | Downstream | Relacionamento | Mecanismo |
|---|---|---|---|
| Identity | Todos os demais | Shared Kernel | UserId, TenantId |
| Livestock | Financial | Partnership | Eventos de pesagem, compra, venda |
| Livestock | Analytics | Customer/Supplier | Eventos de lote, pesagem |
| Livestock | AI | Customer/Supplier | Dados zootécnicos |
| Financial | Analytics | Customer/Supplier | Eventos financeiros |
| Financial | AI | Customer/Supplier | Dados de custo, receita |
| Commercial | Livestock | Partnership | Compra/venda de animais |
| Commercial | Financial | Partnership | Contas a pagar/receber |
| Administration | Todos | Conformist | Empresa, fazenda |
| Notification | Todos | Customer/Supplier | Preferências de notificação |
| Assets | Todos | Customer/Supplier | Documentos anexados |
| Integration | Todos | Anti-Corruption Layer | Adaptadores externos |

## 4.3 Kernel Compartilhado

Os seguintes conceitos são compartilhados entre todos os domínios:

- **TenantId** — identificador da empresa
- **UserId** — identificador do usuário
- **LotId** — identificador do lote (referência cross-domain)
- **AnimalId** — identificador do animal
- **Money** — value object para valores monetários
- **Weight** — value object para peso (kg, arroba)
- **DateRange** — value object para períodos

## 4.4 Domínio Core vs. Suporte vs. Genérico

| Classificação | Domínios | Investimento | Critério |
|---|---|---|---|
| **Core** | Financial, Livestock, Commercial | Máximo esforço, zero atalhos | Diferencial competitivo |
| **Supporting** | Analytics, AI, Assets, Identity, Notification | Bom design, pode usar soluções existentes | Importante mas não diferencial |
| **Generic** | Administration, Integration | Pode usar off-the-shelf, menor prioridade | Commodity |

---

# 5. Containers — Diagrama C4 Nível Container

## 5.1 Visão Geral de Containers

```
┌──────────────────────────────────────────────────────────────────┐
│                        BoviControl                                │
│                                                                   │
│  ┌─────────────┐   ┌─────────────┐   ┌─────────────────────┐    │
│  │  React SPA  │   │ React Native│   │    Laravel API       │    │
│  │  (Frontend) │   │  (Mobile)   │   │    (Backend)         │    │
│  │             │   │             │   │                      │    │
│  │ TypeScript  │   │ Offline 1st │   │ PHP 8.3+             │    │
│  │ TailwindCSS │   │ WatermelonDB│   │ REST + WebSocket     │    │
│  │ Shadcn/UI   │   │ Sync Engine │   │ OpenAPI 3.1          │    │
│  └──────┬──────┘   └──────┬──────┘   └──────────┬───────────┘    │
│         │                 │                      │                │
│         └─────────┬───────┘                      │                │
│                   │                              │                │
│          HTTPS / WSS                            │                │
│                   │                              │                │
│         ┌─────────┴──────────┐     ┌────────────┴───────────┐   │
│         │                    │     │                        │   │
│    ┌────┴────┐        ┌──────┴──┐ ┌┴──────────┐   ┌───────┴┐  │
│    │  Nginx  │        │Documentos│ │PostgreSQL  │   │ Redis  │  │
│    │Reverse  │        │  S3/R2   │ │            │   │        │  │
│    │ Proxy   │        └──────────┘ │Master +    │   │Cache   │  │
│    └─────────┘                     │Tenants DBs │   │Queue   │  │
│                                    │            │   │Pub/Sub │  │
│                                    └────────────┘   └────────┘  │
│                                                                   │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │                 Background Workers                            │ │
│  │                                                               │ │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────────┐ │ │
│  │  │Event     │  │Email     │  │Report    │  │AI Processing │ │ │
│  │  │Handlers  │  │Sender    │  │Generator │  │Worker        │ │ │
│  │  └──────────┘  └──────────┘  └──────────┘  └──────────────┘ │ │
│  │                                                               │ │
│  │  Gerenciado por: Supervisor / Horizon                         │ │
│  └─────────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────────┘
```

## 5.2 Responsabilidades dos Containers

### React SPA (Frontend Web)

| Atributo | Valor |
|---|---|
| Framework | React 19+ |
| Linguagem | TypeScript 5+ (strict mode) |
| Estilo | TailwindCSS 4+ |
| Componentes | Shadcn/UI |
| Estado do Servidor | TanStack Query 5+ |
| Formulários | React Hook Form + Zod |
| Roteamento | TanStack Router |
| Build | Vite |
| Testes | Vitest + Testing Library + Playwright |

### React Native (Mobile)

| Atributo | Valor |
|---|---|
| Framework | React Native (Expo) |
| Banco Local | WatermelonDB |
| Sincronização | Sync engine customizada (filas, retry, conflito) |
| Offline First | Todas as operações funcionam offline |
| Autenticação | Biometria + JWT storage seguro |

### Laravel API (Backend)

| Atributo | Valor |
|---|---|
| Framework | Laravel 12+ |
| Linguagem | PHP 8.3+ |
| API Style | RESTful + WebSocket (Pusher/Revarb) |
| Documentação | OpenAPI 3.1 (Scramble) |
| Autenticação | JWT (refresh + access tokens) |
| Autorização | RBAC (roles + permissions) |
| Validação | Form Requests + Domain Validators |
| Filas | Laravel Queues + Redis |
| Eventos | Laravel Events + Redis Pub/Sub |
| Testes | Pest PHP (Unit + Feature + Integration) |

### PostgreSQL

| Atributo | Valor |
|---|---|
| Versão | 16+ |
| Modelo | 1 database master + N databases tenant |
| Extensões | `uuid-ossp`, `pg_trgm`, `postgis` (futuro) |
| Backup | `pg_dump` automático por tenant |
| Replicação | Streaming replication (staging/prod) |

### Redis

| Atributo | Valor |
|---|---|
| Versão | 7+ |
| Funções | Cache, Queue, Pub/Sub, Rate Limiting, Session |
| Persistência | AOF + RDB |
| Eviction | `volatile-lru` |

### Background Workers

| Worker | Gatilho | Execução |
|---|---|---|
| Event Handlers | Evento disparado | Assíncrono (queue) |
| Email Sender | Evento `EmailQueued` | Assíncrono (queue) |
| Report Generator | Agendado ou sob demanda | Assíncrono (queue) |
| AI Processing | Evento de domínio | Assíncrono (queue) |
| Sync Processor | Mobile sync payloads | Assíncrono (queue) |
| Backup Worker | Cron diário | Agendado (scheduler) |

---

# 6. Clean Architecture — Estrutura Interna

## 6.1 Camadas

```
┌────────────────────────────────────────────────────────────┐
│                    PRESENTATION                             │
│  Controllers, Requests, Resources, Middlewares             │
│  Depende de: Application                                   │
├────────────────────────────────────────────────────────────┤
│                     APPLICATION                            │
│  Use Cases, DTOs, Commands, Queries, Interfaces            │
│  Depende de: Domain                                        │
├────────────────────────────────────────────────────────────┤
│                       DOMAIN                               │
│  Entities, Value Objects, Aggregates, Domain Services,     │
│  Domain Events, Repository Interfaces                      │
│  Depende de: NADA                                          │
├────────────────────────────────────────────────────────────┤
│                    INFRASTRUCTURE                           │
│  Repository Implementations, ORM, Queue, Cache,            │
│  External Services, File Storage, Event Bus                │
│  Depende de: Domain (implementa interfaces)                │
└────────────────────────────────────────────────────────────┘
```

**Regra de dependência:** Setas apontam para dentro. A camada externa conhece a interna. A interna NUNCA conhece a externa.

## 6.2 Estrutura de Diretórios (Modular Monolith)

```
backend/
├── app/
│   ├── Console/                  # Comandos artisan
│   │   └── Commands/
│   │
│   ├── Domains/                  # Bounded Contexts
│   │   ├── Financial/
│   │   │   ├── Domain/
│   │   │   │   ├── Entities/
│   │   │   │   ├── ValueObjects/
│   │   │   │   ├── Aggregates/
│   │   │   │   ├── Services/
│   │   │   │   ├── Events/
│   │   │   │   └── Repositories/
│   │   │   │       └── Interfaces/
│   │   │   ├── Application/
│   │   │   │   ├── UseCases/
│   │   │   │   ├── DTOs/
│   │   │   │   ├── Commands/
│   │   │   │   ├── Queries/
│   │   │   │   └── Interfaces/
│   │   │   ├── Infrastructure/
│   │   │   │   ├── Repositories/
│   │   │   │   ├── Services/
│   │   │   │   └── EventHandlers/
│   │   │   └── Presentation/
│   │   │       ├── Controllers/
│   │   │       ├── Requests/
│   │   │       └── Resources/
│   │   │
│   │   ├── Livestock/            # Mesma estrutura
│   │   ├── Commercial/           # Mesma estrutura
│   │   ├── Analytics/            # Mesma estrutura
│   │   ├── AI/                   # Mesma estrutura
│   │   ├── Administration/       # Mesma estrutura
│   │   ├── Identity/             # Mesma estrutura
│   │   ├── Notification/         # Mesma estrutura
│   │   ├── Assets/               # Mesma estrutura
│   │   └── Integration/          # Mesma estrutura
│   │
│   ├── Shared/                   # Kernel compartilhado
│   │   ├── Domain/
│   │   │   ├── ValueObjects/     # Money, Weight, DateRange
│   │   │   └── Entities/         # TenantId, UserId
│   │   ├── Infrastructure/
│   │   │   ├── Middleware/
│   │   │   ├── EventBus/
│   │   │   └── Persistence/
│   │   └── Presentation/
│   │
│   └── Providers/                # Service Providers
│
├── bootstrap/
├── config/
├── database/
│   ├── migrations/
│   │   ├── master/               # Banco master
│   │   └── tenant/               # Migrations de tenant
│   ├── seeders/
│   └── factories/
│
├── routes/
│   ├── api.php                   # Rotas da API
│   └── channels.php              # WebSocket channels
│
├── storage/
├── tests/
│   ├── Unit/
│   ├── Feature/
│   └── Integration/
│
└── docker/
```

## 6.3 Exemplo Concreto — Domínio Livestock

```
app/Domains/Livestock/
│
├── Domain/
│   ├── Entities/
│   │   ├── Animal.php
│   │   ├── Lot.php              # Agregado raiz
│   │   └── WeightRecord.php
│   ├── ValueObjects/
│   │   ├── Weight.php
│   │   ├── AnimalCategory.php
│   │   └── LotStatus.php
│   ├── Services/
│   │   ├── GMDCalculator.php    # Ganho Médio Diário
│   │   └── ProfitEstimator.php  # Estimativa de lucro
│   ├── Events/
│   │   ├── AnimalPurchased.php
│   │   ├── AnimalWeighed.php
│   │   ├── AnimalSold.php
│   │   ├── LotCreated.php
│   │   └── LotClosed.php
│   └── Repositories/
│       └── Interfaces/
│           ├── AnimalRepository.php
│           └── LotRepository.php
│
├── Application/
│   ├── UseCases/
│   │   ├── CreateLotUseCase.php
│   │   ├── AddAnimalUseCase.php
│   │   ├── RecordWeightUseCase.php
│   │   └── CloseLotUseCase.php
│   ├── DTOs/
│   │   ├── CreateLotDTO.php
│   │   └── AnimalDTO.php
│   └── Interfaces/
│       └── WeightServiceInterface.php
│
├── Infrastructure/
│   ├── Repositories/
│   │   ├── EloquentAnimalRepository.php
│   │   └── EloquentLotRepository.php
│   ├── Services/
│   │   └── EloquentWeightService.php
│   └── EventHandlers/
│       ├── UpdateLotOnAnimalWeighed.php
│       ├── NotifyFinancialOnAnimalSold.php
│       └── RefreshDashboardOnLotChange.php
│
└── Presentation/
    ├── Controllers/
    │   ├── AnimalController.php
    │   ├── LotController.php
    │   └── WeightController.php
    ├── Requests/
    │   ├── CreateLotRequest.php
    │   └── RecordWeightRequest.php
    └── Resources/
        ├── AnimalResource.php
        └── LotResource.php
```

---

# 7. Arquitetura Orientada a Eventos

## 7.1 Event Bus

O Event Bus é a espinha dorsal da comunicação entre domínios.

```
┌──────────┐    Evento     ┌─────────────┐    ┌──────────────┐
│ Domínio  │──────────────▶│ Event Bus    │───▶│ Queue (Redis)│
│ Produtor │               │(Laravel      │    └──────┬───────┘
└──────────┘               │ Events)      │           │
                           └─────────────┘    ┌──────┴───────┐
                                              │  Handlers    │
┌──────────┐     Lê        ┌─────────────┐    │  Assíncronos │
│ Domínio  │◀──────────────│ Projeções    │◀───│              │
│Consumidor│               │(Atualizadas)│    └──────────────┘
└──────────┘               └─────────────┘
```

**Fluxo:**
1. Domínio produtor dispara evento após transação bem-sucedida
2. Evento é serializado e publicado no Event Bus
3. Event Bus enfileira para processamento assíncrono
4. Handlers registrados processam o evento
5. Projeções/read models são atualizadas (Analytics, Dashboard, AI)

**Garantias:**
- Entrega: at-least-once (com idempotência nos handlers)
- Ordenação: best-effort por agregado
- Replay: eventos armazenados na tabela `outbox` para retry

## 7.2 Catálogo de Eventos (V1)

### Domínio Livestock

| Evento | Descrição | Consumidores |
|---|---|---|
| `LotCreated` | Lote criado | Analytics, AI, Notification |
| `LotClosed` | Lote encerrado | Financial, Analytics, AI |
| `AnimalPurchased` | Animal comprado | Financial, Analytics, Assets |
| `AnimalSold` | Animal vendido | Financial, Analytics, Commercial |
| `AnimalWeighed` | Animal pesado | Analytics, AI |
| `AnimalMoved` | Animal transferido | Analytics |
| `AnimalDied` | Animal morreu | Financial, Analytics, AI |

### Domínio Financial

| Evento | Descrição | Consumidores |
|---|---|---|
| `ExpenseCreated` | Despesa registrada | Analytics, AI |
| `RevenueCreated` | Receita registrada | Analytics, AI |
| `PaymentReceived` | Pagamento recebido | Analytics |
| `PaymentMade` | Pagamento efetuado | Analytics |
| `CashflowUpdated` | Fluxo de caixa alterado | Analytics, Notification |

### Domínio Commercial

| Evento | Descrição | Consumidores |
|---|---|---|
| `SupplierCreated` | Fornecedor cadastrado | Livestock, Analytics |
| `PurchaseCompleted` | Compra finalizada | Livestock, Financial |
| `SaleCompleted` | Venda finalizada | Livestock, Financial, Analytics |

### Domínio Administration

| Evento | Descrição | Consumidores |
|---|---|---|
| `CompanyCreated` | Empresa criada | Identity |
| `FarmCreated` | Fazenda cadastrada | Livestock |
| `UserInvited` | Usuário convidado | Notification |
| `UserCreated` | Usuário cadastrado | Identity |

## 7.3 Estrutura de um Evento

```php
// Exemplo: AnimalWeighed
final class AnimalWeighed
{
    public readonly string $eventId;      // UUID v7
    public readonly string $tenantId;     // UUID
    public readonly string $animalId;     // UUID
    public readonly string $lotId;        // UUID
    public readonly float  $weightKg;
    public readonly float  $weightArroba;
    public readonly string $weighedAt;    // ISO 8601
    public readonly string $recordedBy;   // UserId
    public readonly string $occurredAt;   // ISO 8601
    public readonly int    $version;      // Schema version
}
```

**Regras para eventos:**
- Imutáveis (todas as propriedades readonly)
- Nome no passado (fato que já aconteceu)
- Contêm todos os dados necessários para os consumidores
- Versionados (campo `version` para evolução de schema)
- Serializáveis para JSON

## 7.4 Consistência Eventual

A comunicação entre domínios é eventualmente consistente.

**Exemplo: Venda de animal**

```
1. Commercial dispara SaleCompleted
2. Livestock handler → marca animal como vendido, fecha lote se vazio
3. Financial handler → registra receita, atualiza fluxo de caixa
4. Analytics handler → recalcula KPIs, atualiza dashboard
5. AI handler → reavalia recomendações

Tempo esperado: < 2 segundos (p95)
```

**Estratégia de retry:**
- Falhas temporárias: retry com backoff exponencial (3 tentativas)
- Falhas permanentes: movido para dead letter queue
- Alertas: falhas após 3 retries notificam time de engenharia

---

# 8. Estratégia Multi-Tenant

## 8.1 Modelo: Database-per-Tenant

```
┌─────────────────────────────────────────────┐
│              PostgreSQL Instance              │
│                                               │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│  │  Master  │  │ Tenant 1 │  │ Tenant 2 │   │
│  │   DB     │  │    DB    │  │    DB    │   │
│  │          │  │          │  │          │   │
│  │ tenants  │  │ animals  │  │ animals  │   │
│  │ users    │  │ lots     │  │ lots     │   │
│  │ plans    │  │ finances │  │ finances │   │
│  │ global   │  │ ...      │  │ ...      │   │
│  └──────────┘  └──────────┘  └──────────┘   │
│                                               │
│  ┌──────────┐  ┌──────────┐                  │
│  │ Tenant 3 │  │ Tenant N │  ...             │
│  │    DB    │  │    DB    │                  │
│  └──────────┘  └──────────┘                  │
└─────────────────────────────────────────────┘
```

## 8.2 Banco Master

O banco `master` armazena dados que transcendem tenants:

| Tabela | Descrição |
|---|---|
| `tenants` | Registro de empresas, domínio, plano |
| `users` | Usuários globais (vinculados a tenants) |
| `tenant_user` | Relacionamento usuário × tenant |
| `plans` | Planos e features disponíveis |
| `subscriptions` | Assinaturas e cobranças |
| `feature_flags` | Configuração global de flags |
| `audit_log` | Auditoria cross-tenant (admin) |

## 8.3 Identificação do Tenant

O tenant é identificado em toda requisição:

```
┌──────────┐
│ Requisição│
└─────┬────┘
      │
      ▼
┌──────────────┐
│TenantResolver │──▶ Subdomínio: tenant.bovicontrol.com
│  Middleware   │──▶ Header:    X-Tenant-Id
│               │──▶ Query:     ?tenant=uuid (webhook)
└──────┬───────┘
       │
       ▼
┌──────────────┐
│ Tenant DB    │
│ Connection   │
└──────────────┘
```

## 8.4 Isolamento

| Recurso | Estratégia de Isolamento |
|---|---|
| Banco de Dados | Database dedicado |
| Cache (Redis) | Key prefix por tenant (`tenant:{id}:cache-key`) |
| Filas | Queue dedicada por tenant (`tenant-{id}`) |
| Arquivos (S3) | Prefixo por tenant (`/{tenant-id}/documents/`) |
| Logs | `tenant_id` em todo log estruturado |
| Rate Limit | Por tenant (não por IP) |

## 8.5 Onboarding de Tenant

```
1. Admin/self-service cria empresa
2. Job cria database dedicado
3. Job executa migrations no novo banco
4. Job seed dados iniciais (categorias, perfis padrão)
5. Tenant fica disponível
6. Usuário admin recebe convite por e-mail

Tempo esperado: < 30 segundos
```

---

# 9. Stack Tecnológica — Decisões Detalhadas

## 9.1 Backend

| Componente | Escolha | Versão | Justificativa |
|---|---|---|---|
| Linguagem | PHP | 8.3+ | Tipagem forte, performance, ecossistema |
| Framework | Laravel | 12+ | Produtividade, ecossistema, filas, eventos |
| ORM | Eloquent | — | Vem com Laravel, usado apenas na infra |
| Validação | Laravel + Zod (frontend) | — | Validação compartilhável |
| Autenticação | Laravel Sanctum (JWT) | — | Stateless, multi-tenant compatível |
| Autorização | Spatie Permissions | — | RBAC maduro e testado |
| Filas | Laravel Queues + Redis | — | Nativo, confiável |
| Eventos | Laravel Events + Redis Pub/Sub | — | Suporte nativo a eventos |
| API Docs | Scramble | — | Geração automática OpenAPI |
| Testes | Pest PHP | 3+ | Mais expressivo que PHPUnit |
| Static Analysis | PHPStan | Level 9 (max) | Previne erros em produção |

## 9.2 Frontend Web

| Componente | Escolha | Versão | Justificativa |
|---|---|---|---|
| Framework | React | 19+ | Ecossistema, comunidade, maturidade |
| Linguagem | TypeScript | 5+ (strict) | Segurança de tipos |
| Bundler | Vite | 6+ | Rápido, moderno |
| Estilo | TailwindCSS | 4+ | Produtividade, consistência visual |
| Componentes | Shadcn/UI | — | Acessibilidade, customização, copyleft |
| Estado Servidor | TanStack Query | 5+ | Cache, refetch, mutations |
| Formulários | React Hook Form + Zod | — | Performance, validação |
| Roteamento | TanStack Router | 1+ | Type-safe, search params |
| Tabelas | TanStack Table | 8+ | Headless, flexível |
| Gráficos | Recharts | 2+ | React-native, simples |
| Testes | Vitest + RTL + Playwright | — | Cobertura completa |
| Ícones | Lucide React | — | Consistente com Shadcn |

## 9.3 Mobile

| Componente | Escolha | Versão | Justificativa |
|---|---|---|---|
| Framework | React Native (Expo) | SDK 52+ | Build e deploy simplificados |
| Banco Local | WatermelonDB | — | Offline-first, sincronização |
| Estado | Zustand | — | Leve, simples |
| UI | Custom + NativeWind | — | Tailwind no mobile |
| Navegação | Expo Router | 4+ | File-based routing |

## 9.4 Infraestrutura

| Componente | Escolha | Versão | Justificativa |
|---|---|---|---|
| Containers | Docker + Compose | — | Ambiente consistente |
| Web Server | Nginx | 1.27+ | Performance, reverse proxy |
| Process Manager | Supervisor | — | Workers sempre rodando |
| CI/CD | GitHub Actions | — | Integração nativa com GitHub |
| Monitoramento | Laravel Telescope (dev) + Prometheus (prod) | — | Observabilidade |
| Logs | JSON estruturado → Elasticsearch / Grafana | — | Busca e visualização |

---

# 10. Segurança

## 10.1 Autenticação

```
┌──────────┐                      ┌─────────────┐
│  Client  │                      │ Laravel API  │
└────┬─────┘                      └──────┬───────┘
     │                                    │
     │  POST /api/v1/auth/login           │
     │───────────────────────────────────▶│
     │                                    │
     │  { access_token, refresh_token }   │
     │◀───────────────────────────────────│
     │                                    │
     │  Header: Authorization Bearer ...  │
     │───────────────────────────────────▶│
     │                                    │
     │  401 (access_token expired)        │
     │◀───────────────────────────────────│
     │                                    │
     │  POST /api/v1/auth/refresh         │
     │───────────────────────────────────▶│
     │                                    │
     │  { new access_token }              │
     │◀───────────────────────────────────│
```

- Access token: 15 minutos
- Refresh token: 30 dias (rotacionável)
- Revogação: blacklist em Redis

## 10.2 Autorização (RBAC)

| Role | Escopo | Permissões Típicas |
|---|---|---|
| `tenant_admin` | Tenant | Gerenciar usuários, fazendas, configurações |
| `manager` | Tenant | Criar/editar lotes, animais, finanças |
| `operator` | Tenant | Registrar pesagens, custos, movimentações |
| `viewer` | Tenant | Visualizar dashboards e relatórios |
| `consultant` | Multi-tenant | Acesso leitura a tenants vinculados |
| `super_admin` | Sistema | Gerenciar tenants, planos, configurações globais |

## 10.3 Controles de Segurança

| Controle | Implementação |
|---|---|
| HTTPS | Exclusivo (HTTP redireciona) |
| Criptografia em repouso | Dados sensíveis (documentos fiscais) com AES-256 |
| Criptografia em trânsito | TLS 1.3 |
| Senhas | bcrypt/argon2 (Laravel padrão) |
| Rate Limiting | Por tenant e por IP |
| CORS | Whitelist explícita |
| CSP Headers | Restritivo (sem inline scripts) |
| SQL Injection | Prevenido pelo Eloquent (prepared statements) |
| XSS | Sanitização automática (React) |
| CSRF | SameSite cookies + token (SPA) |
| Backup | Diário automático, retenção 90 dias |
| MFA | Planejado para V1.1 (TOTP + SMS fallback) |

## 10.4 Auditoria

Toda mutação de dados será auditada:

```php
// Exemplo de entrada de auditoria
[
    'id'           => 'uuid',
    'tenant_id'    => 'uuid',
    'user_id'      => 'uuid',
    'event'        => 'AnimalWeighed',
    'entity_type'  => 'Animal',
    'entity_id'    => 'uuid',
    'old_values'   => ['weight_kg' => 450.0],
    'new_values'   => ['weight_kg' => 462.5],
    'ip_address'   => '192.168.1.1',
    'user_agent'   => 'Mozilla/5.0...',
    'created_at'   => '2026-07-06T12:00:00Z',
]
```

**Princípios de auditoria:**
- Nenhum registro é fisicamente removido (Soft Delete)
- Toda alteração gera entrada de auditoria
- Auditoria é imutável (tabela somente insert)
- Retenção: 7 anos (conformidade fiscal)

---

# 11. Observabilidade

## 11.1 Pilares

```
┌───────────────┬──────────────────┬────────────────────┐
│     Logs      │     Métricas     │      Tracing       │
├───────────────┼──────────────────┼────────────────────┤
│ JSON          │ Tempo resposta   │ Trace ID por       │
│ estruturado   │ API              │ requisição         │
│               │                  │                    │
│ tenant_id     │ Filas (tamanho,  │ Span por camada    │
│ user_id       │ latência)        │ (presentation →    │
│               │                  │  infra)            │
│ trace_id      │ Erros (taxa,     │                    │
│               │ tipo)            │ SQL queries        │
│               │                  │                    │
│ nível (info,  │ Cache (hit       │ Eventos (produtor  │
│ warn, error)  │ rate)            │ → consumidor)      │
│               │                  │                    │
│ mensagem      │ Workers          │ Chamadas externas  │
│               │ (throughput)     │                    │
└───────────────┴──────────────────┴────────────────────┘
```

## 11.2 Stack de Observabilidade

| Ambiente | Ferramenta |
|---|---|
| Desenvolvimento | Laravel Telescope |
| Staging | Telescope + Grafana + Loki |
| Produção | Prometheus + Grafana + Loki + Tempo |

## 11.3 Health Checks

```
GET /api/v1/health
{
  "status": "ok",
  "checks": {
    "database": "ok",
    "redis": "ok",
    "queue": "ok",
    "storage": "ok",
    "ai_service": "degraded"
  },
  "version": "1.0.0",
  "timestamp": "2026-07-06T12:00:00Z"
}
```

## 11.4 Alertas

| Condição | Severidade | Canal |
|---|---|---|
| API error rate > 1% | Critical | PagerDuty |
| P95 latency > 2s | Warning | Slack |
| Queue size > 1000 | Warning | Slack |
| Disk usage > 80% | Warning | E-mail |
| Backup failure | Critical | PagerDuty |
| Tenant DB creation failure | Critical | PagerDuty |
| SSL certificate expiring < 7d | Warning | E-mail |

---

# 12. Mobile — Offline First

## 12.1 Estratégia

O aplicativo móvel deve funcionar plenamente em regiões sem conectividade.

```
┌─────────────────────────────────────────────────────┐
│              Mobile App (React Native)               │
│                                                      │
│  ┌──────────┐    ┌──────────────┐    ┌───────────┐ │
│  │   UI     │───▶│  Zustand     │───▶│WatermelonDB│ │
│  │Components│◀───│  (Estado)    │◀───│ (Local DB) │ │
│  └──────────┘    └──────┬───────┘    └─────┬─────┘ │
│                         │                   │       │
│                         ▼                   │       │
│                  ┌──────────────┐           │       │
│                  │ Sync Engine  │◀──────────┘       │
│                  │              │                    │
│                  │ - Pull       │                    │
│                  │ - Push       │                    │
│                  │ - Conflict   │                    │
│                  │ - Retry      │                    │
│                  └──────┬───────┘                    │
└─────────────────────────┼───────────────────────────┘
                          │
                    ┌─────┴──────┐
                    │  API       │
                    │ (conectado)│
                    └────────────┘
```

## 12.2 Componentes da Sincronização

| Componente | Responsabilidade |
|---|---|
| **Pull Engine** | Baixa alterações do servidor desde o último sync |
| **Push Engine** | Envia alterações locais pendentes para o servidor |
| **Conflict Resolver** | Resolve conflitos (last-write-wins com merge de campos) |
| **Retry Queue** | Re-tenta envios falhos com backoff exponencial |
| **Sync Status** | Indica ao usuário estado da sincronização |

## 12.3 Estratégia de Conflito

Para conflitos de edição concorrente (mobile vs. web):
1. Cada registro tem `updated_at` e `synced_at`
2. Conflito detectado quando `local.updated_at > server.synced_at` e `server.updated_at > local.synced_at`
3. Resolução: last-write-wins (timestamp mais recente prevalece)
4. Usuário notificado quando seus dados locais são sobrescritos

---

# 13. Deploy e Infraestrutura

## 13.1 Ambientes

```
┌─────────────┐   ┌─────────────┐   ┌─────────────┐
│     Dev     │   │   Staging   │   │  Production │
├─────────────┤   ├─────────────┤   ├─────────────┤
│ Docker       │   │ Docker       │   │ Docker Swarm │
│ Compose     │   │ Compose     │   │ ou K8s      │
│             │   │             │   │             │
│ Local       │   │ Homologação │   │ Alta        │
│             │   │             │   │ Disponib.   │
│             │   │             │   │             │
│ Dados       │   │ Dados       │   │ Dados reais │
│ anonimiz.   │   │ anonimiz.   │   │             │
└─────────────┘   └─────────────┘   └─────────────┘
```

## 13.2 Docker Compose (Dev)

```yaml
# docker-compose.yml (conceitual)
services:
  nginx:
    image: nginx:1.27-alpine
  php:
    build: ./docker/php
    volumes: [.:/var/www]
  postgres_master:
    image: postgres:16-alpine
  redis:
    image: redis:7-alpine
  worker:
    build: ./docker/php
    command: php artisan horizon
  scheduler:
    build: ./docker/php
    command: php artisan schedule:work
  frontend:
    build: ./frontend
    command: npm run dev
```

## 13.3 CI/CD Pipeline (GitHub Actions)

```
Push / PR
  │
  ▼
┌──────────────┐
│ Lint & Static │  PHPStan level 9 + ESLint + Prettier
│   Analysis    │
└──────┬───────┘
       │
       ▼
┌──────────────┐
│    Tests     │  Unit + Feature + Integration
│              │  Playwright (E2E)
└──────┬───────┘
       │
       ▼
┌──────────────┐
│    Build     │  Docker images + assets
└──────┬───────┘
       │
       ▼
┌──────────────┐
│    Deploy    │  Staging (automático) / Prod (aprovação)
└──────────────┘
```

## 13.4 Estratégia de Backup

| O quê | Frequência | Retenção | Local |
|---|---|---|---|
| Banco Master | Diário | 90 dias | S3/R2 |
| Bancos Tenant | Diário (staggered) | 90 dias | S3/R2 |
| Arquivos (documentos) | Diário | 90 dias | S3/R2 (versionado) |
| Configurações | Git + backup semanal | Indefinido | Git + S3 |

---

# 14. Evolução Arquitetural (Roadmap Técnico)

## 14.1 V1 — Modular Monolith (MVP)

- Estrutura de diretórios por domínio
- Comunicação interna síncrona + eventos no mesmo processo
- Mesmo banco para leitura e escrita
- Monolith deploy único

**Quando migrar:** Sinais de que o monolith está chegando ao limite:
- Diferentes domínios com cargas de tráfego muito distintas
- Necessidade de escalar domínios independentemente
- Times diferentes trabalhando em domínios diferentes

## 14.2 V2 — CQRS + Read Models

- Separação de comandos (escrita) e consultas (leitura)
- Read models otimizados para dashboards e relatórios
- Projeções atualizadas por eventos
- Escrita permanece no modelo de domínio
- Leitura usa queries diretas em projeções/materialized views

## 14.3 V3 — Extração de Microserviços (Se Necessário)

- Domínios de alta carga extraídos para serviços independentes
- Analytics como candidato primário (leitura pesada)
- AI como candidato secundário (processamento isolado)
- Comunicação via message broker (RabbitMQ / SQS)
- API Gateway para roteamento unificado

## 14.4 V4 — Event Sourcing (Se Necessário)

- Event store como fonte primária da verdade
- Estado atual derivado de eventos
- Replay completo para novos read models
- Auditoria nativa (todo evento é histórico)

---

# 15. Referências

| Documento | Relação |
|---|---|
| `00-product-vision.md` | Visão estratégica do produto |
| `01-problema.md` | Problema de negócio |
| `02-personas` | Personas e perfis de usuário |
| `03-jornada-do-cliente.md` | Jornada do cliente |
| `04-proposta-de-valor` | Proposta de valor |
| `05-concorrentes` | Análise competitiva |
| `06-modelo-negocio.md` | Modelo de negócio |
| `07-mvp.md` | Escopo do MVP |
| `08-kpis-do-produto.md` | KPIs do produto |
| `09-product-requirements-document.md` | Requisitos do produto |
| `11-database.md` | Modelagem de dados (futuro) |
| `12-api.md` | Especificação da API (futuro) |

---

**Versão:** 1.0.0

**Status:** Draft

**Próximo documento:** `11-database.md`

**Última atualização:** Julho/2026
