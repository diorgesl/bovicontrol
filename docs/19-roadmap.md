# Documento de Roadmap

**Documento:** 19-roadmap.md

**Versão:** 1.0.0

**Status:** Draft

**Sprint:** 0 — Product Discovery

**Autor:** Diorges Rocha + Claude

**Data:** Julho/2026

---

# 1. Objetivo

Este documento apresenta o roadmap do BoviControl: a linha do tempo de desenvolvimento, organizada em fases (Sprints), com entregáveis, milestones, dependências e critérios de saída para cada etapa.

---

# 2. Visão Geral do Roadmap

```
2026 Q3               2026 Q4              2027 Q1              2027 Q2
Jul  Ago  Set    Out  Nov  Dez    Jan  Fev  Mar    Abr  Mai  Jun
│    │    │      │    │    │      │    │    │      │    │    │
├─S0─┤├──S1──┤├──────S2───────┤├────S3────┤├──────S4──────┤├S5┤
│Disc││ MVP  ││   Backend Core  ││Backend   ││  Frontend +  ││Inf│
│    ││Spec  ││   M1→M2→M3     ││M4→M5→M6 ││  Mobile Beta ││ra │
```

| Sprint | Nome | Duração | Período |
|---|---|---|---|
| **Sprint 0** | Product Discovery | ✅ 2 semanas | Jul/2026 |
| **Sprint 1** | Especificação MVP | 2 semanas | Jul-Ago/2026 |
| **Sprint 2** | Backend Core | 8 semanas | Ago-Out/2026 |
| **Sprint 3** | Backend Complementar | 6 semanas | Out-Nov/2026 |
| **Sprint 4** | Frontend + Mobile | 10 semanas | Nov/2026-Fev/2027 |
| **Sprint 5** | Infraestrutura e QA | 4 semanas | Fev-Mar/2027 |
| **Sprint 6** | Lançamento MVP | 4 semanas | Mar-Abr/2027 |

**Meta de lançamento do MVP: Abril/2027 (~9 meses)**

---

# 3. Sprint 0 — Product Discovery ✅

**Status: CONCLUÍDA**

**Objetivo:** Documentar a visão, o problema, o mercado e os requisitos do produto antes de escrever qualquer código.

**Entregáveis:**

| # | Documento | Status |
|---|---|---|
| 00 | Product Vision | ✅ |
| 01 | Problema | ✅ |
| 02 | Personas | ✅ |
| 03 | Jornada do Cliente | ✅ |
| 04 | Proposta de Valor | ✅ |
| 05 | Concorrentes | ✅ |
| 06 | Modelo de Negócio | ✅ |
| 07 | MVP | ✅ |
| 08 | KPIs do Produto | ✅ |
| 09 | PRD | ✅ |
| 10 | Arquitetura | ✅ |
| 11 | Banco de Dados | ✅ |
| 12 | API | ✅ |
| 13 | Domain Model | ✅ |
| 14 | Módulos | ✅ |
| 15 | User Stories | ✅ |
| 16 | Regras de Negócio | ✅ |
| 17 | Eventos do Sistema | ✅ |
| 18 | Glossário | ✅ |
| 19 | Roadmap | ✅ |

**Critérios de Saída:**
- [x] 20 documentos de discovery concluídos
- [x] Stack tecnológica definida
- [x] Arquitetura documentada
- [x] 50 user stories priorizadas
- [x] 50 regras de negócio catalogadas
- [x] 21 eventos do sistema especificados

---

# 4. Sprint 1 — Especificação MVP Detalhada

**Duração:** 2 semanas (Jul-Ago/2026)

**Objetivo:** Refinar o PRD e as user stories do MVP, produzir protótipos de baixa fidelidade e alinhar o escopo exato da V1 com stakeholders.

**Atividades:**

| Atividade | Responsável |
|---|---|
| Refinar PRD com detalhamento completo de cada RF | Product Owner |
| Criar protótipos de baixa fidelidade (wireframes) | UX/UI |
| Validar fluxos com potenciais usuários | Product Owner + UX |
| Priorizar backlog (P0, P1, P2) | Product Owner |
| Setup do repositório e ambiente de desenvolvimento | DevOps + Backend |
| Configurar CI/CD base | DevOps |

