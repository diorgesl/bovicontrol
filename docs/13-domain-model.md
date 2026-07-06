# Documento de Modelo de Domínio

**Documento:** 13-domain-model.md

**Versão:** 1.0.0

**Status:** Draft

**Sprint:** 0 — Product Discovery

**Autor:** Diorges Rocha + Claude

**Data:** Julho/2026

---

# 1. Objetivo

Este documento define o modelo de domínio do BoviControl utilizando os padrões táticos do Domain-Driven Design: Entidades, Value Objects, Agregados, Serviços de Domínio, Repositórios e Eventos de Domínio.

Ele complementa `10-arquitetura.md` com o detalhamento tático de cada Bounded Context e serve como referência para implementação da camada de domínio.

---

# 2. Convenções do Modelo

## 2.1 Padrões Táticos

| Padrão | Definição | Exemplo |
|---|---|---|
| **Entity** | Objeto com identidade contínua ao longo do tempo | `Animal`, `Lot`, `Cost` |
| **Value Object** | Objeto definido por seus atributos, imutável, sem identidade | `Money`, `Weight`, `DateRange` |
| **Aggregate** | Cluster de entidades e VOs tratados como unidade | `Lot` (raiz), `Animal` (filho) |
| **Aggregate Root** | Única entrada para o agregado, garante invariantes | `Lot` |
| **Domain Service** | Lógica que não pertence a uma entidade específica | `GMDCalculator`, `ProfitCalculator` |
| **Repository** | Interface para persistência de agregados | `LotRepository` |
| **Domain Event** | Fato de negócio que já aconteceu | `AnimalWeighed`, `LotClosed` |

## 2.2 Regras de Design

- Agregados referenciam outros agregados por ID (nunca por referência direta)
- Value Objects são sempre imutáveis
- Agregados garantem todos os invariantes de seus filhos
- Um repositório por agregado raiz
- Regra de consistência: o agregado raiz deve estar consistente após cada operação

---

# 3. Domínio Livestock (Core)

O domínio Livestock é o coração do sistema. A entidade central é o **Lot** (Lote), tratado como unidade de negócio.

## 3.1 Agregado: Lot

```
┌─────────────────────────────────────────────────────────┐
│                   Lot (Aggregate Root)                   │
├─────────────────────────────────────────────────────────┤
│  id: LotId                                              │
│  farmId: FarmId                                         │
│  code: string                                           │
│  description: string                                     │
│  category: LotCategory (VO)                             │
│  purpose: LotPurpose (VO)                               │
│  quantity: int                                          │
│  startDate: Date                                        │
│  expectedEndDate: Date?                                 │
│  endDate: Date?                                         │
│  status: LotStatus (VO)                                 │
│  avgWeight: Weight (VO)                                 │
│  totalWeight: Weight (VO)                               │
│  initialAvgWeight: Weight (VO)                          │
│  gmd: GMD (VO)                                          │
│  daysInFeedlot: int                                     │
│  capitalInvested: Money (VO)                            │
│  totalCosts: Money (VO)                                  │
│  totalRevenues: Money (VO)                              │
│  expectedProfit: Money (VO)                             │
│  roi: Percent (VO)                                      │
│                                                         │
│  animals: Animal[] (1..*)                               │
│  weightRecords: WeightRecord[] (0..*)                   │
├─────────────────────────────────────────────────────────┤
│  + addAnimal(Animal): void                              │
│  + removeAnimal(AnimalId): void                         │
│  + recordWeight(AnimalId, Weight): void                 │
│  + updateFinancials(Money, Money): void                 │
│  + close(Date): void                                     │
│  + calculateIndicators(): LotIndicators                 │
│  + canClose(): bool                                     │
└─────────────────────────────────────────────────────────┘
```

### Invariantes

| # | Regra |
|---|---|
| INV-LOT-001 | `quantity` deve sempre refletir a contagem de animais ativos |
| INV-LOT-002 | `status` só pode transitar: `active` → `closed` (nunca reabre) |
| INV-LOT-003 | Lote só fecha se todos os animais tiverem status final (`sold`, `died`, `transferred`) |
| INV-LOT-004 | `startDate` não pode ser futura |
| INV-LOT-005 | `endDate` deve ser posterior a `startDate` |
| INV-LOT-006 | Código (`code`) é único por fazenda |
| INV-LOT-007 | `avgWeight` é recalculado a cada `AnimalWeighed` |
| INV-LOT-008 | Lote fechado não aceita novas operações |

### Estados e Transições

