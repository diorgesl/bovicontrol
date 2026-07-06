# Glossário

**Documento:** 18-glossario.md

**Versão:** 1.0.0

**Status:** Draft

**Sprint:** 0 — Product Discovery

**Autor:** Diorges Rocha + Claude

**Data:** Julho/2026

---

# 1. Objetivo

Este glossário define os termos de negócio e técnicos utilizados no BoviControl. Serve como referência única para alinhar a comunicação entre produto, engenharia, UX e stakeholders.

---

# 2. Termos de Negócio

## A

### @ (Arroba)
Unidade de peso padrão na pecuária brasileira. **1 @ = 15 kg.** Toda pesagem no sistema é registrada em kg e convertida automaticamente para arrobas.

### Animal
Indivíduo bovino cadastrado no sistema. Cada animal pertence a um lote e possui identificação única (brinco). Entidade filha do agregado Lote.

---

## B

### Brinco
Identificação visual do animal, geralmente numerada, afixada na orelha. Deve ser único dentro do lote. Sinônimo: `tag`.

---

## C

### Centro de Custo
Unidade de agrupamento financeiro. No BoviControl, cada lote é automaticamente um centro de custo, recebendo todos os custos e receitas a ele vinculados.

### Ciclo
Período entre a formação do lote (compra) e sua venda total. Inclui as fases de recria e engorda. Sinônimo: ciclo de engorda.

### Cliente
Comprador dos animais, tipicamente um frigorífico. Cadastrado no módulo Commercial. Sinônimo: comprador, frigorífico.

### Confinamento
Sistema intensivo de engorda onde os animais são mantidos em área restrita (curral) com alimentação controlada. Um dos públicos-alvo principais.

### Conversão Alimentar
Relação entre a quantidade de alimento consumido e o ganho de peso. **Fórmula: kg de alimento / kg de ganho de peso.** Funcionalidade prevista para V2.

### Custo Operacional
Toda despesa vinculada à operação do lote: frete, medicamentos, ração, pastagem, mão de obra, combustível, impostos, etc.

---

## D

### Dias em Engorda
Quantidade de dias desde a data de início do lote (ou data de entrada do animal) até a data atual. Usado como denominador em vários indicadores.

---

## E

### Engorda
Fase final do ciclo pecuário, onde o animal ganha peso até atingir o ponto ideal de abate. Foco principal do BoviControl.

---

## F

### Fazenda
Unidade física de produção. Uma empresa pode ter múltiplas fazendas. Cada fazenda contém lotes e animais.

### Fornecedor
Pessoa ou empresa que fornece animais, insumos ou serviços para a operação pecuária.

### Frigorífico
Estabelecimento que compra os animais para abate. Principal tipo de cliente no sistema.

---

## G

### GMD (Ganho Médio Diário)
Indicador zootécnico que mede quantos quilos o animal ganha por dia. **Fórmula: (peso_final - peso_inicial) / dias_entre_pesagens.** Expresso em kg/dia. Um dos KPIs mais importantes do sistema.

---

## I

### Indicador
Métrica calculada automaticamente pelo sistema a partir dos dados cadastrados. Pode ser zootécnico (GMD, peso) ou financeiro (ROI, margem).

### Invernista
Produtor que compra animais magros e os engorda em pastagem de inverno. Subtipo de pecuarista.

---

## L

### Lote
**Entidade principal do BoviControl.** Grupo de animais tratados como uma unidade de negócio. Cada lote possui patrimônio, custos, receitas, indicadores e histórico próprios. Agregado raiz no domínio Livestock.

---

## M

### Margem Bruta
Percentual da receita que excede o custo de aquisição dos animais. **Fórmula: ((receitas - custo_aquisicao) / receitas) × 100.**

### Margem Líquida
Percentual da receita após dedução de todos os custos. **Fórmula: ((receitas - custos_totais) / receitas) × 100.**

### MVP (Minimum Viable Product)
Versão inicial do produto com as funcionalidades mínimas necessárias para resolver o problema do cliente. Escopo definido em `07-mvp.md`.

---

## P

### Pecuarista
Produtor rural que cria bovinos de corte. Público-alvo primário do BoviControl. Sinônimo: produtor, fazendeiro.

### Pesagem
Registro do peso de um animal em uma data específica. Pode ser individual ou em lote. Dispara o evento `AnimalWeighed` e atualiza indicadores automaticamente.

### PRD (Product Requirements Document)
Documento mestre com todos os requisitos do produto. `09-product-requirements-document.md`.

