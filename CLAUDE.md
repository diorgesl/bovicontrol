# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Status

**BoviControl** is in the Product Discovery phase (Sprint 0 completed). No code exists yet — the entire repository is documentation written in Brazilian Portuguese. The MVP is targeted for April 2027 (~9 months from now).

The project is a SaaS platform for financial and operational management of beef cattle production. Its core differentiator: transforming zootechnical data into financial intelligence (ROI, margins, profit projections) rather than just animal tracking.

## Documentation Map

All specs are in `docs/`, numbered by discovery order. The key technical documents are:

| File | Content |
|---|---|
| `docs/00-product-vision.md` | Strategic vision — the "why" |
| `docs/10-arquitetura.md` | **Architecture bible** — C4 diagrams, DDD bounded contexts, event catalog, Clean Architecture layers, multi-tenant strategy, security, observability, directory structure |
| `docs/11-database.md` | Complete PostgreSQL schema — master DB + per-tenant DBs, all tables with columns, indexes, conventions |
| `docs/12-api.md` | Complete OpenAPI 3.1 specification — every endpoint, request/response schemas, auth flow, WebSocket events, pagination |
| `docs/13-domain-model.md` | DDD tactical patterns — entities, value objects, aggregates, domain services, repositories per bounded context |
| `docs/14-modulos.md` | 7 modules (M1-M7) with dependencies, submodules, APIs, build order |
| `docs/16-regras-de-negocio.md` | 50 business rules (RN-001 to RN-050) with formulas, validations, and state transitions |
| `docs/17-eventos-do-sistema.md` | 21 domain events (EVT-001 to EVT-021) with full payloads, pre-conditions, handlers, retry/DLQ policies |
| `docs/19-roadmap.md` | Sprint timeline, milestones, team composition, risk mitigation |

Supporting product docs: `01-problema.md`, `02-personas.md`, `03-jornada-do-cliente.md`, `04-proposta-de-valor.md`, `05-concorrentes.md`, `06-modelo-negocio.md`, `07-mvp.md`, `08-kpis-do-produto.md`, `09-product-requirements-document.md`, `15-user-stories.md`, `18-glossario.md`.

## Architecture (from `docs/10-arquitetura.md`)

**V1: Modular Monolith** using Laravel 12+ / PHP 8.3+. The code is organized by bounded context, deployed as a single unit. CQRS and Event Sourcing are deferred to V2/V4.

### Principles (non-negotiable)
- **Domain-Driven Design** — 11 bounded contexts, ubiquitous language per context
- **Clean Architecture** — Domain → Application → Infrastructure → Presentation (dependencies inward)
- **SOLID** — every class follows all five principles
- **Event-Driven** — cross-domain communication via async events (Laravel Events + Redis Pub/Sub)
- **API First** — OpenAPI 3.1 spec before implementation, versioned via `/api/v1/`
- **Multi-Tenant** — database-per-tenant (one PostgreSQL DB per company + a shared `master` DB for auth/plans)
- **TDD** — Pest PHP, 80% minimum coverage, test-first workflow
- **Feature Flags** — per-tenant and per-user toggles for gradual rollouts

### Bounded Contexts (DDD)
**Core** (maximum investment, zero shortcuts): Financial, Livestock, Commercial
**Supporting** (good design, may leverage existing solutions): Analytics, AI, Assets, Identity, Notification
**Generic** (can use off-the-shelf): Administration, Integration

### Tech Stack
- **Backend:** Laravel 12+, PHP 8.3+, PostgreSQL 16+, Redis 7+, Nginx, Supervisor, Docker
- **Frontend:** React 19+, TypeScript 5+ (strict), TailwindCSS 4+, Shadcn/UI, TanStack Query 5+, React Hook Form + Zod, TanStack Router, Vite
- **Mobile:** React Native (Expo SDK 52+), WatermelonDB (offline-first), Zustand
- **Testing:** Pest PHP (backend), Vitest + Testing Library + Playwright (frontend)
- **Static Analysis:** PHPStan level 9 (max), ESLint
- **Observability:** Laravel Telescope (dev), Prometheus + Grafana + Loki + Tempo (prod)

### Directory Structure (Modular Monolith)
```
backend/app/Domains/{Financial,Livestock,Commercial,Analytics,AI,Administration,Identity,Notification,Assets,Integration}/
  Domain/        — Entities, ValueObjects, Aggregates, Services, Events, Repositories/Interfaces
  Application/   — UseCases, DTOs, Commands, Queries, Interfaces
  Infrastructure/— Repositories (Eloquent), Services, EventHandlers
  Presentation/  — Controllers, Requests, Resources

backend/app/Shared/Domain/ValueObjects/  — Money, Weight, DateRange (kernel compartilhado)
backend/database/migrations/{master,tenant}/
backend/tests/{Unit,Feature,Integration}/
```

## Module Build Order (from `docs/14-modulos.md` and `docs/19-roadmap.md`)

```
M1 Identity → M2 Administration → M3 Livestock → M4 Financial + M5 Commercial (parallel) → M6 Analytics → M7 AI
```

Each module is a vertical slice: Domain + Application + Infrastructure + Presentation + Tests + OpenAPI docs + Audit + RBAC + Structured logs + Events.

## Identifier System

Every artifact has a unique prefixed ID used across all docs:
- `EP-XXX` — Epic
- `FEAT-XXX` — Feature
- `US-XXX` — User Story
- `RN-XXX` — Business Rule
- `EVT-XXX` — Domain Event
- `API-XXX` — API Endpoint
- `DB-XXX` — Database Table

## Key Design Decisions

- **Lot (Lote) is the central entity**, not Animal. Each lot is a business unit with its own P&L.
- **Soft delete everywhere** — no physical deletes, `deleted_at` column on every business table.
- **Full audit trail** — every mutation records `user_id`, old/new values, IP, timestamp.
- **Transactional Outbox pattern** — events written atomically with data mutations, then published via Redis queue.
- **At-least-once delivery** with idempotent handlers (3 retries with exponential backoff, then DLQ).
- **Database-per-tenant** — each company gets a dedicated PostgreSQL database provisioned automatically on signup.
- **Offline-first mobile** — WatermelonDB local storage, custom sync engine with conflict resolution (last-write-wins).
- **`AnimalWeighed` is the highest-frequency event** (EVT-005, 7 handlers). Bulk weighing debounces lot-level handlers by 30s.
- **`SaleCompleted` is the most impactful event** (EVT-015, 10 handlers) — touches Livestock, Financial, Analytics, AI, and Notification.

## When Implementation Begins

1. Read `docs/10-arquitetura.md` first for the full architecture picture.
2. Follow the module build order in `docs/14-modulos.md`.
3. Reference `docs/11-database.md` for schema, `docs/12-api.md` for endpoints, `docs/16-regras-de-negocio.md` for business rules, and `docs/17-eventos-do-sistema.md` for event contracts.
4. Use `docs/18-glossario.md` to resolve domain terminology.
5. The README.md at the repo root is the executive summary.