```
                    ┌──────────┐
                    │  active  │
                    └────┬─────┘
                         │ close()
                         ▼
                    ┌──────────┐
                    │  closed  │
                    └──────────┘
```

## 3.2 Entidade: Animal

```
┌─────────────────────────────────────────────────────────┐
│                       Animal (Entity)                    │
├─────────────────────────────────────────────────────────┤
│  id: AnimalId                                           │
│  lotId: LotId                                           │
│  farmId: FarmId                                         │
│  tag: string                                            │
│  rfid: string?                                          │
│  sex: Sex (VO)                                          │
│  breed: string?                                         │
│  category: AnimalCategory (VO)                          │
│  birthDate: Date?                                       │
│  origin: Origin (VO)                                    │
│  supplierId: SupplierId?                                │
│  initialWeight: Weight (VO)                             │
│  currentWeight: Weight (VO)                             │
│  entryDate: Date                                        │
│  lastWeightDate: Date?                                  │
│  exitDate: Date?                                        │
│  status: AnimalStatus (VO)                              │
│  exitReason: ExitReason? (VO)                           │
│  purchaseCost: Money (VO)?                              │
│  salePrice: Money (VO)?                                 │
├─────────────────────────────────────────────────────────┤
│  + weigh(Weight, Date): void                            │
│  + sell(Money, Date, CustomerId): void                  │
│  + markDead(Date, Cause): void                          │
│  + transfer(LotId, FarmId, Date): void                  │
│  + calculateGMD(): GMD?                                 │
│  + isActive(): bool                                     │
└─────────────────────────────────────────────────────────┘
```

### Estados e Transições

```
                    ┌──────────┐
                    │  active  │
                    └────┬─────┘
                         │
          ┌──────────────┼──────────────┐
          │              │              │
          ▼              ▼              ▼
    ┌──────────┐  ┌──────────┐  ┌──────────────┐
    │   sold   │  │   died   │  │ transferred  │
    └──────────┘  └──────────┘  └──────────────┘
```

## 3.3 Value Objects — Livestock

### Weight

```
Weight
  ├─ valueKg: decimal (10,3)
  ├─ valueArroba: decimal (10,3)
  ├─ toString(): string
  ├─ toKg(): decimal
  ├─ toArroba(): decimal
  ├─ add(Weight): Weight
  ├─ subtract(Weight): Weight
  └─ fromKg(decimal): Weight       // Arroba = kg / 15
```

### LotStatus

```
LotStatus (Enum)
  ├─ active
  └─ closed
```

### AnimalStatus

```
AnimalStatus (Enum)
  ├─ active
  ├─ sold
  ├─ died
  └─ transferred
```

### AnimalCategory

```
AnimalCategory (Enum)
  ├─ calf          // Bezerro
  ├─ yearling      // Garrote / Novilho
  └─ adult         // Adulto
```

### LotCategory

```
LotCategory (Enum)
  ├─ purchase      // Compra
  ├─ rearing       // Recria
  ├─ fattening     // Engorda
  └─ finishing     // Terminação
```

### GMD (Ganho Médio Diário)

```
GMD
  ├─ valueKgPerDay: decimal (8,3)
  ├─ period: DateRange
  ├─ toString(): string
  └─ fromWeights(Weight, Weight, int days): GMD
```

### Sex

```
Sex (Enum)
  ├─ male
  └─ female
```

### Origin

```
Origin (Enum)
  ├─ purchased        // Comprado
  ├─ born_on_farm     // Nascido na fazenda
  └─ transferred      // Transferido de outro lote
```

### ExitReason

```
ExitReason (Enum)
  ├─ sold
  ├─ died
  └─ transferred
```

## 3.4 Domain Services — Livestock

### GMDCalculator

```php
interface GMDCalculator
{
    public function calculate(Animal $animal, DateRange $period): ?GMD;
    public function calculateForLot(Lot $lot): GMD;           // Média do lote
}
```

### ProfitEstimator

```php
interface ProfitEstimator
{
    public function estimateForAnimal(Animal $animal): Money;
    public function estimateForLot(Lot $lot, ?Date $sellDate, ?Money $pricePerArroba): ProfitProjection;
}
```

### WeightProjector

```php
interface WeightProjector
{
    public function projectWeight(Animal $animal, int $daysAhead): Weight;
    public function projectLotWeight(Lot $lot, int $daysAhead): Weight;
}
```

## 3.5 Repositórios

