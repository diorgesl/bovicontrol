# Documento de Módulos do Sistema

**Documento:** 14-modulos.md

**Versão:** 1.0.0

**Status:** Draft

**Sprint:** 0 — Product Discovery

**Autor:** Diorges Rocha + Claude

**Data:** Julho/2026

---

# 1. Objetivo

Este documento descreve os módulos funcionais do BoviControl conforme definidos no PRD (`09-product-requirements-document.md`), detalhando responsabilidades, submódulos, APIs associadas e dependências entre módulos.

Cada módulo representa um agrupamento funcional coeso que será entregue como uma unidade vertical completa (backend + frontend + testes).

---

# 2. Visão Geral dos Módulos

```
┌─────────────────────────────────────────────────────────────┐
│                      BoviControl                             │
│                                                              │
│  ┌──────────┐ ┌──────────────┐ ┌──────────┐               │
│  │ M1       │ │ M2           │ │ M3       │               │
│  │ Identity │ │Administration│ │Livestock │               │
│  └────┬─────┘ └──────┬───────┘ └────┬─────┘               │
│       │              │              │                       │
│  ┌────┴─────┐ ┌──────┴───────┐ ┌───┴──────┐               │
│  │ M4       │ │ M5           │ │ M6       │               │
│  │Financial │ │ Commercial   │ │Analytics │               │
│  └──────────┘ └──────────────┘ └──────────┘               │
│                                                              │
│  ┌──────────┐                                               │
│  │ M7       │                                               │
│  │   AI     │                                               │
│  └──────────┘                                               │
└─────────────────────────────────────────────────────────────┘
```

| # | Módulo | Domínio DDD | Prioridade | Ordem |
|---|---|---|---|---|
| M1 | Identity | Identity | P0 | 1º |
| M2 | Administration | Administration | P0 | 2º |
| M3 | Livestock | Livestock | P0 | 3º |
| M4 | Financial | Financial | P0 | 4º |
| M5 | Commercial | Commercial | P1 | 5º |
| M6 | Analytics | Analytics | P1 | 6º |
| M7 | AI | AI | P2 | 7º |

---

# 3. Módulo 1 — Identity

## 3.1 Responsabilidades

- Autenticação de usuários (login, logout, refresh token)
- Recuperação de senha
- Gestão de usuários no tenant (CRUD, convites)
- Perfis e permissões (RBAC)
- MFA (futuro)

## 3.2 Submódulos

| Submódulo | Descrição | APIs |
|---|---|---|
| Auth | Login, refresh, logout, forgot/reset password | `POST /auth/*` |
| Users | CRUD de usuários, convites | `GET/POST/PUT/DELETE /users` |
| Roles | Definição de perfis e permissões | Interno (config) |
| Invitations | Envio e gerenciamento de convites | `POST /invitations` |

## 3.3 Dependências

- **Depende de:** Nenhum (módulo fundação)
- **É dependência de:** Todos os módulos (autenticação)

## 3.4 Eventos Emitidos

| Evento | Quando |
|---|---|
| `UserCreated` | Novo usuário cadastrado |
| `UserInvited` | Convite enviado |
| `UserRoleChanged` | Perfil alterado |

---

# 4. Módulo 2 — Administration

## 4.1 Responsabilidades

- Cadastro e gestão de empresas
- Cadastro e gestão de fazendas
- Configurações globais do tenant
- Metadados e endereços

## 4.2 Submódulos

| Submódulo | Descrição | APIs |
|---|---|---|
| Companies | CRUD de empresas, dados fiscais | `GET/POST/PUT/DELETE /companies` |
| Farms | CRUD de fazendas, capacidade, coordenadas | `GET/POST/PUT/DELETE /farms` |
| Settings | Configurações por tenant | `GET/PUT /settings` |

## 4.3 Dependências

- **Depende de:** M1 (Identity — autenticação e autorização)
- **É dependência de:** M3 (Livestock), M4 (Financial), M5 (Commercial) — todos precisam de `company_id` e `farm_id`

## 4.4 Eventos Emitidos

| Evento | Quando |
|---|---|
| `CompanyCreated` | Empresa cadastrada |
| `FarmCreated` | Fazenda cadastrada |
| `FarmStatusChanged` | Fazenda ativada/desativada |

---

# 5. Módulo 3 — Livestock

## 5.1 Responsabilidades

O módulo central do sistema. Gerencia todo o ciclo de vida do animal no confinamento:

- Gestão de lotes (criação, acompanhamento, encerramento)
- Cadastro de animais (individual e em lote)
- Registro de pesagens (individual e em lote)
- Registros sanitários (vacinas, medicamentos, procedimentos)
- Registro de mortalidade
- Movimentações entre lotes e fazendas
- Cálculo automático de GMD, projeção de peso