**Milestones:**
- [ ] Protótipos validados com pelo menos 3 pecuaristas
- [ ] Backlog priorizado e estimado
- [ ] Repositório git inicializado com estrutura base
- [ ] CI/CD rodando lint e testes vazios

**Critérios de Saída:**
- [ ] PRD refinado e assinado
- [ ] Wireframes de todas as telas do MVP
- [ ] Ambiente de desenvolvimento funcionando (`docker compose up`)
- [ ] Pipeline CI/CD executando

---

# 5. Sprint 2 — Backend Core

**Duração:** 8 semanas (Ago-Out/2026)

**Objetivo:** Implementar os módulos fundação e o módulo core do sistema: Identity, Administration e Livestock.

**Módulos:**

| Ordem | Módulo | Funcionalidades | US |
|---|---|---|---|
| 1º | **M1 — Identity** | Login, refresh, logout, reset senha, CRUD usuários, convites | US-001 a US-008 |
| 2º | **M2 — Administration** | CRUD empresas, CRUD fazendas, configurações | US-009 a US-012 |
| 3º | **M3 — Livestock** | Lotes, animais, pesagens, sanidade, mortalidade, movimentações | US-013 a US-026 |

**Entregáveis Técnicos:**

| Semana | Entrega |
|---|---|
| 1-3 | M1: Domain + Application + Infrastructure + Tests |
| 3-4 | M2: Domain + Application + Infrastructure + Tests |
| 4-8 | M3: Lotes + Animais (sem 4-5), Pesagens (sem 6-7), Sanidade/Mortalidade (sem 8) |
| Contínuo | Event Bus, Outbox, Audit, Soft Delete, Error Handling |

**Milestones:**
- [ ] Usuário consegue fazer login e receber JWT (Sem 2)
- [ ] Usuário consegue criar fazenda (Sem 4)
- [ ] Usuário consegue criar lote, adicionar animais e registrar pesagem (Sem 7)
- [ ] GMD e indicadores do lote atualizam automaticamente ao registrar pesagem (Sem 7)
- [ ] Todos os eventos (EVT-001 a EVT-007) disparando e sendo processados (Sem 8)

**Critérios de Saída:**
- [ ] 27 user stories P0 de M1+M2+M3 implementadas
- [ ] Cobertura de testes ≥ 80%
- [ ] OpenAPI documentada para todos os endpoints
- [ ] PHPStan level 9 passando
- [ ] Todos os eventos com handlers implementados

---

# 6. Sprint 3 — Backend Complementar

**Duração:** 6 semanas (Out-Nov/2026)

**Objetivo:** Implementar os módulos financeiro, comercial e analytics.

**Módulos:**

| Ordem | Módulo | Funcionalidades | US |
|---|---|---|---|
| 4º | **M4 — Financial** | Categorias, custos, receitas, fluxo de caixa, contas | US-027 a US-036 |
| 5º | **M5 — Commercial** | Fornecedores, clientes, compras, vendas | US-037 a US-041 |
| 6º | **M6 — Analytics** | Dashboard, indicadores, relatórios | US-042 a US-046 |

**Entregáveis Técnicos:**

| Semana | Entrega |
|---|---|
| 1-3 | M4: Custos + Receitas (sem 1-2), Fluxo de Caixa + Contas (sem 3) |
| 3-5 | M5: Fornecedores + Clientes (sem 4), Compras + Vendas (sem 5) |
| 5-6 | M6: Dashboard + Indicadores (sem 5-6), Relatórios (sem 6) |

**Milestones:**
- [ ] Usuário consegue registrar custo e ver atualização no lote (Sem 1)
- [ ] Usuário consegue registrar venda e ver resultado financeiro automático (Sem 5)
- [ ] Dashboard mostra KPIs em tempo real (Sem 6)
- [ ] Relatório financeiro em PDF gerado com sucesso (Sem 6)

**Critérios de Saída:**
- [ ] 14 user stories P0+P1 de M4+M5+M6 implementadas
- [ ] Cálculo automático de ROI, margens, lucro por cabeça/@ funcionando
- [ ] Scheduler de vencimento de contas funcionando
- [ ] Venda gera receita automaticamente (integração M5→M4)
- [ ] Cobertura de testes ≥ 80%

