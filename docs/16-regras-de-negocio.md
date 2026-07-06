# Documento de Regras de Negócio

**Documento:** 16-regras-de-negocio.md

**Versão:** 1.0.0

**Status:** Draft

**Sprint:** 0 — Product Discovery

**Autor:** Diorges Rocha + Claude

**Data:** Julho/2026

---

# 1. Objetivo

Este documento cataloga todas as regras de negócio do BoviControl com identificadores únicos (RN-XXX), organizadas por domínio. Cada regra inclui descrição, domínio afetado, tipo (validação, cálculo, fluxo, restrição) e, quando aplicável, a fórmula de cálculo.

---

# 2. Convenções

| Tipo | Descrição |
|---|---|
| **Validação** | Restrição de valor ou formato de dado |
| **Cálculo** | Fórmula ou algoritmo que produz um valor derivado |
| **Fluxo** | Regra que define transições de estado |
| **Restrição** | Regra que limita operações ou acessos |
| **Derivação** | Valor calculado automaticamente a partir de outros |

---

# 3. Domínio Livestock

## Lotes

### RN-001 | Código de Lote Único por Fazenda
- **Tipo:** Validação
- **Descrição:** O código de um lote deve ser único dentro da mesma fazenda. Duas fazendas diferentes podem ter lotes com o mesmo código.
- **Aplicação:** `POST /lots`, `PUT /lots/{id}`

### RN-002 | Data de Início não Pode Ser Futura
- **Tipo:** Validação
- **Descrição:** A `start_date` de um lote deve ser menor ou igual à data atual no momento da criação.
- **Aplicação:** `POST /lots`

### RN-003 | Data de Encerramento Posterior ao Início
- **Tipo:** Validação
- **Descrição:** `end_date` deve ser estritamente maior que `start_date`.
- **Aplicação:** `POST /lots/{id}/close`

### RN-004 | Lote Fechado é Imutável
- **Tipo:** Restrição
- **Descrição:** Um lote com status `closed` não pode ser editado, receber animais, pesagens, custos ou qualquer operação de alteração.
- **Aplicação:** Todas as operações em `/lots/{id}/*`

### RN-005 | Encerramento Exige Animais Finalizados
- **Tipo:** Fluxo
- **Descrição:** Um lote só pode ser encerrado (`closed`) quando todos os seus animais tiverem status `sold`, `died` ou `transferred`. Caso contrário, a operação retorna `409 Conflict` com a lista de animais pendentes.
- **Aplicação:** `POST /lots/{id}/close`

### RN-006 | Quantidade Reflete Animais Ativos
- **Tipo:** Derivação
- **Descrição:** O campo `quantity` do lote deve sempre ser igual à contagem de animais com `status = active` e `deleted_at IS NULL`.
- **Atualização:** Incrementado em `AnimalPurchased`, decrementado em `AnimalSold`, `AnimalDied`, `AnimalMoved`.

## Animais

### RN-007 | Brinco Único por Lote
- **Tipo:** Validação
- **Descrição:** O número do brinco (`tag`) deve ser único dentro do mesmo lote. Animais em lotes diferentes podem ter o mesmo brinco.
- **Aplicação:** `POST /animals`, `POST /animals/bulk`, `PUT /animals/{id}`

### RN-008 | RFID Único por Tenant
- **Tipo:** Validação
- **Descrição:** O RFID, quando informado, deve ser único em todo o tenant (todos os lotes e fazendas).
- **Aplicação:** `POST /animals`, `PUT /animals/{id}`

### RN-009 | Animal Ativo Apenas em Lote Ativo
- **Tipo:** Restrição
- **Descrição:** Um animal com status `active` só pode pertencer a um lote com status `active`.
- **Aplicação:** `POST /animals`, `PUT /animals/{id}`

### RN-010 | Transições de Status do Animal
- **Tipo:** Fluxo
- **Descrição:**
  - `active` → `sold` (venda)
  - `active` → `died` (morte)
  - `active` → `transferred` (transferência)
  - Estados finais (`sold`, `died`, `transferred`) não podem ser revertidos.
- **Aplicação:** `POST /sales`, `POST /mortality-records`, `POST /movements`

## Pesagens

