# Documento de Eventos do Sistema

**Documento:** 17-eventos-do-sistema.md

**Versão:** 1.0.0

**Status:** Draft

**Sprint:** 0 — Product Discovery

**Autor:** Diorges Rocha + Claude

**Data:** Julho/2026

---

# 1. Objetivo

Este documento cataloga todos os eventos de domínio e de sistema do BoviControl, seguindo o padrão Event Driven definido em `10-arquitetura.md`. Cada evento é identificado unicamente (EVT-XXX) e descrito com payload, pré-condições, handlers registrados, efeitos colaterais e tratamento de falhas.

---

# 2. Arquitetura de Eventos

## 2.1 Fluxo de Vida de um Evento

```
┌──────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐
│ Domínio  │───▶│ Outbox   │───▶│  Queue   │───▶│ Handler  │
│ dispara  │    │ (atomic) │    │  (Redis) │    │ assínc.   │
└──────────┘    └──────────┘    └──────────┘    └─────┬────┘
                                                      │
                                          ┌───────────┼───────────┐
                                          ▼           ▼           ▼
                                    ┌──────────┐┌──────────┐┌──────────┐
                                    │Projeção  ││Notificação││  Outro   │
                                    │Analytics││          ││ Domínio  │
                                    └──────────┘└──────────┘└──────────┘
```

## 2.2 Estrutura de um Evento

```php
abstract class DomainEvent
{
    public readonly string $eventId;       // UUID v7
    public readonly string $tenantId;      // UUID
    public readonly string $aggregateType; // Lot, Animal, Cost
    public readonly string $aggregateId;   // UUID
    public readonly int    $version;       // Schema version (1)
    public readonly string $occurredAt;    // ISO 8601
    public readonly string $recordedBy;    // UserId
}
```

## 2.3 Garantias

| Garantia | Implementação |
|---|---|
| **Atomicidade** | Evento escrito na outbox na mesma transação da mutação |
| **Entrega** | At-least-once (handlers devem ser idempotentes) |
| **Ordenação** | Best-effort por `aggregate_id` |
| **Retry** | 3 tentativas com backoff exponencial (1s, 5s, 25s) |
| **Dead Letter** | Eventos que falham 3× são movidos para DLQ |
| **Replay** | Eventos armazenados na outbox por 90 dias |

## 2.4 Idempotência

Handlers usam `event_id` como chave de idempotência:

```php
if (ProcessedEvent::where('event_id', $event->eventId)->exists()) {
    return; // Já processado
}
// ... processa evento ...
ProcessedEvent::create(['event_id' => $event->eventId]);
```

---

# 3. Catálogo de Eventos

## 3.1 Domínio Livestock

### EVT-001 | LotCreated

- **Agregado:** Lot
- **Descrição:** Um novo lote foi criado.

**Payload:**
```json
{
  "lot_id": "uuid",
  "farm_id": "uuid",
  "code": "L22",
  "category": "fattening",
  "purpose": "fattening",
  "start_date": "2026-07-06",
  "expected_end_date": "2026-10-15"
}
```

**Pré-condições:**
- Fazenda existe e está ativa
- Código único na fazenda

**Handlers:**

| Handler | Domínio | Ação |
|---|---|---|
| `InitializeLotIndicators` | Analytics | Cria registro inicial de indicadores para o lote |
| `TrackLotForAI` | AI | Inicia tracking do lote para recomendações |
| `NotifyLotCreated` | Notification | Notifica gerentes da fazenda |

---

### EVT-002 | LotClosed

- **Agregado:** Lot
- **Descrição:** Um lote foi encerrado. Todos os animais foram vendidos, transferidos ou morreram.

**Payload:**
```json
{
  "lot_id": "uuid",
  "farm_id": "uuid",
  "code": "L18",
  "end_date": "2026-08-01",
  "final_quantity": 350,
  "total_weight_kg": 182175.000,
  "total_costs": "45780.5000",
  "total_revenues": "320000.0000",
  "final_roi": 15.8000,
  "final_profit": "84219.5000",
  "closed_by": "uuid"
}
```

