# Documento de User Stories

**Documento:** 15-user-stories.md

**Versão:** 1.0.0

**Status:** Draft

**Sprint:** 0 — Product Discovery

**Autor:** Diorges Rocha + Claude

**Data:** Julho/2026

---

# 1. Objetivo

Este documento contém as User Stories do BoviControl organizadas por Épico → Feature → User Story, com identificadores únicos, critérios de aceite e prioridade.

Cada User Story segue o formato padrão:

```
US-XXX | Nome
Como [papel],
Quero [ação],
Para [benefício].

Critérios de Aceite:
- CA-01: ...
- CA-02: ...
```

---

# 2. Convenções

| Prefixo | Significado | Formato |
|---|---|---|
| EP | Épico | EP-001 |
| FEAT | Feature | FEAT-001 |
| US | User Story | US-001 |
| P0 | Crítico — MVP obrigatório | Sem isso o sistema não funciona |
| P1 | Importante — MVP desejável | MVP fica incompleto sem |
| P2 | Relevante — Pós-MVP imediato | V1.1 |
| P3 | Futuro — Roadmap | V1.2+ |

---

# 3. Épicos e Features

| Épico | Features |
|---|---|
| **EP-001: Identity** | FEAT-001: Autenticação, FEAT-002: Gestão de Usuários, FEAT-003: Convites |
| **EP-002: Administration** | FEAT-004: Empresas, FEAT-005: Fazendas |
| **EP-003: Livestock** | FEAT-006: Lotes, FEAT-007: Animais, FEAT-008: Pesagens, FEAT-009: Sanidade, FEAT-010: Mortalidade, FEAT-011: Movimentações |
| **EP-004: Financial** | FEAT-012: Categorias, FEAT-013: Custos, FEAT-014: Receitas, FEAT-015: Fluxo de Caixa, FEAT-016: Contas |
| **EP-005: Commercial** | FEAT-017: Fornecedores, FEAT-018: Clientes, FEAT-019: Compras, FEAT-020: Vendas |
| **EP-006: Analytics** | FEAT-021: Dashboard, FEAT-022: Indicadores, FEAT-023: Relatórios |
| **EP-007: AI** | FEAT-024: Recomendações, FEAT-025: Alertas, FEAT-026: Simulações |

---

# 4. EP-001: Identity

## FEAT-001: Autenticação

### US-001 | Login
Como **pecuarista**,
Quero **fazer login com e-mail e senha**,
Para **acessar minha conta de forma segura**.

**Critérios de Aceite:**
- CA-01: Login aceita e-mail + senha + slug do tenant
- CA-02: Retorna access_token (15 min) e refresh_token (30 dias)
- CA-03: Credenciais inválidas retornam 401 com mensagem genérica
- CA-04: Tenant suspenso retorna 403

**Prioridade:** P0

---

### US-002 | Renovação Automática de Sessão
Como **pecuarista**,
Quero **que minha sessão seja renovada automaticamente**,
Para **não ser desconectado enquanto estou usando o sistema**.

**Critérios de Aceite:**
- CA-01: Frontend intercepta 401 e chama refresh automaticamente
- CA-02: Refresh rotaciona o refresh_token
- CA-03: Se refresh falhar, redireciona para login

**Prioridade:** P0

---

### US-003 | Logout
Como **pecuarista**,
Quero **sair da minha conta com segurança**,
Para **impedir acesso de terceiros ao meu dispositivo**.

**Critérios de Aceite:**
- CA-01: Logout invalida o access_token atual
- CA-02: Refresh token é revogado no servidor
- CA-03: Frontend limpa tokens armazenados

**Prioridade:** P0

---

### US-004 | Recuperação de Senha
Como **pecuarista**,
Quero **recuperar minha senha por e-mail**,
Para **não perder o acesso à minha conta**.

**Critérios de Aceite:**
- CA-01: Informo meu e-mail e recebo link de recuperação
- CA-02: Link expira em 1 hora
- CA-03: Nova senha deve ter mínimo de 8 caracteres
- CA-04: Senha resetada com sucesso retorna 200

**Prioridade:** P1

---