### RN-011 | Cálculo de Peso em Arrobas
- **Tipo:** Cálculo
- **Descrição:** O peso em arrobas é calculado automaticamente a partir do peso em quilos.
- **Fórmula:** `peso_arroba = peso_kg / 15`
- **Precisão:** 3 casas decimais
- **Aplicação:** `POST /animals/{id}/weights`, `POST /weights/bulk`

### RN-012 | Cálculo do GMD (Ganho Médio Diário)
- **Tipo:** Cálculo
- **Descrição:** O GMD é calculado como o ganho de peso diário desde a última pesagem.
- **Fórmula:** `GMD = (peso_atual_kg - peso_anterior_kg) / dias_entre_pesagens`
- **Unidade:** kg/dia
- **Precisão:** 3 casas decimais
- **Condição:** Só é calculado se houver pesagem anterior. Se `dias_entre_pesagens = 0`, GMD = 0.
- **Aplicação:** `POST /animals/{id}/weights`

### RN-013 | GMD do Lote
- **Tipo:** Cálculo
- **Descrição:** O GMD do lote é a média aritmética do GMD dos animais ativos na última pesagem.
- **Fórmula:** `GMD_lote = Σ(GMD_animal_ativo) / total_animais_ativos`
- **Aplicação:** Recalculado a cada `AnimalWeighed`

### RN-014 | Data de Pesagem não Pode Ser Futura
- **Tipo:** Validação
- **Descrição:** A data da pesagem deve ser menor ou igual à data atual.
- **Aplicação:** `POST /animals/{id}/weights`

### RN-015 | Peso Deve Ser Positivo
- **Tipo:** Validação
- **Descrição:** O peso registrado deve ser maior que zero.
- **Aplicação:** `POST /animals/{id}/weights`

### RN-016 | Alerta de Variação Anormal de Peso
- **Tipo:** Fluxo
- **Descrição:** Se o ganho de peso em 30 dias for maior que 30% do peso anterior, um alerta é gerado (não bloqueia o registro).
- **Aplicação:** `POST /animals/{id}/weights`

### RN-017 | Atualização do Lote na Pesagem
- **Tipo:** Fluxo
- **Descrição:** Ao registrar uma pesagem, o lote é atualizado automaticamente:
  - `avg_weight_kg` = média dos pesos atuais de todos os animais ativos
  - `total_weight_kg` = soma dos pesos atuais de todos os animais ativos
  - `gmd` = recalculado (RN-013)
  - `days_in_feedlot` = hoje - data da primeira pesagem do lote
- **Aplicação:** Handler do evento `AnimalWeighed`

### RN-018 | Peso Mínimo de Abate (Referência)
- **Tipo:** Derivação
- **Descrição:** O peso de referência para abate é 15-18 arrobas (225-270 kg) para bovinos de corte, variando conforme mercado. O sistema usa 17@ (255 kg) como referência padrão para recomendações de venda.
- **Aplicação:** Recomendações de venda (RN-045)

---

# 4. Domínio Financial

## Custos e Receitas

### RN-019 | Valor Deve Ser Positivo
- **Tipo:** Validação
- **Descrição:** Todo custo ou receita deve ter `amount > 0`.
- **Aplicação:** `POST /costs`, `POST /revenues`

### RN-020 | Data de Custo/Receita não Pode Ser Futura
- **Tipo:** Validação
- **Descrição:** A data do custo ou receita deve ser menor ou igual à data atual no momento do registro.
- **Aplicação:** `POST /costs`, `POST /revenues`

### RN-021 | Custo Pago não Pode Ter Valor Alterado
- **Tipo:** Restrição
- **Descrição:** Um custo com status `paid` não pode ter o campo `amount` modificado. Para corrigir, é necessário estornar e recriar.
- **Aplicação:** `PUT /costs/{id}`

### RN-022 | Custo Pago não Pode Ser Excluído sem Estorno
- **Tipo:** Restrição
- **Descrição:** Um custo com status `paid` não pode ser excluído sem antes ser estornado (status voltar para `pending` com justificativa).
- **Aplicação:** `DELETE /costs/{id}`