**Handlers:**

| Handler | Domínio | Ação |
|---|---|---|
| `FinalizeLotIndicators` | Analytics | Marca indicadores como finais, arquiva série histórica |
| `UpdateClosedLotMetrics` | AI | Alimenta modelo de aprendizado com resultado final |
| `GenerateLotReport` | Analytics | Dispara geração de relatório final do lote |

---

### EVT-003 | AnimalPurchased

- **Agregado:** Animal (via Lot)
- **Descrição:** Um ou mais animais foram adquiridos e adicionados a um lote.

**Payload:**
```json
{
  "lot_id": "uuid",
  "animals": [
    {
      "animal_id": "uuid",
      "tag": "N123",
      "breed": "Nelore",
      "sex": "male",
      "initial_weight_kg": 380.000,
      "purchase_cost": "3200.0000",
      "supplier_id": "uuid"
    }
  ],
  "purchase_id": "uuid",
  "purchase_date": "2026-07-06",
  "total_cost": "160000.0000"
}
```

**Pré-condições:**
- Lote existe e está ativo
- Brincos não duplicados no lote
- RFIDs não duplicados no tenant

**Handlers:**

| Handler | Domínio | Ação |
|---|---|---|
| `UpdateLotFinancialsOnPurchase` | Financial | Atualiza `capital_invested` do lote |
| `UpdateLotIndicators` | Analytics | Recalcula indicadores do lote |
| `StoreAnimalDocuments` | Assets | Vincula documentos da compra aos animais |
| `TrackSupplierPerformance` | Analytics | Registra dados para análise de fornecedor |

---

### EVT-004 | AnimalSold

- **Agregado:** Animal (via Lot)
- **Descrição:** Um animal foi vendido.

**Payload:**
```json
{
  "animal_id": "uuid",
  "lot_id": "uuid",
  "sale_id": "uuid",
  "weight_kg": 520.500,
  "weight_arroba": 34.700,
  "price_per_arroba": "325.0000",
  "sale_amount": "11277.5000",
  "customer_id": "uuid",
  "sale_date": "2026-07-06"
}
```

**Handlers:**

| Handler | Domínio | Ação |
|---|---|---|
| `MarkAnimalAsSold` | Livestock | Atualiza status, exit_date, sale_price |
| `UpdateLotOnAnimalSold` | Livestock | Decrementa quantidade, recalcula peso total e médio |
| `CreateRevenueFromSale` | Financial | Cria registro de receita automaticamente |
| `UpdateCashFlow` | Financial | Adiciona entrada no fluxo de caixa |
| `RecalculateIndicators` | Analytics | Atualiza ROI, lucro por cabeça, margens |
| `RefreshDashboard` | Analytics | Notifica frontend para atualizar dashboard |
| `LearnFromSale` | AI | Registra resultado para melhorar recomendações futuras |

---

### EVT-005 | AnimalWeighed

- **Agregado:** Animal (via Lot)
- **Descrição:** Um animal foi pesado. Este é o evento mais frequente e de maior impacto no sistema.

**Payload:**
```json
{
  "animal_id": "uuid",
  "lot_id": "uuid",
  "weight_kg": 475.000,
  "weight_arroba": 31.667,
  "weighed_at": "2026-07-06",
  "days_since_last": 5,
  "weight_gain_kg": 12.500,
  "gmd_kg": 2.500,
  "method": "scale"
}
```

**Handlers:**

| Handler | Domínio | Ação |
|---|---|---|
| `UpdateAnimalWeight` | Livestock | Atualiza current_weight e last_weight_date do animal |
| `UpdateLotWeightStats` | Livestock | Recalcula avg_weight, total_weight, GMD do lote |
| `UpdateLotIndicators` | Analytics | Recalcula indicadores (GMD, projeção, custo/kg) |
| `CheckWeightAnomalies` | AI | Verifica variação anormal de peso (RN-016) |
| `ReevaluateSellWindow` | AI | Reavalia recomendação de venda (RN-045) |
| `CheckGMDDrop` | AI | Verifica queda de GMD para alertas (RN-044) |
| `RefreshDashboard` | Analytics | Atualiza widgets do dashboard |