---

## R

### Recria
Fase intermediária entre o desmame e a engorda. O animal ganha estrutura óssea e muscular.

### Recriador
Produtor especializado na fase de recria.

### RFID (Radio-Frequency Identification)
Tecnologia de identificação por rádio frequência. Permite leitura automática do brinco eletrônico sem contato visual. Opcional no cadastro do animal.

### ROI (Return on Investment)
Indicador financeiro que mede o retorno percentual sobre o capital investido. **Fórmula: ((receitas - custos) / capital_investido) × 100.** Principal KPI financeiro do sistema.

---

## S

### SaaS (Software as a Service)
Modelo de negócio do BoviControl: software hospedado na nuvem, acessado via navegador ou aplicativo, com cobrança recorrente (assinatura).

---

## T

### Tenant
Empresa ou organização que utiliza o sistema. Cada tenant possui banco de dados isolado, usuários próprios e configurações independentes. Sinônimo: empresa, organização.

---

# 3. Termos Técnicos

## A

### Aggregate (Agregado)
Padrão tático do DDD. Cluster de entidades e value objects tratados como uma unidade coesa, com uma raiz que garante todos os invariantes. Ex: `Lot` é a raiz do agregado que contém `Animal`.

### Aggregate Root (Raiz do Agregado)
Entidade que serve como porta de entrada única para o agregado. Referências externas apontam apenas para a raiz.

### Anti-Corruption Layer (ACL)
Camada de tradução entre dois Bounded Contexts com modelos diferentes. Evita que conceitos de um domínio vazem para outro.

### API First
Princípio onde a API é projetada e especificada antes da implementação. A API é o contrato primário entre frontend e backend.

---

## B

### Bounded Context
Padrão estratégico do DDD. Fronteira explícita dentro da qual um modelo de domínio se aplica. Cada contexto tem sua própria linguagem ubíqua. Ex: `Livestock`, `Financial`, `Commercial`.

---

## C

### C4 Model
Framework de diagramação arquitetural em 4 níveis: Contexto, Container, Componente e Código. Usado em `10-arquitetura.md`.

### Clean Architecture
Padrão arquitetural com camadas concêntricas e regra de dependência apontando para dentro. A camada de domínio não depende de frameworks ou infraestrutura.

### Context Mapping
Técnica do DDD para mapear relacionamentos entre Bounded Contexts: Partnership, Customer/Supplier, Conformist, Anti-Corruption Layer, Shared Kernel.

### CQRS (Command Query Responsibility Segregation)
Padrão que separa operações de leitura (query) e escrita (command) em modelos diferentes. Postergado para V2 no BoviControl.

### Cursor-based Pagination
Paginação usando cursor (geralmente um ID) em vez de offset numérico. Mais eficiente para grandes datasets e evita problemas de inserção durante paginação.

---

## D

### Database-per-Tenant
Estratégia multi-tenant onde cada empresa recebe um banco de dados PostgreSQL dedicado. Isolamento máximo de dados.

### Dead Letter Queue (DLQ)
Fila para onde são movidos eventos que falharam após todas as tentativas de retry. Permite inspeção e reprocessamento manual.

### Domain Event
Fato de negócio que já aconteceu no passado. Usado para comunicação assíncrona entre domínios. Nome sempre no passado: `AnimalWeighed`, `LotClosed`.

---

## E

### Entity (Entidade)
Objeto de domínio definido por sua identidade contínua (ID), não por seus atributos. Ex: `Animal`, `Lot`, `User`.

### Event Bus
Infraestrutura que transporta eventos dos produtores para os consumidores. No BoviControl, implementado com Laravel Events + Redis Pub/Sub.

### Event Sourcing
Padrão onde o estado atual é derivado da sequência completa de eventos, em vez de armazenar apenas o estado atual. Postergado para V4.

---

## F

### Feature Flag
Mecanismo que permite ativar/desativar funcionalidades em tempo de execução, por tenant ou usuário, sem deploy. Usado para lançamentos graduais e testes A/B.

---

## I

### Idempotência
Propriedade onde uma operação pode ser executada múltiplas vezes sem alterar o resultado após a primeira execução. Essencial para handlers de eventos (at-least-once delivery).

---

## J

### JWT (JSON Web Token)
Token de autenticação stateless usado na API. Contém claims do usuário (id, tenant, role) e expira em 15 minutos (access) ou 30 dias (refresh).

---

## M

### Modular Monolith
Estrutura onde todo o código reside em um único deploy, mas é organizado em módulos independentes por domínio. Abordagem da V1 do BoviControl.