## FEAT-002: Gestão de Usuários

### US-005 | Listar Usuários do Tenant
Como **administrador da fazenda**,
Quero **visualizar todos os usuários cadastrados na minha empresa**,
Para **saber quem tem acesso ao sistema**.

**Critérios de Aceite:**
- CA-01: Lista paginada com nome, e-mail, perfil, status
- CA-02: Filtro por perfil e status
- CA-03: Ordenação por nome ou data de cadastro

**Prioridade:** P0

---

### US-006 | Alterar Perfil de Usuário
Como **administrador da fazenda**,
Quero **alterar o perfil de um usuário**,
Para **controlar o que cada pessoa pode fazer no sistema**.

**Critérios de Aceite:**
- CA-01: Posso alterar entre: operator, manager, viewer
- CA-02: Não posso alterar meu próprio perfil
- CA-03: Alteração gera registro de auditoria
- CA-04: Evento `UserRoleChanged` é emitido

**Prioridade:** P0

---

### US-007 | Desativar Usuário
Como **administrador da fazenda**,
Quero **desativar um usuário do sistema**,
Para **revogar o acesso de pessoas que saíram da equipe**.

**Critérios de Aceite:**
- CA-01: Usuário desativado não pode fazer login
- CA-02: Dados do usuário são preservados (soft delete)
- CA-03: Não posso desativar a mim mesmo

**Prioridade:** P1

---

## FEAT-003: Convites

### US-008 | Convidar Usuário
Como **administrador da fazenda**,
Quero **convidar uma pessoa por e-mail**,
Para **dar acesso ao sistema para minha equipe**.

**Critérios de Aceite:**
- CA-01: Convite envia e-mail com link de cadastro
- CA-02: Link contém token único que expira em 7 dias
- CA-03: Posso definir o perfil no momento do convite
- CA-04: Evento `UserInvited` emitido

**Prioridade:** P1

---

# 5. EP-002: Administration

## FEAT-004: Empresas

### US-009 | Cadastrar Empresa
Como **pecuarista**,
Quero **cadastrar os dados da minha empresa**,
Para **configurar o sistema com minhas informações fiscais**.

**Critérios de Aceite:**
- CA-01: Campos: nome, nome fantasia, documento (CNPJ/CPF), e-mail, telefone, endereço
- CA-02: Upload de logo (opcional, máx. 2 MB)
- CA-03: Evento `CompanyCreated` emitido

**Prioridade:** P0

---

### US-010 | Editar Dados da Empresa
Como **administrador da fazenda**,
Quero **atualizar os dados da empresa**,
Para **manter as informações sempre corretas**.

**Critérios de Aceite:**
- CA-01: Todos os campos são editáveis exceto documento
- CA-02: Alteração registrada em auditoria

**Prioridade:** P1

---

## FEAT-005: Fazendas

### US-011 | Cadastrar Fazenda
Como **pecuarista**,
Quero **cadastrar minhas fazendas no sistema**,
Para **organizar meus lotes por localidade**.

**Critérios de Aceite:**
- CA-01: Campos: nome, código, área total (ha), área útil (ha), capacidade (cabeças), endereço, coordenadas
- CA-02: Código único por empresa
- CA-03: Evento `FarmCreated` emitido

**Prioridade:** P0

---

### US-012 | Visualizar Fazenda com Resumo
Como **gerente da fazenda**,
Quero **visualizar uma fazenda com seus indicadores resumidos**,
Para **ter uma visão rápida da operação**.

**Critérios de Aceite:**
- CA-01: Mostra lotes ativos, total de animais, peso médio geral
- CA-02: Mostra indicadores financeiros consolidados
- CA-03: Inclui mapa se coordenadas cadastradas (futuro)

**Prioridade:** P1

---

# 6. EP-003: Livestock

## FEAT-006: Lotes

### US-013 | Criar Lote
Como **gerente da fazenda**,
Quero **criar um novo lote de engorda**,
Para **iniciar o acompanhamento de um grupo de animais**.

**Critérios de Aceite:**
- CA-01: Campos: fazenda, código, descrição, categoria, finalidade, data de início, data prevista de venda
- CA-02: Código único por fazenda
- CA-03: Data de início não pode ser futura
- CA-04: Evento `LotCreated` emitido