```php
interface LotRepository
{
    public function find(LotId $id): ?Lot;
    public function findByFarm(FarmId $farmId): array;
    public function findActive(): array;
    public function save(Lot $lot): void;
    public function delete(LotId $id): void;    // Soft delete
}

interface AnimalRepository
{
    public function find(AnimalId $id): ?Animal;
    public function findByLot(LotId $lotId): array;
    public function findByTag(FarmId $farmId, string $tag): ?Animal;
    public function save(Animal $animal): void;
    public function delete(AnimalId $id): void;
    public function saveMany(array $animals): void;
}
```

---

# 4. Domínio Financial (Core)

## 4.1 Agregado: Cost

```
┌─────────────────────────────────────────────────────────┐
│                  Cost (Aggregate Root)                   │
├─────────────────────────────────────────────────────────┤
│  id: CostId                                             │
│  lotId: LotId?                                          │
│  farmId: FarmId?                                        │
│  categoryId: CategoryId                                 │
│  description: string                                    │
│  amount: Money (VO)                                     │
│  costDate: Date                                         │
│  dueDate: Date?                                         │
│  paymentDate: Date?                                     │
│  status: PaymentStatus (VO)                             │
│  paymentMethod: PaymentMethod? (VO)                     │
│  supplierId: SupplierId?                                │
│  documentNumber: string?                                │
│  isRecurring: bool                                      │
│  recurringRule: RecurringRule? (VO)                     │
├─────────────────────────────────────────────────────────┤
│  + pay(Date, PaymentMethod): void                       │
│  + cancel(): void                                       │
│  + isOverdue(): bool                                    │
│  + belongsToLot(LotId): bool                            │
└─────────────────────────────────────────────────────────┘
```

### Estados

```
                         ┌──────────┐
                         │ pending  │
                         └────┬─────┘
                              │
                    ┌─────────┼──────────┐
                    │ pay()              │ cancel()
                    ▼                    ▼
              ┌──────────┐        ┌──────────┐
              │   paid   │        │ cancelled│
              └──────────┘        └──────────┘
```

## 4.2 Agregado: Revenue

Mesma estrutura de Cost, mas representando entrada de receita.

```
Revenue (Aggregate Root)
  ├─ id: RevenueId
  ├─ lotId: LotId?
  ├─ farmId: FarmId?
  ├─ categoryId: CategoryId
  ├─ description: string
  ├─ amount: Money (VO)
  ├─ revenueDate: Date
  ├─ expectedDate: Date?
  ├─ receivedDate: Date?
  ├─ status: PaymentStatus (VO)
  ├─ paymentMethod: PaymentMethod? (VO)
  ├─ customerId: CustomerId?
  └─ documentNumber: string?
```

## 4.3 Value Objects — Financial

### Money

```
Money
  ├─ amount: decimal (19,4)
  ├─ currency: string ("BRL")
  ├─ toString(): string
  ├─ add(Money): Money
  ├─ subtract(Money): Money
  ├─ multiply(decimal): Money
  ├─ divide(decimal): Money
  ├─ isGreaterThan(Money): bool
  ├─ isZero(): bool
  └─ zero(): Money
```

### Percent

```
Percent
  ├─ value: decimal (8,4)   // 0.1520 = 15.20%
  ├─ toString(): string      // "15.20%"
  ├─ of(Money): Money
  └─ fromDifference(Money, Money): Percent
```

### PaymentStatus

```
PaymentStatus (Enum)
  ├─ pending
  ├─ paid
  ├─ overdue
  └─ cancelled
```

### PaymentMethod

```
PaymentMethod (Enum)
  ├─ pix
  ├─ bank_transfer
  ├─ cash
  └─ credit
```

## 4.4 Domain Services — Financial

```php
interface CashFlowCalculator
{
    public function getBalance(FarmId $farmId, DateRange $period): Money;
    public function getProjection(FarmId $farmId, int $daysAhead): CashFlowProjection;
}

interface ProfitCalculator
{
    public function calculateForLot(LotId $lotId): ProfitResult;
    public function calculatePerAnimal(LotId $lotId): array;   // AnimalId => ProfitResult
    public function calculatePerArroba(LotId $lotId): Money;
}
```

---

# 5. Domínio Commercial (Core)

## 5.1 Agregado: Purchase

```
Purchase (Aggregate Root)
├── id: PurchaseId
├── supplierId: SupplierId
├── farmId: FarmId
├── purchaseDate: Date
├── totalAmount: Money (VO)
├── freightCost: Money (VO)
├── status: PurchaseStatus (VO)
├── documentNumber: string?
└── items: PurchaseItem[] (1..*)

PurchaseItem (Entity)
├── id: PurchaseItemId
├── description: string
├── quantity: int
├── unitPrice: Money (VO)
├── totalPrice: Money (VO)
└── category: PurchaseCategory (VO)
```