**Otimização (Pesagem em Lote):**
Quando `POST /weights/bulk` gera N eventos `AnimalWeighed`, os handlers `UpdateLotWeightStats` e `UpdateLotIndicators` são executados apenas uma vez após o processamento do lote (debounce de 30 segundos), não N vezes.

---

### EVT-006 | AnimalDied

- **Agregado:** Animal (via Lot)
- **Descrição:** Um animal morreu.

**Payload:**
```json
{
  "animal_id": "uuid",
  "lot_id": "uuid",
  "death_date": "2026-07-05",
  "cause": "disease",
  "cause_detail": "Pneumonia",
  "weight_at_death_kg": 450.000,
  "financial_loss": "5200.0000"
}
```

**Handlers:**

| Handler | Domínio | Ação |
|---|---|---|
| `MarkAnimalAsDead` | Livestock | Atualiza status, exit_date |
| `UpdateLotOnDeath` | Livestock | Decrementa quantidade, recalcula peso total |
| `RecordFinancialLoss` | Financial | Registra perda como custo extraordinário |
| `RecalculateIndicators` | Analytics | Atualiza indicadores do lote |
| `NotifyManagerOnDeath` | Notification | Envia notificação ao gerente da fazenda |
| `TrackMortalityRate` | Analytics | Atualiza taxa de mortalidade do lote/fornecedor |

---

### EVT-007 | AnimalMoved

- **Agregado:** Animal (via Lot)
- **Descrição:** Um animal foi transferido de um lote/fazenda para outro.

**Payload:**
```json
{
  "animal_id": "uuid",
  "from_lot_id": "uuid",
  "to_lot_id": "uuid",
  "from_farm_id": "uuid",
  "to_farm_id": "uuid",
  "movement_date": "2026-07-06",
  "reason": "Reagrupamento por peso"
}
```

**Handlers:**

| Handler | Domínio | Ação |
|---|---|---|
| `UpdateAnimalLot` | Livestock | Atualiza lot_id e farm_id do animal |
| `UpdateSourceLot` | Livestock | Decrementa quantidade e peso do lote origem |
| `UpdateTargetLot` | Livestock | Incrementa quantidade e peso do lote destino |
| `RecordMovementHistory` | Livestock | Registro na tabela de movimentações |

---

## 3.2 Domínio Financial

### EVT-008 | ExpenseCreated

- **Agregado:** Cost
- **Descrição:** Uma nova despesa foi registrada.

**Payload:**
```json
{
  "cost_id": "uuid",
  "lot_id": "uuid",
  "farm_id": "uuid",
  "category_id": "uuid",
  "category_name": "Ração",
  "description": "Compra de ração - 5 toneladas",
  "amount": "12500.0000",
  "cost_date": "2026-07-01",
  "due_date": "2026-07-15",
  "status": "pending"
}
```

**Handlers:**

| Handler | Domínio | Ação |
|---|---|---|
| `UpdateLotCosts` | Livestock | Adiciona ao `total_costs` do lote, recalcula indicadores financeiros |
| `AddToCashFlow` | Financial | Adiciona saída no fluxo de caixa (se pago) |
| `CreateAccountPayable` | Financial | Cria entrada em contas a pagar (se `due_date` futura) |
| `RecalculateIndicators` | Analytics | Atualiza custo diário, custo por kg, margens |
| `CheckCostAnomaly` | AI | Verifica se custo está acima da média histórica |

---

### EVT-009 | RevenueCreated

- **Agregado:** Revenue
- **Descrição:** Uma nova receita foi registrada.

**Payload:**
```json
{
  "revenue_id": "uuid",
  "lot_id": "uuid",
  "farm_id": "uuid",
  "category_id": "uuid",
  "description": "Venda de 50 animais - Frigorífico ABC",
  "amount": "185000.0000",
  "revenue_date": "2026-07-06",
  "status": "received"
}
```