---

# 7. Sprint 4 — Frontend + Mobile Beta

**Duração:** 10 semanas (Nov/2026-Fev/2027)

**Objetivo:** Implementar o frontend web completo e a versão beta do aplicativo mobile.

**Entregáveis:**

| Semana | Entrega |
|---|---|
| 1-2 | Setup: tema, componentes base (Shadcn/UI), layout, rotas, TanStack Query |
| 2-4 | M1+M2: Login, cadastro, convites, empresas, fazendas |
| 4-7 | M3: Lotes (lista, detalhe, criação), Animais (lista, cadastro, bulk), Pesagens |
| 7-9 | M4+M5: Custos, receitas, fluxo de caixa, vendas |
| 9-10 | M6: Dashboard com widgets, indicadores |
| 5-10 | Mobile: App React Native (paralelo a partir da Sem 5) |

**Mobile:**

| Semana | Entrega |
|---|---|
| 5-6 | Setup Expo, autenticação, navegação |
| 6-8 | Lista de lotes e animais, visualização de indicadores |
| 8-10 | Registro de pesagem offline, fila de sincronização |

**Milestones:**
- [ ] Login funcional no frontend web (Sem 3)
- [ ] Tela de lote completa com todos os indicadores (Sem 7)
- [ ] Registro de pesagem com atualização em tempo real (WebSocket) (Sem 7)
- [ ] Dashboard funcional com widgets (Sem 9)
- [ ] App mobile com login e visualização offline (Sem 10)

**Critérios de Saída:**
- [ ] Todas as telas do MVP implementadas (web)
- [ ] Testes E2E com Playwright para fluxos críticos
- [ ] App mobile beta: login, lotes, animais, pesagem offline
- [ ] Lighthouse score ≥ 90 (Performance, Accessibility)

---

# 8. Sprint 5 — Infraestrutura e QA

**Duração:** 4 semanas (Fev-Mar/2027)

**Objetivo:** Preparar infraestrutura de produção, executar bateria completa de QA e testes de carga.

**Atividades:**

| Atividade | Responsável |
|---|---|
| Configurar ambiente de staging e produção | DevOps |
| Backup automático e disaster recovery | DevOps |
| Monitoramento e alertas (Prometheus + Grafana) | DevOps |
| Testes de carga (k6/Artillery) — 50 tenants simultâneos | QA + DevOps |
| Testes de regressão completos | QA |
| Testes de usabilidade com usuários beta | UX + PO |
| Correções de bugs P0 e P1 | Backend + Frontend |
| Documentação de deploy e operações | DevOps |

**Milestones:**
- [ ] Ambiente de produção provisionado
- [ ] Backup automático funcionando
- [ ] Testes de carga: API suporta 100 req/s com P95 < 500ms
- [ ] Zero bugs P0 abertos
- [ ] NPS do teste de usabilidade ≥ 50

**Critérios de Saída:**
- [ ] Infraestrutura de produção validada
- [ ] Plano de disaster recovery documentado e testado
- [ ] Relatório de QA aprovado
- [ ] Zero bugs críticos (P0)

---

# 9. Sprint 6 — Lançamento MVP

**Duração:** 4 semanas (Mar-Abr/2027)

**Objetivo:** Lançar o MVP para os primeiros clientes pagantes e iniciar a operação comercial.

**Atividades:**

| Atividade | Responsável |
|---|---|
| Onboarding dos 10 primeiros clientes | Produto + CS |
| Configuração de tenants e dados iniciais | CS |
| Treinamento dos usuários | CS |
| Monitoramento intensivo (war room) | Engenharia |
| Hotfixes e ajustes rápidos | Engenharia |
| Coleta de feedback | Produto |
| Configuração de cobrança (Stripe) | DevOps + Produto |

**Milestones:**
- [ ] 10 clientes pagantes onboarded
- [ ] 0 incidentes críticos na primeira semana
- [ ] NPS ≥ 60
- [ ] Uso semanal ≥ 80%