### RN-023 | Transições de Status de Pagamento
- **Tipo:** Fluxo
- **Descrição:**
  - `pending` → `paid` (pagamento registrado)
  - `pending` → `cancelled` (cancelamento)
  - `pending` → `overdue` (automático quando `due_date < hoje`)
  - `overdue` → `paid` (pagamento em atraso)
  - `paid` → (não transiciona)
  - `cancelled` → (não transiciona)
- **Aplicação:** `POST /costs/{id}/pay`, scheduler diário

### RN-024 | Vencimento Automático de Contas
- **Tipo:** Fluxo
- **Descrição:** Diariamente (scheduler), todas as contas a pagar/receber com `due_date < hoje` e `status = pending` são atualizadas para `status = overdue`.
- **Aplicação:** Scheduler (`php artisan schedule:work`)

## Centro de Custo

### RN-025 | Lote como Centro de Custo
- **Tipo:** Restrição
- **Descrição:** Todo custo ou receita vinculado a um `lot_id` é automaticamente tratado como pertencente ao centro de custo daquele lote. Custos sem `lot_id` são custos gerais da fazenda.
- **Aplicação:** Todos os endpoints de custos e receitas

## Fluxo de Caixa

### RN-026 | Cálculo do Saldo do Fluxo de Caixa
- **Tipo:** Cálculo
- **Descrição:** O saldo do fluxo de caixa é calculado como:
- **Fórmula:** `saldo_periodo = saldo_inicial + total_receitas_recebidas - total_custos_pagos`
- **Aplicação:** `GET /cash-flow`

### RN-027 | Projeção de Fluxo de Caixa
- **Tipo:** Cálculo
- **Descrição:** A projeção de 90 dias considera:
  - Contas a receber com `expected_date` no período
  - Contas a pagar com `due_date` no período
  - Custos recorrentes (extrapolação)
- **Fórmula:** `saldo_projetado(d) = saldo_atual + Σ receitas_previstas(d) - Σ custos_previstos(d)`
- **Aplicação:** `GET /cash-flow?include_projection=true`

---

# 5. Domínio Commercial

## Vendas

### RN-028 | Cálculo do Valor Bruto da Venda
- **Tipo:** Cálculo
- **Descrição:** O valor bruto da venda é calculado pelo peso total em arrobas multiplicado pelo preço por arroba.
- **Fórmula:** `gross_amount = total_weight_arroba × price_per_arroba`
- **Aplicação:** `POST /sales`

### RN-029 | Cálculo do Valor Líquido da Venda
- **Tipo:** Cálculo
- **Descrição:** O valor líquido considera descontos, bonificações, comissões e impostos.
- **Fórmula:** `net_amount = gross_amount - discounts + bonuses - commissions - taxes`
- **Aplicação:** `POST /sales`

### RN-030 | Cálculo de Lucro/Prejuízo da Venda
- **Tipo:** Cálculo
- **Descrição:** O resultado da venda é o valor líquido menos o custo total dos animais vendidos.
- **Fórmula:**
  - `custo_total_animais = Σ(purchase_cost do animal) + Σ(custos_rateados do lote)`
  - `profit_loss = net_amount - custo_total_animais`
- **Aplicação:** `POST /sales`

### RN-031 | Rateio de Custos por Animal Vendido
- **Tipo:** Cálculo
- **Descrição:** Os custos do lote são rateados proporcionalmente ao peso do animal vendido em relação ao peso total do lote no momento da venda.
- **Fórmula:** `custo_rateado_animal = (peso_animal / peso_total_lote) × custos_totais_lote`
- **Aplicação:** `POST /sales` (cálculo interno)

### RN-032 | Venda Atualiza Status do Animal
- **Tipo:** Fluxo
- **Descrição:** Ao registrar uma venda, cada animal incluído nos itens da venda é automaticamente marcado como `status = sold` e `exit_date = sale_date`.
- **Aplicação:** `POST /sales`

### RN-033 | Venda Gera Receita Automaticamente
- **Tipo:** Fluxo
- **Descrição:** Ao registrar uma venda, uma receita correspondente é criada automaticamente no módulo Financial com:
  - `category_id` = categoria "Venda de Animais"
  - `amount` = `net_amount` da venda
  - `lot_id` = lote da venda
  - `status` = `received` (se `payment_method` informado) ou `pending`