**Handlers:**

| Handler | Domínio | Ação |
|---|---|---|
| `UpdateLotRevenues` | Livestock | Adiciona ao `total_revenues` do lote, recalcula ROI |
| `AddToCashFlow` | Financial | Adiciona entrada no fluxo de caixa |
| `CreateAccountReceivable` | Financial | Cria entrada em contas a receber (se pendente) |
| `RecalculateIndicators` | Analytics | Atualiza ROI, margens, lucro por cabeça |

---

### EVT-010 | PaymentMade

- **Agregado:** Cost
- **Descrição:** Um pagamento de despesa foi efetuado.

**Payload:**
```json
{
  "cost_id": "uuid",
  "amount": "12500.0000",
  "payment_date": "2026-07-06",
  "payment_method": "pix"
}
```

**Handlers:**

| Handler | Domínio | Ação |
|---|---|---|
| `UpdateCostStatus` | Financial | Marca custo como `paid` |
| `MarkAccountAsPaid` | Financial | Atualiza conta a pagar correspondente |
| `UpdateCashFlow` | Financial | Atualiza fluxo de caixa (saída) |

---

### EVT-011 | PaymentReceived

- **Agregado:** Revenue
- **Descrição:** Um recebimento foi confirmado.

**Payload:**
```json
{
  "revenue_id": "uuid",
  "amount": "185000.0000",
  "received_date": "2026-07-06",
  "payment_method": "bank_transfer"
}
```

**Handlers:**

| Handler | Domínio | Ação |
|---|---|---|
| `UpdateRevenueStatus` | Financial | Marca receita como `received` |
| `MarkAccountAsReceived` | Financial | Atualiza conta a receber correspondente |
| `UpdateCashFlow` | Financial | Atualiza fluxo de caixa (entrada) |

---

### EVT-012 | CashflowUpdated

- **Agregado:** CashFlow (Read Model)
- **Descrição:** O fluxo de caixa foi recalculado.

**Payload:**
```json
{
  "farm_id": "uuid",
  "period_start": "2026-06-01",
  "period_end": "2026-07-06",
  "opening_balance": "125000.0000",
  "total_income": "185000.0000",
  "total_expense": "45780.5000",
  "closing_balance": "264219.5000"
}
```

**Handlers:**

| Handler | Domínio | Ação |
|---|---|---|
| `RefreshDashboardWidget` | Analytics | Atualiza widget de fluxo de caixa no dashboard |

---

## 3.3 Domínio Commercial

### EVT-013 | SupplierCreated

- **Agregado:** Supplier
- **Descrição:** Um novo fornecedor foi cadastrado.

**Payload:**
```json
{
  "supplier_id": "uuid",
  "name": "João Fornecedor de Gado",
  "category": "animal_supplier"
}
```

---

### EVT-014 | PurchaseCompleted

- **Agregado:** Purchase
- **Descrição:** Uma compra foi finalizada.

**Payload:**
```json
{
  "purchase_id": "uuid",
  "supplier_id": "uuid",
  "farm_id": "uuid",
  "total_amount": "163500.0000",
  "freight_cost": "3500.0000",
  "items": [
    {
      "description": "Gado Nelore - 50 animais",
      "quantity": 50,
      "unit_price": "3200.0000",
      "total_price": "160000.0000"
    }
  ],
  "purchase_date": "2026-07-06"
}
```

**Handlers:**

| Handler | Domínio | Ação |
|---|---|---|
| `CreateExpenseForPurchase` | Financial | Cria custo correspondente à compra |
| `UpdateSupplierHistory` | Analytics | Atualiza métricas do fornecedor |

---

### EVT-015 | SaleCompleted

- **Agregado:** Sale
- **Descrição:** Uma venda foi finalizada. Este é o evento financeiro mais importante do sistema.