## 5.2 Agregado: Sale

```
Sale (Aggregate Root)
├── id: SaleId
├── lotId: LotId
├── customerId: CustomerId
├── farmId: FarmId
├── saleDate: Date
├── quantity: int
├── totalWeightKg: decimal
├── totalWeightArroba: decimal
├── pricePerArroba: Money (VO)
├── grossAmount: Money (VO)
├── discounts: Money (VO)
├── bonuses: Money (VO)
├── commissions: Money (VO)
├── taxes: Money (VO)
├── netAmount: Money (VO)
├── profitLoss: Money (VO)?
├── status: SaleStatus (VO)
├── documentNumber: string?
└── items: SaleItem[] (1..*)

SaleItem (Entity)
├── id: SaleItemId
├── animalId: AnimalId
├── weightKg: decimal
├── weightArroba: decimal
└── priceAmount: Money (VO)
```

## 5.3 Entidades Independentes

### Supplier

```
Supplier (Entity)
├── id: SupplierId
├── name: string
├── document: string?
├── email: string?
├── phone: string?
├── contactName: string?
├── address: Address (VO)?
├── category: SupplierCategory (VO)
└── isActive: bool
```

### Customer

```
Customer (Entity)
├── id: CustomerId
├── name: string
├── document: string?
├── email: string?
├── phone: string?
├── contactName: string?
├── address: Address (VO)?
├── customerType: CustomerType (VO)   // slaughterhouse, broker, other
└── isActive: bool
```

---

# 6. Domínio Administration (Generic)

## 6.1 Entidades

### Company

```
Company (Entity)
├── id: CompanyId
├── name: string
├── tradingName: string?
├── document: string?           // CNPJ/CPF
├── email: string?
├── phone: string?
├── logoUrl: string?
├── address: Address (VO)?
└── settings: Settings (VO)
```

### Farm

```
Farm (Entity)
├── id: FarmId
├── companyId: CompanyId
├── name: string
├── code: string?
├── totalAreaHa: decimal?
├── usableAreaHa: decimal?
├── capacity: int?
├── address: Address (VO)?
├── coordinates: Coordinates (VO)?
├── status: FarmStatus (VO)     // active, inactive, leased
└── settings: Settings (VO)
```

---

# 7. Domínio Analytics (Supporting)

## 7.1 Modelo de Leitura

O domínio Analytics trabalha com **read models** — projeções desnormalizadas otimizadas para consulta.

### Indicator (Read Model)

```
Indicator
├── id: IndicatorId
├── lotId: LotId
├── farmId: FarmId
├── periodStart: Date
├── periodEnd: Date
├── roiPercent: Percent
├── grossMarginPercent: Percent
├── netMarginPercent: Percent
├── profitPerHead: Money
├── profitPerArroba: Money
├── gmdKg: decimal
├── costPerDay: Money
├── costPerKgGained: Money
├── feedConversion: decimal?
├── capitalInvested: Money
├── totalCosts: Money
├── totalRevenues: Money
└── netResult: Money
```

### IndicatorCalculator (Domain Service)

```php
interface IndicatorCalculator
{
    public function calculateForLot(LotId $lotId, DateRange $period): Indicator;
    public function calculateForFarm(FarmId $farmId, DateRange $period): Indicator;
    public function refreshOnEvent(DomainEvent $event): void;
}
```

---

# 8. Domínio AI (Supporting)

## 8.1 Entidades

### Recommendation

```
Recommendation (Entity)
├── id: RecommendationId
├── lotId: LotId?
├── type: RecommendationType (VO)   // sell, hold, buy, cost_reduction
├── title: string
├── description: string
├── confidence: float (0-1)
├── impactEstimate: Money?
├── isDismissed: bool
└── dismissedBy: UserId?
```

### Alert

```
Alert (Entity)
├── id: AlertId
├── lotId: LotId?
├── type: AlertType (VO)           // gmd_drop, cost_spike, sell_window
├── severity: Severity (VO)        // info, warning, critical
├── title: string
├── message: string
├── isActive: bool
└── resolvedAt: DateTime?
```

### Simulation

```
Simulation (Entity)
├── id: SimulationId
├── userId: UserId
├── lotId: LotId?
├── name: string?
├── scenarioType: ScenarioType (VO)
├── inputParams: JSON
└── result: JSON
```