**Prioridade:** P0

---

### US-014 | Visualizar Lote com Resumo Completo
Como **gerente da fazenda**,
Quero **visualizar todas as informações de um lote em uma tela**,
Para **decidir sobre o futuro do lote com dados claros**.

**Critérios de Aceite:**
- CA-01: Resumo financeiro (capital investido, custos, receitas, lucro esperado)
- CA-02: Resumo zootécnico (quantidade, peso médio, GMD, dias em engorda)
- CA-03: Timeline de eventos do lote (pesagens, custos, vendas)
- CA-04: Gráfico de evolução de peso
- CA-05: Alertas ativos do lote
- CA-06: Botão de ação: encerrar lote, adicionar animais, registrar pesagem

**Prioridade:** P0

---

### US-015 | Encerrar Lote
Como **gerente da fazenda**,
Quero **encerrar um lote após a venda total**,
Para **finalizar o ciclo e consolidar os resultados**.

**Critérios de Aceite:**
- CA-01: Lote só pode ser encerrado se todos os animais tiverem status final
- CA-02: Animais pendentes são listados como bloqueio (409)
- CA-03: Encerramento registra data final e congela indicadores
- CA-04: Evento `LotClosed` emitido

**Prioridade:** P0

---

### US-016 | Listar Lotes com Filtros
Como **gerente da fazenda**,
Quero **filtrar lotes por fazenda, status e categoria**,
Para **encontrar rapidamente o lote que preciso**.

**Critérios de Aceite:**
- CA-01: Filtros: fazenda, status, categoria, busca por código
- CA-02: Ordenação: data de início, código, quantidade
- CA-03: Cards mostram indicadores resumidos

**Prioridade:** P0

---

## FEAT-007: Animais

### US-017 | Cadastrar Animal Individual
Como **operador da fazenda**,
Quero **cadastrar um animal no sistema**,
Para **iniciar o acompanhamento individual**.

**Critérios de Aceite:**
- CA-01: Campos: lote, brinco, RFID (opcional), sexo, raça, categoria, data de entrada, peso inicial, custo de aquisição
- CA-02: Brinco único por lote
- CA-03: RFID único por tenant (se informado)
- CA-04: Evento `AnimalPurchased` emitido (se origem = purchased)

**Prioridade:** P0

---

### US-018 | Cadastrar Animais em Lote
Como **operador da fazenda**,
Quero **cadastrar dezenas de animais de uma só vez**,
Para **não perder tempo cadastrando um a um após uma compra**.

**Critérios de Aceite:**
- CA-01: Aceita array de até 200 animais por requisição
- CA-02: Cada animal com: brinco, sexo, raça, categoria, peso inicial, custo
- CA-03: Retorna contagem de criados e falhas com motivo
- CA-04: Validação: brincos duplicados na requisição são rejeitados

**Prioridade:** P0

---

### US-019 | Buscar Animal por Brinco
Como **operador da fazenda**,
Quero **buscar um animal pelo número do brinco**,
Para **encontrar rapidamente o animal que estou manejando**.

**Critérios de Aceite:**
- CA-01: Busca textual com suporte a correspondência parcial
- CA-02: Resultados mostram: brinco, lote, peso atual, status

**Prioridade:** P1

---

## FEAT-008: Pesagens

### US-020 | Registrar Pesagem Individual
Como **operador da fazenda**,
Quero **registrar o peso de um animal**,
Para **acompanhar sua evolução de peso**.

**Critérios de Aceite:**
- CA-01: Informo peso (kg) e data da pesagem
- CA-02: Sistema calcula automaticamente: peso em arrobas, ganho desde última pesagem, GMD no período, dias desde última pesagem
- CA-03: Data da pesagem não pode ser futura
- CA-04: Peso deve ser > 0
- CA-05: Alerta se ganho de peso > 30% em 30 dias
- CA-06: Evento `AnimalWeighed` emitido
- CA-07: Lote atualizado automaticamente (peso médio, GMD)

**Prioridade:** P0

---