- **Aplicação:** Handler do evento `SaleCompleted`

---

# 6. Indicadores e KPIs

## ROI (Return on Investment)

### RN-034 | Cálculo do ROI
- **Tipo:** Cálculo
- **Descrição:** O ROI mede o retorno percentual sobre o capital investido.
- **Fórmula:**
  - Se lote fechado: `ROI = ((total_revenues - total_costs) / capital_invested) × 100`
  - Se lote ativo (ROI projetado): `ROI = ((expected_revenue - total_costs) / capital_invested) × 100`
  - Onde `expected_revenue = quantity × avg_weight_arroba × current_market_price`
- **Unidade:** Percentual (%)
- **Precisão:** 4 casas decimais
- **Aplicação:** `GET /indicators/{lotId}`, dashboard

### RN-035 | Capital Investido
- **Tipo:** Cálculo
- **Descrição:** O capital investido em um lote é a soma dos custos de aquisição dos animais mais os custos operacionais acumulados.
- **Fórmula:** `capital_invested = Σ(purchase_cost de cada animal) + total_costs`
- **Aplicação:** Atualizado a cada `ExpenseCreated`

## Margens

### RN-036 | Margem Bruta
- **Tipo:** Cálculo
- **Descrição:** Percentual da receita que excede o custo direto dos animais.
- **Fórmula:** `margem_bruta = ((total_revenues - purchase_cost_total) / total_revenues) × 100`
- **Aplicação:** `GET /indicators/{lotId}`

### RN-037 | Margem Líquida
- **Tipo:** Cálculo
- **Descrição:** Percentual da receita após todos os custos.
- **Fórmula:** `margem_liquida = ((total_revenues - total_costs) / total_revenues) × 100`
- **Aplicação:** `GET /indicators/{lotId}`

## Lucro

### RN-038 | Lucro por Cabeça
- **Tipo:** Cálculo
- **Descrição:** Lucro líquido dividido pela quantidade de animais do lote.
- **Fórmula:** `profit_per_head = (total_revenues - total_costs) / quantity`
- **Aplicação:** `GET /indicators/{lotId}`

### RN-039 | Lucro por Arroba
- **Tipo:** Cálculo
- **Descrição:** Lucro líquido dividido pelo total de arrobas produzidas.
- **Fórmula:** `profit_per_arroba = (total_revenues - total_costs) / total_weight_arroba`
- **Aplicação:** `GET /indicators/{lotId}`

## Eficiência

### RN-040 | Custo Diário
- **Tipo:** Cálculo
- **Descrição:** Custo operacional médio por dia do lote.
- **Fórmula:** `cost_per_day = total_costs / days_in_feedlot`
- **Aplicação:** `GET /indicators/{lotId}`

### RN-041 | Custo por Kg Ganho
- **Tipo:** Cálculo
- **Descrição:** Custo para produzir 1 kg de peso vivo.
- **Fórmula:** `cost_per_kg_gained = total_costs / ((avg_weight_kg - initial_avg_weight) × quantity)`
- **Condição:** Só é calculado se houver ganho de peso (denominador > 0).
- **Aplicação:** `GET /indicators/{lotId}`

### RN-042 | Conversão Alimentar (Futuro)
- **Tipo:** Cálculo
- **Descrição:** Quantidade de alimento (kg de matéria seca) necessária para produzir 1 kg de ganho de peso.
- **Fórmula:** `conversao_alimentar = total_alimento_kg / ganho_total_peso_kg`
- **Versão:** V2 (requer módulo de alimentação)

## Mortalidade

### RN-043 | Cálculo de Perda por Morte
- **Tipo:** Cálculo
- **Descrição:** A perda financeira por morte é o valor estimado do animal no momento da morte.
- **Fórmula:** `perda = purchase_cost + Σ(custos_rateados até a data da morte) - valor_residual (se houver)`
- **Aplicação:** `POST /mortality-records`

---

# 7. Recomendações e IA

### RN-044 | Gatilho de Alerta de Queda de GMD
- **Tipo:** Fluxo
- **Descrição:** Alerta gerado quando o GMD do lote nos últimos 7 dias é 15% menor que o GMD médio dos últimos 30 dias.
- **Severidade:**
  - Queda 15-25% → `warning`
  - Queda > 25% → `critical`