## 5.2 Submódulos

| Submódulo | Descrição | APIs |
|---|---|---|
| Lots | CRUD de lotes, encerramento | `GET/POST/PUT/DELETE /lots`, `POST /lots/{id}/close` |
| Animals | CRUD de animais, criação em lote | `GET/POST/PUT/DELETE /animals`, `POST /animals/bulk` |
| Weights | Pesagens individuais e em lote | `GET/POST /animals/{id}/weights`, `POST /weights/bulk` |
| Health | Registros sanitários | `GET/POST /health-records`, `POST /health-records/bulk` |
| Mortality | Registro de mortes | `POST /mortality-records` |
| Movements | Transferências entre lotes/fazendas | `POST /movements` |
| Indicators | GMD, projeções (interno) | Interno (domain services) |

## 5.3 Dependências

- **Depende de:** M1 (Identity), M2 (Administration — farms)
- **É dependência de:** M4 (Financial — dados para custos/receitas), M5 (Commercial — dados para vendas), M6 (Analytics — fonte primária), M7 (AI — dados para recomendações)

## 5.4 Eventos Emitidos

| Evento | Quando |
|---|---|
| `LotCreated` | Lote criado |
| `LotClosed` | Lote encerrado |
| `AnimalPurchased` | Animal comprado/adicionado |
| `AnimalSold` | Animal vendido |
| `AnimalWeighed` | Animal pesado |
| `AnimalMoved` | Animal transferido |
| `AnimalDied` | Animal morreu |

---

# 6. Módulo 4 — Financial

## 6.1 Responsabilidades

- Gestão de categorias financeiras
- Registro de custos (despesas operacionais)
- Registro de receitas
- Fluxo de caixa (realizado e projetado)
- Contas a pagar e contas a receber
- Centro de custo automático por lote

## 6.2 Submódulos

| Submódulo | Descrição | APIs |
|---|---|---|
| Categories | Categorias de custo e receita | `GET/POST /categories` |
| Costs | CRUD de despesas, pagamento | `GET/POST/PUT /costs`, `POST /costs/{id}/pay` |
| Revenues | CRUD de receitas, recebimento | `GET/POST/PUT /revenues` |
| CashFlow | Fluxo de caixa consolidado | `GET /cash-flow` |
| AccountsPayable | Contas a pagar | `GET /accounts-payable` |
| AccountsReceivable | Contas a receber | `GET /accounts-receivable` |

## 6.3 Dependências

- **Depende de:** M1 (Identity), M2 (Administration), M3 (Livestock — lotId, custos por lote)
- **É dependência de:** M6 (Analytics — dados financeiros), M7 (AI — dados para análise de rentabilidade)

## 6.4 Eventos Emitidos

| Evento | Quando |
|---|---|
| `ExpenseCreated` | Despesa registrada |
| `RevenueCreated` | Receita registrada |
| `PaymentReceived` | Pagamento recebido |
| `PaymentMade` | Pagamento efetuado |
| `CashflowUpdated` | Fluxo de caixa alterado |

---

# 7. Módulo 5 — Commercial

## 7.1 Responsabilidades

- Cadastro de fornecedores
- Cadastro de clientes (frigoríficos)
- Registro de compras (animais, insumos)
- Registro de vendas (lote ou animal individual)
- Cálculo automático de resultado de venda (lucro/prejuízo)

## 7.2 Submódulos

| Submódulo | Descrição | APIs |
|---|---|---|
| Suppliers | CRUD de fornecedores | `GET/POST/PUT/DELETE /suppliers` |
| Customers | CRUD de clientes/frigoríficos | `GET/POST/PUT/DELETE /customers` |
| Purchases | Registro de compras com itens | `GET/POST /purchases`, `GET /purchases/{id}` |
| Sales | Registro de vendas com itens e resultado | `GET/POST /sales`, `GET /sales/{id}` |

## 7.3 Dependências

- **Depende de:** M1 (Identity), M2 (Administration), M3 (Livestock — animais, lotes), M4 (Financial — gera receitas/despesas automaticamente)
- **É dependência de:** M6 (Analytics — dados comerciais), M7 (AI — fornecedores, clientes)

## 7.4 Eventos Emitidos

| Evento | Quando |
|---|---|
| `SupplierCreated` | Fornecedor cadastrado |
| `PurchaseCompleted` | Compra finalizada |
| `SaleCompleted` | Venda finalizada |

---

# 8. Módulo 6 — Analytics

## 8.1 Responsabilidades