---

## O

### Observabilidade
Capacidade de entender o estado interno do sistema a partir de logs, métricas e traces. Três pilares implementados: logs estruturados, métricas Prometheus, tracing com trace_id.

### OpenAPI
Especificação padronizada para documentação de APIs REST. O BoviControl usa OpenAPI 3.1 com geração automática via Scramble.

### Outbox Pattern
Padrão onde eventos são escritos em uma tabela de banco de dados na mesma transação da mutação, garantindo atomicidade. Um worker lê a outbox e publica os eventos na fila.

---

## P

### PITR (Point-in-Time Recovery)
Recuperação de banco de dados para um ponto específico no tempo, usando WAL (Write-Ahead Log) archives. Permite restore com precisão de segundos.

---

## R

### RBAC (Role-Based Access Control)
Modelo de autorização baseado em perfis (roles) e permissões. Perfis: tenant_admin, manager, operator, viewer.

### Read Model
Modelo de dados otimizado exclusivamente para consultas, geralmente desnormalizado. Usado no domínio Analytics para dashboards e relatórios.

### Repository (Repositório)
Padrão que abstrai a persistência de agregados. Interface definida no domínio, implementação na infraestrutura.

---

## S

### Shared Kernel
Parte do modelo de domínio compartilhada entre dois ou mais Bounded Contexts. No BoviControl: `TenantId`, `UserId`, `Money`, `Weight`, `DateRange`.

### Soft Delete
Técnica onde registros não são fisicamente removidos do banco, apenas marcados com `deleted_at`. Todas as queries padrão filtram registros não deletados.

---

## T

### TDD (Test Driven Development)
Prática onde o teste é escrito antes do código de produção. Ciclo: Red (teste falha) → Green (implementação mínima) → Refactor.

### Tenant
Ver seção de Termos de Negócio.

### Transactional Outbox
Ver Outbox Pattern.

---

## V

### Value Object (VO)
Objeto de domínio definido por seus atributos, sem identidade própria. Imutável. Ex: `Money`, `Weight`, `DateRange`, `Address`.

---

# 4. Siglas e Abreviações

| Sigla | Significado |
|---|---|
| @ | Arroba (15 kg) |
| ACL | Anti-Corruption Layer |
| API | Application Programming Interface |
| C4 | Context, Container, Component, Code |
| CI/CD | Continuous Integration / Continuous Deployment |
| CQRS | Command Query Responsibility Segregation |
| CRUD | Create, Read, Update, Delete |
| CSP | Content Security Policy |
| CORS | Cross-Origin Resource Sharing |
| DDD | Domain-Driven Design |
| DLQ | Dead Letter Queue |
| DTO | Data Transfer Object |
| EVT | Evento (prefixo de identificador) |
| FEAT | Feature (prefixo de identificador) |
| FK | Foreign Key |
| GMD | Ganho Médio Diário |
| HATEOAS | Hypermedia as the Engine of Application State |
| HSTS | HTTP Strict Transport Security |
| IoT | Internet of Things |
| JWT | JSON Web Token |
| KPI | Key Performance Indicator |
| MFA | Multi-Factor Authentication |
| MVP | Minimum Viable Product |
| NF | Nota Fiscal |
| PITR | Point-in-Time Recovery |
| PK | Primary Key |
| PRD | Product Requirements Document |
| RBAC | Role-Based Access Control |
| REST | Representational State Transfer |
| RFID | Radio-Frequency Identification |
| RN | Regra de Negócio (prefixo de identificador) |
| ROI | Return on Investment |
| SaaS | Software as a Service |
| SOLID | Single Responsibility, Open/Closed, Liskov, Interface Segregation, Dependency Inversion |
| SPA | Single Page Application |
| SSL | Secure Sockets Layer |
| TDD | Test Driven Development |
| TLS | Transport Layer Security |
| US | User Story (prefixo de identificador) |
| UUID | Universally Unique Identifier |
| VO | Value Object |
| WAL | Write-Ahead Log |
| WSS | WebSocket Secure |

---

# Referências

| Documento | Conteúdo |
|---|---|
| `00-product-vision.md` | Termos estratégicos |
| `10-arquitetura.md` | Termos técnicos de arquitetura |
| `13-domain-model.md` | Termos de domínio |
| `16-regras-de-negocio.md` | Fórmulas e cálculos |

---

**Versão:** 1.0.0

**Status:** Draft

**Última atualização:** Julho/2026