- **Aplicação:** Handler do evento `AnimalWeighed`

### RN-045 | Recomendação de Janela de Venda
- **Tipo:** Fluxo
- **Descrição:** O sistema recomenda venda quando:
  - Peso médio do lote ≥ 15@ (peso mínimo de abate)
  - GMD dos últimos 14 dias < 70% do GMD médio histórico do lote (sinal de platô de ganho)
  - `dias_ate_peso_ideal ≤ 14` (projeção)
- **Confiança:** Proporcional à quantidade de dados disponíveis (mínimo 3 pesagens)
- **Aplicação:** Scheduler diário + handler de `AnimalWeighed`

### RN-046 | Cálculo de Dias Até Peso Ideal
- **Tipo:** Cálculo
- **Descrição:** Projeção de quantos dias faltam para o lote atingir o peso ideal de abate.
- **Fórmula:** `dias_ate_peso_ideal = (peso_ideal_arroba - peso_medio_atual_arroba) × 15 / gmd_atual`
- **Condição:** Só calculado se `gmd_atual > 0`. Se GMD ≤ 0, retorna `null`.
- **Aplicação:** Recomendações e simulações

---

# 8. Regras de Acesso e Segurança

### RN-047 | Isolamento de Tenant
- **Tipo:** Restrição
- **Descrição:** Nenhum usuário de um tenant pode acessar dados de outro tenant. Toda query deve ser escopada pelo `tenant_id` da sessão.
- **Aplicação:** Middleware em todas as requisições

### RN-048 | Soft Delete Universal
- **Tipo:** Restrição
- **Descrição:** Nenhum registro de negócio é fisicamente removido do banco de dados. A operação `DELETE` apenas define `deleted_at = now()`. Todas as queries padrão filtram `WHERE deleted_at IS NULL`.
- **Aplicação:** Todos os endpoints `DELETE`

### RN-049 | Auditoria Obrigatória
- **Tipo:** Restrição
- **Descrição:** Toda mutação (create, update, delete) em entidades de negócio deve gerar uma entrada na tabela `audit_logs` com: `user_id`, `event`, `entity_type`, `entity_id`, `old_values`, `new_values`.
- **Aplicação:** Todos os endpoints de mutação

### RN-050 | Lote Fechado não Aceita Novas Operações
- **Tipo:** Restrição
- **Descrição:** Nenhuma operação de criação ou atualização é permitida em entidades vinculadas a um lote com status `closed`. Isso inclui: animais, pesagens, custos, receitas, vendas, registros sanitários.
- **Aplicação:** Validado em todos os endpoints com `lot_id`

---

# 9. Resumo de Fórmulas

| Indicador | Fórmula | Unidade |
|---|---|---|
| Peso em @ | `kg / 15` | @ |
| GMD | `(peso_final - peso_inicial) / dias` | kg/dia |
| ROI | `(receitas - custos) / capital × 100` | % |
| Margem Bruta | `(receitas - custo_aquisicao) / receitas × 100` | % |
| Margem Líquida | `(receitas - custos_totais) / receitas × 100` | % |
| Lucro por Cabeça | `(receitas - custos) / quantidade` | R$ |
| Lucro por @ | `(receitas - custos) / total_@` | R$/@ |
| Custo Diário | `custos / dias_engorda` | R$/dia |
| Custo por Kg Ganho | `custos / (ganho_kg × quantidade)` | R$/kg |
| Valor Bruto Venda | `total_@ × preco_@` | R$ |
| Valor Líquido Venda | `bruto - descontos + bonificações - comissões - impostos` | R$ |
| Dias até Peso Ideal | `(peso_ideal_@ - peso_@) × 15 / gmd` | dias |

---

# Referências

| Documento | Conteúdo |
|---|---|
| `13-domain-model.md` | Modelo de domínio, entidades e agregados |
| `15-user-stories.md` | User stories relacionadas |
| `08-kpis-do-produto.md` | Definição dos KPIs |
| `09-product-requirements-document.md` | Requisitos funcionais |

---

**Versão:** 1.0.0

**Status:** Draft

**Última atualização:** Julho/2026