**Payload:**
```json
{
  "sale_id": "uuid",
  "lot_id": "uuid",
  "customer_id": "uuid",
  "farm_id": "uuid",
  "quantity": 50,
  "total_weight_kg": 25500.000,
  "total_weight_arroba": 1700.000,
  "price_per_arroba": "325.0000",
  "gross_amount": "552500.0000",
  "discounts": "1500.0000",
  "commissions": "3500.0000",
  "taxes": "2800.0000",
  "net_amount": "544700.0000",
  "profit_loss": "98700.0000",
  "items": [
    {
      "animal_id": "uuid",
      "weight_kg": 520.500,
      "weight_arroba": 34.700,
      "sale_amount": "11277.5000"
    }
  ],
  "sale_date": "2026-07-06"
}
```

**Handlers:**

| Handler | Domínio | Ação |
|---|---|---|
| `MarkAnimalsAsSold` | Livestock | Atualiza status de cada animal para `sold` |
| `UpdateLotOnSale` | Livestock | Decrementa `quantity`, recalcula peso total e médio |
| `CreateRevenueFromSale` | Financial | Cria receita automaticamente |
| `AddToCashFlow` | Financial | Adiciona entrada no fluxo de caixa |
| `RecalculateAllIndicators` | Analytics | Recalcula ROI, margens, lucro por cabeça/@ |
| `UpdateCustomerHistory` | Analytics | Atualiza métricas do cliente/frigorífico |
| `CheckLotClosure` | Livestock | Verifica se lote pode ser encerrado |
| `RefreshDashboard` | Analytics | Atualiza todos os widgets do dashboard |
| `LearnFromSale` | AI | Registra resultado para ML |
| `NotifySaleCompleted` | Notification | Notifica gerentes e admin |

---

## 3.4 Domínio Administration

### EVT-016 | CompanyCreated

- **Agregado:** Company
- **Descrição:** Uma nova empresa foi cadastrada.

**Payload:**
```json
{
  "company_id": "uuid",
  "tenant_id": "uuid",
  "name": "Agropecuária São João Ltda",
  "document": "00.000.000/0001-00"
}
```

**Handlers:**

| Handler | Domínio | Ação |
|---|---|---|
| `ProvisionTenantDatabase` | Infraestrutura | Cria banco de dados do tenant e executa migrations |
| `SeedDefaultData` | Infraestrutura | Insere categorias, perfis e configurações padrão |
| `CreateDefaultAdminUser` | Identity | Vincula usuário admin ao tenant |

---

### EVT-017 | FarmCreated

- **Agregado:** Farm
- **Descrição:** Uma nova fazenda foi cadastrada.

**Payload:**
```json
{
  "farm_id": "uuid",
  "company_id": "uuid",
  "name": "Fazenda Santa Rita",
  "code": "FSR-01",
  "total_area_ha": 1250.50
}
```

---

### EVT-018 | FarmStatusChanged

- **Agregado:** Farm
- **Descrição:** O status de uma fazenda foi alterado (ex: desativada).

**Payload:**
```json
{
  "farm_id": "uuid",
  "old_status": "active",
  "new_status": "inactive",
  "changed_by": "uuid"
}
```

---

## 3.5 Domínio Identity

### EVT-019 | UserCreated

- **Agregado:** User
- **Descrição:** Um novo usuário foi criado no tenant.

**Payload:**
```json
{
  "user_id": "uuid",
  "tenant_id": "uuid",
  "name": "Maria Santos",
  "email": "maria@fazenda.com.br",
  "role": "operator"
}
```

---

### EVT-020 | UserInvited

- **Agregado:** User
- **Descrição:** Um convite foi enviado para novo usuário.

**Payload:**
```json
{
  "invitation_id": "uuid",
  "tenant_id": "uuid",
  "email": "maria@fazenda.com.br",
  "role": "operator",
  "invited_by": "uuid",
  "expires_at": "2026-07-13T12:00:00Z"
}
```

**Handlers:**

| Handler | Domínio | Ação |
|---|---|---|
| `SendInvitationEmail` | Notification | Envia e-mail com link de cadastro |
| `TrackInvitation` | Administration | Registra convite pendente |