### US-021 | Pesagem em Lote
Como **operador da fazenda**,
Quero **registrar a pesagem de vários animais de uma vez**,
Para **agilizar o manejo no curral**.

**Critérios de Aceite:**
- CA-01: Aceita array de até 500 animais (animal_id + peso)
- CA-02: Todos recebem a mesma data de pesagem
- CA-03: Retorna contagem de sucessos e falhas
- CA-04: Processamento assíncrono para lotes > 100 animais

**Prioridade:** P1

---

### US-022 | Visualizar Histórico de Pesagens
Como **gerente da fazenda**,
Quero **visualizar o histórico de pesagens de um animal em gráfico**,
Para **identificar tendências de ganho de peso**.

**Critérios de Aceite:**
- CA-01: Gráfico de linha: data (X) × peso (Y)
- CA-02: Linha de tendência com GMD médio
- CA-03: Tabela com todas as pesagens abaixo do gráfico

**Prioridade:** P1

---

## FEAT-009: Sanidade

### US-023 | Registrar Vacina ou Medicamento
Como **veterinário**,
Quero **registrar vacinas e medicamentos aplicados**,
Para **manter o histórico sanitário do animal**.

**Critérios de Aceite:**
- CA-01: Campos: animal, tipo (vacina/medicamento/procedimento), descrição, produto, dosagem, responsável, data, próxima dose
- CA-02: Custo do procedimento é registrado opcionalmente
- CA-03: Registro em lote disponível (mesmo procedimento, vários animais)

**Prioridade:** P1

---

### US-024 | Alertas de Vacina Pendente
Como **veterinário**,
Quero **receber alertas de vacinas com próxima dose vencida**,
Para **não perder o calendário sanitário**.

**Critérios de Aceite:**
- CA-01: Alerta gerado quando `next_dose_at` <= hoje
- CA-02: Alerta visível no dashboard do lote

**Prioridade:** P2

---

## FEAT-010: Mortalidade

### US-025 | Registrar Morte de Animal
Como **operador da fazenda**,
Quero **registrar a morte de um animal**,
Para **manter o inventário correto e calcular a perda financeira**.

**Critérios de Aceite:**
- CA-01: Campos: animal, lote, data, causa, causa detalhada, peso na morte
- CA-02: Animal marcado como `status = died`
- CA-03: Lote atualizado (quantidade -1, peso total)
- CA-04: Perda financeira calculada automaticamente
- CA-05: Evento `AnimalDied` emitido
- CA-06: Notificação enviada ao gerente

**Prioridade:** P1

---

## FEAT-011: Movimentações

### US-026 | Transferir Animal entre Lotes
Como **gerente da fazenda**,
Quero **transferir um animal para outro lote**,
Para **reagrupar animais por peso ou estágio de engorda**.

**Critérios de Aceite:**
- CA-01: Informo animal, lote de origem, lote de destino, data, motivo
- CA-02: Lote de origem: quantidade -1, peso total ajustado
- CA-03: Lote de destino: quantidade +1, peso total ajustado
- CA-04: Histórico de movimentação registrado
- CA-05: Evento `AnimalMoved` emitido

**Prioridade:** P2

---

# 7. EP-004: Financial

## FEAT-012: Categorias

### US-027 | Categorias Padrão do Sistema
Como **pecuarista**,
Quero **que o sistema já venha com categorias financeiras pré-definidas**,
Para **não precisar configurar tudo do zero**.

**Critérios de Aceite:**
- CA-01: Categorias de custo: Frete, Medicamentos, Vacinas, Pastagem, Ração, Combustível, Mão de Obra, Impostos, Manutenção, Outros
- CA-02: Categorias de receita: Venda de Animais, Bonificações, Outras Receitas
- CA-03: Categorias do sistema não podem ser excluídas

**Prioridade:** P0

---

### US-028 | Criar Categoria Personalizada
Como **gerente da fazenda**,
Quero **criar categorias financeiras personalizadas**,
Para **adaptar o sistema à minha realidade**.

**Critérios de Aceite:**
- CA-01: Campos: nome, tipo (custo/receita), ícone, cor

**Prioridade:** P1