---

# 9. Domínios de Suporte

## 9.1 Identity

### User (Entity)

```
User
├── id: UserId
├── name: string
├── email: string
├── phone: string?
├── avatarUrl: string?
├── role: Role (VO)
├── permissions: Permission[]
├── isActive: bool
└── settings: Settings (VO)

Role (VO) — Enum:
├── tenant_admin
├── manager
├── operator
└── viewer

Permission (VO) — String Enum:
├── lots.create, lots.read, lots.update, lots.delete
├── animals.create, animals.read, animals.update
├── costs.*, revenues.*
├── sales.*, purchases.*
├── reports.*, indicators.read
└── users.create, users.read, users.update
```

## 9.2 Notification

### Notification (Entity)

```
Notification
├── id: NotificationId
├── userId: UserId
├── type: NotificationType (VO)
├── title: string
├── body: string
├── channel: Channel (VO)          // in_app, email, push
├── entityType: string?
├── entityId: UUID?
├── actionUrl: string?
├── isRead: bool
├── readAt: DateTime?
└── sentAt: DateTime?
```

## 9.3 Assets

### Document (Entity)

```
Document
├── id: DocumentId
├── entityType: string
├── entityId: UUID
├── name: string
├── filePath: string
├── fileType: string
├── fileSize: int?
├── mimeType: string?
└── tags: string[]
```

---

# 10. Value Objects Compartilhados (Kernel)

### Address

```
Address
├── street: string?
├── number: string?
├── complement: string?
├── neighborhood: string?
├── city: string?
├── state: string?
├── zip: string?
└── country: string ("BR")
```

### DateRange

```
DateRange
├── start: Date
├── end: Date
├── contains(Date): bool
├── overlaps(DateRange): bool
└── durationInDays(): int
```

### Coordinates

```
Coordinates
├── lat: decimal
├── lng: decimal
└── distanceTo(Coordinates): decimal  // km
```

### Settings

```
Settings (Generic JSON Value Object)
├── get(string $key, mixed $default): mixed
├── set(string $key, mixed $value): Settings
└── has(string $key): bool
```

---

# 11. Diagrama de Agregados — Relacionamentos

```
┌──────────────┐         ┌──────────────┐
│   Company    │ 1──────*│    Farm      │
└──────────────┘         └──────┬───────┘
                                │
                     ┌──────────┼──────────┐
                     │ 1        │ 1        │ *
                     ▼          ▼          ▼
              ┌──────────┐ ┌──────────┐ ┌──────────┐
              │   Lot    │ │   Cost   │ │ Revenue  │
              │  (Root)  │ │  (Root)  │ │  (Root)  │
              └────┬─────┘ └──────────┘ └──────────┘
                   │ 1
                   │ *
                   ▼
              ┌──────────┐
              │  Animal  │
              └────┬─────┘
                   │ *
         ┌─────────┼─────────┐
         ▼         ▼         ▼
   ┌──────────┐ ┌──────────┐ ┌──────────┐
   │ Weight   │ │ Health   │ │Mortality │
   │ Record   │ │ Record   │ │ Record   │
   └──────────┘ └──────────┘ └──────────┘
```

**Regras de referência entre agregados:**
- `Cost` referencia `Lot` por `LotId` (não por objeto)
- `Animal` pertence a `Lot` (entidade filha, não agregado separado)
- `Sale` referencia `Lot` e `Customer` por ID
- `Purchase` referencia `Supplier` por ID

---

# 12. Resumo de Agregados e Repositórios

| Agregado | Raiz | Repositório | Filhos |
|---|---|---|---|
| Lot | Lot | `LotRepository` | Animal, WeightRecord, HealthRecord, MortalityRecord |
| Cost | Cost | `CostRepository` | — |
| Revenue | Revenue | `RevenueRepository` | — |
| Purchase | Purchase | `PurchaseRepository` | PurchaseItem |
| Sale | Sale | `SaleRepository` | SaleItem |
| Company | Company | `CompanyRepository` | — |
| Farm | Farm | `FarmRepository` | — |
| Supplier | Supplier | `SupplierRepository` | — |
| Customer | Customer | `CustomerRepository` | — |

---

# Referências

| Documento | Conteúdo |
|---|---|
| `10-arquitetura.md` | Bounded Contexts, Context Mapping |
| `11-database.md` | Schema físico |
| `09-product-requirements-document.md` | Requisitos funcionais |

---

**Versão:** 1.0.0

**Status:** Draft

**Última atualização:** Julho/2026