---

### EVT-021 | UserRoleChanged

- **Agregado:** User
- **Descrição:** O perfil de um usuário foi alterado.

**Payload:**
```json
{
  "user_id": "uuid",
  "old_role": "operator",
  "new_role": "manager",
  "changed_by": "uuid"
}
```

---

# 4. Resumo de Eventos

| ID | Evento | Domínio | Handlers | Frequência Estimada |
|---|---|---|---|---|
| EVT-001 | LotCreated | Livestock | 3 | Baixa |
| EVT-002 | LotClosed | Livestock | 3 | Baixa |
| EVT-003 | AnimalPurchased | Livestock | 4 | Média |
| EVT-004 | AnimalSold | Livestock | 7 | Média |
| EVT-005 | AnimalWeighed | Livestock | 7 | **Alta** |
| EVT-006 | AnimalDied | Livestock | 6 | Baixa |
| EVT-007 | AnimalMoved | Livestock | 4 | Baixa |
| EVT-008 | ExpenseCreated | Financial | 5 | Média |
| EVT-009 | RevenueCreated | Financial | 4 | Média |
| EVT-010 | PaymentMade | Financial | 3 | Média |
| EVT-011 | PaymentReceived | Financial | 3 | Média |
| EVT-012 | CashflowUpdated | Financial | 1 | Média |
| EVT-013 | SupplierCreated | Commercial | 0 | Baixa |
| EVT-014 | PurchaseCompleted | Commercial | 2 | Baixa |
| EVT-015 | SaleCompleted | Commercial | 10 | Média |
| EVT-016 | CompanyCreated | Administration | 3 | Muito Baixa |
| EVT-017 | FarmCreated | Administration | 0 | Baixa |
| EVT-018 | FarmStatusChanged | Administration | 0 | Baixa |
| EVT-019 | UserCreated | Identity | 0 | Baixa |
| EVT-020 | UserInvited | Identity | 2 | Baixa |
| EVT-021 | UserRoleChanged | Identity | 0 | Baixa |

**Total: 21 eventos, ~67 handler registrations**

---

# 5. Tratamento de Falhas

## 5.1 Retry Policy

```php
// Configuração de retry por evento
[
    'max_attempts' => 3,
    'backoff' => [1, 5, 25],         // segundos
    'timeout_per_handler' => 30,      // segundos
]
```

## 5.2 Dead Letter Queue

Eventos que falham após 3 tentativas são movidos para a fila `dead_letter`:

```json
{
  "original_event": { "event_id": "...", "event_type": "AnimalWeighed", "..." },
  "failed_handler": "CheckGMDDrop",
  "exception": "ConnectionTimeout: Redis connection failed",
  "attempts": 3,
  "last_attempt_at": "2026-07-06T12:05:00Z",
  "moved_to_dlq_at": "2026-07-06T12:05:30Z"
}
```

## 5.3 Recuperação de DLQ

- DLQ é monitorada por alertas (mais de 5 eventos na DLQ → notificação crítica)
- Reprocessamento manual via comando: `php artisan events:retry-dlq {event_id}`
- Reprocessamento em lote: `php artisan events:retry-all-dlq`

---

# 6. Monitoramento

| Métrica | Descrição | Alerta |
|---|---|---|
| `events_published_total` | Total de eventos publicados (por tipo) | — |
| `events_processed_total` | Total de eventos processados (por handler) | — |
| `events_failed_total` | Total de falhas (por handler) | > 10/hora |
| `events_dlq_size` | Tamanho da dead letter queue | > 5 |
| `event_processing_duration_ms` | P95 de tempo de processamento | > 30s |

---

# Referências

| Documento | Conteúdo |
|---|---|
| `10-arquitetura.md` | Arquitetura orientada a eventos, Event Bus |
| `13-domain-model.md` | Agregados e entidades |
| `16-regras-de-negocio.md` | Regras de negócio associadas |

---

**Versão:** 1.0.0

**Status:** Draft

**Última atualização:** Julho/2026