---

## FEAT-013: Custos

### US-029 | Registrar Despesa
Como **operador da fazenda**,
Quero **registrar uma despesa do lote**,
Para **manter os custos atualizados**.

**Critérios de Aceite:**
- CA-01: Campos: lote (opcional), fazenda, categoria, descrição, valor, data, data de vencimento, fornecedor, forma de pagamento
- CA-02: Valor > 0
- CA-03: Evento `ExpenseCreated` emitido
- CA-04: Custo vinculado ao lote atualiza indicadores do lote

**Prioridade:** P0

---

### US-030 | Registrar Pagamento de Despesa
Como **gerente da fazenda**,
Quero **registrar o pagamento de uma despesa**,
Para **manter o fluxo de caixa preciso**.

**Critérios de Aceite:**
- CA-01: Informo data de pagamento e forma de pagamento
- CA-02: Status muda para `paid`
- CA-03: Evento `PaymentMade` emitido
- CA-04: Fluxo de caixa atualizado

**Prioridade:** P0

---

### US-031 | Listar Despesas com Totalizadores
Como **gerente da fazenda**,
Quero **visualizar despesas com somatórios por categoria e período**,
Para **entender onde estou gastando mais**.

**Critérios de Aceite:**
- CA-01: Filtros: lote, categoria, período, status
- CA-02: Agregações: total geral, total pendente, total pago
- CA-03: Agrupamento por categoria no resumo

**Prioridade:** P0

---

## FEAT-014: Receitas

### US-032 | Registrar Receita
Como **operador da fazenda**,
Quero **registrar uma receita**,
Para **manter as entradas financeiras atualizadas**.

**Critérios de Aceite:**
- CA-01: Campos: lote, fazenda, categoria, descrição, valor, data, data prevista, cliente
- CA-02: Evento `RevenueCreated` emitido

**Prioridade:** P0

---

## FEAT-015: Fluxo de Caixa

### US-033 | Visualizar Fluxo de Caixa
Como **pecuarista**,
Quero **visualizar o fluxo de caixa da fazenda**,
Para **saber exatamente quanto dinheiro entra e sai**.

**Critérios de Aceite:**
- CA-01: Saldo inicial, total de entradas, total de saídas, saldo final do período
- CA-02: Gráfico de barras: entrada/saída por dia/semana/mês
- CA-03: Filtro por fazenda e período
- CA-04: Agrupamento: diário, semanal, mensal

**Prioridade:** P0

---

### US-034 | Projeção de Fluxo de Caixa
Como **pecuarista**,
Quero **ver a projeção do fluxo de caixa para os próximos 90 dias**,
Para **me planejar financeiramente**.

**Critérios de Aceite:**
- CA-01: Projeção baseada em contas a pagar/receber e dados históricos
- CA-02: Linha de projeção no gráfico de fluxo de caixa
- CA-03: Indicação visual de dias com saldo projetado negativo

**Prioridade:** P1

---

## FEAT-016: Contas

### US-035 | Contas a Pagar
Como **gerente da fazenda**,
Quero **ver todas as contas a pagar com vencimento**,
Para **não perder prazos de pagamento**.

**Critérios de Aceite:**
- CA-01: Lista com: descrição, valor, vencimento, dias em atraso, fornecedor
- CA-02: Destaque visual para vencidas (vermelho) e a vencer em 7 dias (amarelo)
- CA-03: Agregações: total pendente, total vencido, a vencer em 7 e 30 dias

**Prioridade:** P1

---

### US-036 | Contas a Receber
Como **gerente da fazenda**,
Quero **ver todas as contas a receber**,
Para **acompanhar as entradas previstas**.

**Critérios de Aceite:**
- CA-01: Mesmo layout de contas a pagar
- CA-02: Agregações adequadas para recebimentos

**Prioridade:** P1

---

# 8. EP-005: Commercial

## FEAT-017: Fornecedores

### US-037 | Cadastrar Fornecedor
Como **gerente da fazenda**,
Quero **cadastrar meus fornecedores**,
Para **manter o histórico de quem fornece animais e insumos**.