**Critérios de Sucesso do MVP:**
- [ ] 10 clientes pagantes
- [ ] Churn < 5% no primeiro mês
- [ ] NPS ≥ 60
- [ ] Uso semanal ≥ 80%
- [ ] ≥ 90% dos lotes com informações completas

---

# 10. Pós-MVP — Versão 1.1

**Período:** Mai-Jun/2027

| Feature | Descrição | Prioridade |
|---|---|---|
| App Mobile Completo | Todas as funcionalidades do MVP no mobile | P0 |
| M7 — IA (V1) | Recomendações de venda, alertas automáticos | P1 |
| Dashboard Avançado | Widgets customizáveis, comparativos | P1 |
| Exportação Excel | Download de dados em .xlsx | P1 |
| MFA | Autenticação de dois fatores | P2 |
| Notificações Push | Push notifications no mobile | P2 |

---

# 11. Versão 1.2

**Período:** Jul-Ago/2027

| Feature | Descrição |
|---|---|
| Integração Bancária | Conciliação automática via Open Finance |
| OCR | Leitura de notas fiscais por foto |
| Importação de Notas | XML de NF-e |
| Gestão de Estoque | Insumos, medicamentos, ração |

---

# 12. Versão 2.0

**Período:** 2028+

| Feature | Descrição |
|---|---|
| CQRS | Separação leitura/escrita, read models materializadas |
| Marketplace | Compra e venda de animais na plataforma |
| IoT | Integração com balanças e RFID em tempo real |
| BI Avançado | Análises preditivas, ML para preços |
| API Pública | Para parceiros e integrações de terceiros |

---

# 13. Equipe Estimada

| Papel | Sprint 0-1 | Sprint 2-3 | Sprint 4-5 | Sprint 6 |
|---|---|---|---|---|
| Product Owner | 1 | 1 | 1 | 1 |
| UX/UI Designer | 1 | 0.5 | 1 | 0.5 |
| Backend Developer | — | 2 | 2 | 2 |
| Frontend Developer | — | — | 2 | 1 |
| Mobile Developer | — | — | 1 | 1 |
| QA | — | 0.5 | 1 | 1 |
| DevOps | 0.5 | 0.5 | 1 | 1 |
| Customer Success | — | — | — | 1 |

---

# 14. Riscos e Mitigações

| Risco | Probabilidade | Impacto | Mitigação |
|---|---|---|---|
| Escopo MVP maior que o esperado | Média | Alto | Priorização rigorosa (P0 primeiro, P1 só se P0 concluído) |
| Complexidade multi-tenant | Média | Alto | Investir em automação de provisioning de tenants desde a Sprint 2 |
| Offline-first no mobile | Alta | Médio | Prova de conceito na Sprint 4 antes de implementação completa |
| Disponibilidade de pecuaristas para testes | Alta | Médio | Recrutar grupo beta antecipadamente (Sprint 1) |
| Integração com sistemas externos (Stripe, e-mail) | Baixa | Baixo | Usar serviços maduros com SDKs estáveis |

---

# 15. Linha do Tempo Visual

```
2026                        2027
Q3          Q4          Q1          Q2
│  Jul  Ago  │  Out  Nov  │  Jan  Fev  │  Abr  Mai  │
│            │            │            │            │
├─S0─┤├─S1──┤├──S2────────┤├──S3──────┤├─S4─────────┤├S5┤├S6┤
│Disc││Espc ││Backend Core ││Backend   ││Frontend+Mobile││Inf││Lç│
│ ✅ ││     ││M1 M2   M3  ││M4 M5  M6 ││Web    Mobile  ││QA ││MVP│
│            │            │            │            │
│            │            │            │            ├─1.1─┤
│            │            │            │            │IA,Mobile│
│            │            │            │            │ Full   │
└────────────┴────────────┴────────────┴────────────┴────────┘
```

---

# Referências

| Documento | Conteúdo |
|---|---|
| `07-mvp.md` | Escopo do MVP |
| `09-product-requirements-document.md` | Requisitos completos |
| `15-user-stories.md` | User stories priorizadas |
| `14-modulos.md` | Módulos e dependências |

---

**Versão:** 1.0.0

**Status:** Draft

**Última atualização:** Julho/2026