- Cálculo e exposição de KPIs
- Dashboards configuráveis por usuário
- Relatórios (geração e download)
- Comparativos entre lotes, fazendas, fornecedores
- Indicadores calculados automaticamente via eventos

## 8.2 Submódulos

| Submódulo | Descrição | APIs |
|---|---|---|
| Dashboard | Widgets configuráveis, layout por usuário | `GET /dashboard`, `GET /dashboard/widgets/{type}` |
| Indicators | KPIs por lote, fazenda, período | `GET /indicators`, `GET /indicators/{lotId}` |
| Reports | Geração e download de relatórios | `GET/POST /reports`, `GET /reports/{id}/download` |
| Comparisons | Comparativos (lotes, fornecedores, períodos) | `GET /comparisons/{type}` |

## 8.3 Dependências

- **Depende de:** M1 (Identity), M3 (Livestock — fonte de dados zootécnicos), M4 (Financial — fonte de dados financeiros), M5 (Commercial — fonte de dados comerciais)
- **É dependência de:** M7 (AI — usa indicadores para recomendações)

## 8.4 Eventos Consumidos

| Evento | Ação |
|---|---|
| `AnimalWeighed` | Recalcula GMD, projeção de peso |
| `ExpenseCreated` | Recalcula custo por kg, margem |
| `SaleCompleted` | Recalcula ROI, lucro por cabeça |
| `LotCreated` | Inicializa indicadores do lote |
| `LotClosed` | Finaliza indicadores do lote |

---

# 9. Módulo 7 — IA (Inteligência Artificial)

## 9.1 Responsabilidades

- Geração de recomendações baseadas em dados
- Sistema de alertas automáticos
- Simulações de cenários (vender agora vs. depois)
- Assistente de consulta (perguntas e respostas)
- Previsões (peso, rentabilidade, fluxo de caixa)

## 9.2 Submódulos

| Submódulo | Descrição | APIs |
|---|---|---|
| Recommendations | Recomendações de venda, compra, redução de custo | `GET /recommendations`, `POST /recommendations/{id}/dismiss` |
| Alerts | Alertas de GMD, custo, janela de venda | `GET /alerts`, `POST /alerts/{id}/resolve` |
| Simulations | Simulações de cenários | `POST /simulations` |
| Assistant (V2) | Chat com IA para consultas | `POST /assistant/ask` (futuro) |

## 9.3 Dependências

- **Depende de:** M1 (Identity), M3 (Livestock), M4 (Financial), M5 (Commercial), M6 (Analytics)
- **É dependência de:** Nenhum (módulo terminal)

## 9.4 Eventos Consumidos

| Evento | Ação |
|---|---|
| `AnimalWeighed` | Reavalia recomendações de venda |
| `ExpenseCreated` | Verifica alertas de custo |
| `LotCreated` | Inicia tracking do lote |
| `SaleCompleted` | Aprende com resultado para futuras recomendações |

---

# 10. Mapa de Dependências entre Módulos

```
M1 (Identity)
 │
 ▼
M2 (Administration)
 │
 ▼
M3 (Livestock) ◄──────────────────────────┐
 │                                        │
 ├──────────────┬──────────────┐          │
 │              │              │          │
 ▼              ▼              ▼          │
M4 (Financial) M5 (Commercial) │          │
 │              │              │          │
 └──────────────┼──────────────┘          │
                │                         │
                ▼                         │
           M6 (Analytics) ────────────────┘
                │        (consome eventos)
                ▼
           M7 (AI)
```

**Ordem de implementação:** M1 → M2 → M3 → M4 + M5 (paralelo) → M6 → M7

---

# 11. Critérios de Conclusão por Módulo

Um módulo é considerado completo quando atende todos os critérios abaixo:

- [ ] Backend: todos os endpoints implementados e testados
- [ ] Frontend: todas as telas implementadas
- [ ] Testes: unitários (domínio), integração (infra), feature (API)
- [ ] Documentação: OpenAPI atualizada
- [ ] Auditoria: todas as mutações registradas
- [ ] Permissões: RBAC implementado para todos os endpoints
- [ ] Logs: estruturados com trace_id
- [ ] Eventos: emitem e consomem conforme especificado

---

# Referências

| Documento | Conteúdo |
|---|---|
| `09-product-requirements-document.md` | Definição dos módulos |
| `10-arquitetura.md` | Bounded Contexts, estrutura de diretórios |
| `12-api.md` | Endpoints por módulo |
| `13-domain-model.md` | Modelo tático de domínio |

---

**Versão:** 1.0.0

**Status:** Draft

**Última atualização:** Julho/2026