**Critérios de Aceite:**
- CA-01: Campos: nome, documento, e-mail, telefone, contato, categoria, endereço
- CA-02: Categoria: fornecedor de animal, insumos, veterinário, outro

**Prioridade:** P0

---

## FEAT-018: Clientes

### US-038 | Cadastrar Frigorífico
Como **gerente da fazenda**,
Quero **cadastrar os frigoríficos para quem vendo**,
Para **manter o histórico de vendas por cliente**.

**Critérios de Aceite:**
- CA-01: Campos: nome, documento, e-mail, telefone, contato, tipo, endereço

**Prioridade:** P0

---

## FEAT-019: Compras

### US-039 | Registrar Compra
Como **gerente da fazenda**,
Quero **registrar uma compra de animais ou insumos**,
Para **manter o histórico de aquisições**.

**Critérios de Aceite:**
- CA-01: Campos: fornecedor, fazenda, data, valor total, frete, itens
- CA-02: Itens: descrição, quantidade, preço unitário, total
- CA-03: Evento `PurchaseCompleted` emitido

**Prioridade:** P1

---

## FEAT-020: Vendas

### US-040 | Registrar Venda de Animais
Como **gerente da fazenda**,
Quero **registrar a venda de animais de um lote**,
Para **calcular automaticamente o resultado financeiro**.

**Critérios de Aceite:**
- CA-01: Campos: lote, cliente/frigorífico, data, preço por arroba, descontos, bonificações, comissões, impostos, itens (animais vendidos)
- CA-02: Sistema calcula automaticamente: peso total, valor bruto, valor líquido, lucro/prejuízo
- CA-03: Animais marcados como `sold`
- CA-04: Lote atualizado (quantidade, peso)
- CA-05: Receita criada automaticamente no módulo Financial
- CA-06: Evento `SaleCompleted` emitido

**Prioridade:** P0

---

### US-041 | Visualizar Histórico de Vendas
Como **pecuarista**,
Quero **visualizar o histórico de vendas com resultados**,
Para **avaliar a performance comercial**.

**Critérios de Aceite:**
- CA-01: Lista com: data, lote, cliente, quantidade, peso, valor, lucro
- CA-02: Filtro por lote, cliente, período
- CA-03: Agregações: total vendido, lucro total, ticket médio

**Prioridade:** P1

---

# 9. EP-006: Analytics

## FEAT-021: Dashboard

### US-042 | Dashboard Personalizado
Como **pecuarista**,
Quero **ver um dashboard com os principais indicadores**,
Para **ter uma visão rápida da saúde do negócio**.

**Critérios de Aceite:**
- CA-01: Cards KPI: capital investido, quantidade de animais, peso médio, GMD, ROI, lucro esperado
- CA-02: Gráfico de evolução de peso dos lotes ativos
- CA-03: Gráfico de distribuição de custos (pizza ou barras)
- CA-04: Lista de alertas ativos
- CA-05: Filtro por fazenda

**Prioridade:** P0

---

### US-043 | Widget de Comparação entre Lotes
Como **pecuarista**,
Quero **comparar indicadores entre lotes lado a lado**,
Para **identificar quais lotes são mais rentáveis**.

**Critérios de Aceite:**
- CA-01: Tabela comparativa: lote × ROI, GMD, custo/dia, lucro/cabeça
- CA-02: Destaque visual para melhor e pior desempenho
- CA-03: Ordenação por qualquer coluna

**Prioridade:** P1

---

## FEAT-022: Indicadores

### US-044 | Visualizar Indicadores do Lote
Como **gerente da fazenda**,
Quero **visualizar todos os KPIs calculados de um lote**,
Para **avaliar sua performance**.

**Critérios de Aceite:**
- CA-01: KPIs: ROI, margem bruta, margem líquida, lucro por cabeça, lucro por arroba, GMD, dias em engorda, custo diário, custo por kg ganho
- CA-02: Valores atuais e variação em relação ao período anterior
- CA-03: Histórico mensal dos KPIs

**Prioridade:** P0

---

## FEAT-023: Relatórios

### US-045 | Gerar Relatório Financeiro
Como **pecuarista**,
Quero **gerar um relatório financeiro em PDF**,
Para **compartilhar com contador ou investidores**.

**Critérios de Aceite:**
- CA-01: Seções: resumo, custos, indicadores, fluxo de caixa
- CA-02: Formatos: PDF, Excel (XLSX)
- CA-03: Geração assíncrona com notificação ao concluir
- CA-04: Download disponível por 30 dias

**Prioridade:** P1

---

### US-046 | Relatório de Performance por Fornecedor
Como **pecuarista**,
Quero **ver um relatório comparando a rentabilidade por fornecedor**,
Para **decidir de quais fornecedores comprar mais**.

**Critérios de Aceite:**
- CA-01: Lista fornecedores com: total de animais comprados, GMD médio, ROI médio, lucro por cabeça
- CA-02: Ordenável por qualquer indicador

**Prioridade:** P2

---

# 10. EP-007: AI (Inteligência Artificial)

## FEAT-024: Recomendações

### US-047 | Recomendação de Venda
Como **pecuarista**,
Quero **receber recomendações automáticas de venda**,
Para **maximizar o lucro dos meus lotes**.

**Critérios de Aceite:**
- CA-01: IA analisa GMD, custo diário, projeção de peso e preço de arroba
- CA-02: Recomendação inclui: ação, justificativa, confiança (%), impacto financeiro estimado
- CA-03: Posso dispensar recomendações que não fazem sentido

**Prioridade:** P2

---

## FEAT-025: Alertas

### US-048 | Alerta de Queda de GMD
Como **gerente da fazenda**,
Quero **ser alertado quando o GMD de um lote cair**,
Para **investigar problemas de alimentação ou sanidade rapidamente**.

**Critérios de Aceite:**
- CA-01: Alerta gerado quando GMD cai mais de 15% em 7 dias
- CA-02: Severidade: warning (15-25%), critical (>25%)
- CA-03: Notificação in-app, e-mail opcional

**Prioridade:** P1

---

### US-049 | Alerta de Janela de Venda
Como **pecuarista**,
Quero **ser alertado quando um lote se aproxima do peso ideal de abate**,
Para **não perder a janela de venda**.

**Critérios de Aceite:**
- CA-01: Alerta baseado em: peso médio atual, GMD recente, peso ideal de abate
- CA-02: Estimativa de dias até o peso ideal
- CA-03: Destaque do impacto financeiro de vender agora vs. esperar

**Prioridade:** P1

---

## FEAT-026: Simulações

### US-050 | Simular Venda Agora vs. Depois
Como **pecuarista**,
Quero **simular o resultado financeiro de vender agora ou esperar**,
Para **tomar a melhor decisão de venda**.

**Critérios de Aceite:**
- CA-01: Parâmetros: data de venda, preço da arroba, custos adicionais
- CA-02: Resultado: peso estimado, receita bruta, custos, lucro líquido, ROI
- CA-03: Comparação lado a lado de até 3 cenários
- CA-04: Recomendação do melhor cenário com justificativa

**Prioridade:** P1

---

# 11. Resumo

| Épico | Features | User Stories | P0 | P1 | P2 |
|---|---|---|---|---|---|
| EP-001: Identity | 3 | 8 | 5 | 3 | 0 |
| EP-002: Administration | 2 | 4 | 2 | 2 | 0 |
| EP-003: Livestock | 6 | 14 | 9 | 4 | 1 |
| EP-004: Financial | 5 | 10 | 6 | 4 | 0 |
| EP-005: Commercial | 4 | 5 | 3 | 1 | 1 |
| EP-006: Analytics | 3 | 5 | 2 | 2 | 1 |
| EP-007: AI | 3 | 4 | 0 | 3 | 1 |
| **Total** | **26** | **50** | **27** | **19** | **4** |

---

# Referências

| Documento | Conteúdo |
|---|---|
| `09-product-requirements-document.md` | Requisitos funcionais |
| `07-mvp.md` | Escopo do MVP |
| `14-modulos.md` | Módulos do sistema |
| `12-api.md` | Endpoints da API |

---

**Versão:** 1.0.0

**Status:** Draft

**Última atualização:** Julho/2026
