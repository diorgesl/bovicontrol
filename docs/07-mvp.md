# Documento: 07-mvp.md

Projeto: BoviControl

Versão: 1.0.0

Status: Product Discovery

Sprint: 0

---

# Objetivo

Definir o Produto Mínimo Viável (MVP) do BoviControl.

O MVP deverá entregar valor suficiente para que um produtor consiga controlar completamente a compra, engorda e venda de um lote, obtendo indicadores financeiros confiáveis e apoio à tomada de decisão.

O MVP **não é uma versão incompleta**.

É a menor versão possível capaz de resolver um problema real.

---

# Princípios do MVP

O MVP deve seguir cinco princípios fundamentais.

- Resolver um problema importante.
- Ser simples de utilizar.
- Possuir excelente experiência do usuário.
- Produzir indicadores confiáveis.
- Estar preparado para evoluir.

---

# Problema que o MVP Resolve

Ao final da primeira versão, um produtor deverá conseguir responder:

- Quanto investi neste lote?
- Quanto já gastei?
- Quanto ele vale hoje?
- Quanto devo lucrar?
- Quanto custa produzir uma arroba?
- Quando devo vender?
- Qual meu ROI?

Se essas perguntas forem respondidas corretamente, o MVP será considerado um sucesso.

---

# Fluxo Principal

```
Criar Empresa

↓

Cadastrar Fazenda

↓

Cadastrar Lote

↓

Cadastrar Animais

↓

Registrar Custos

↓

Registrar Pesagens

↓

Registrar Venda

↓

Receber Indicadores

↓

Encerrar Lote
```

---

# Funcionalidades do MVP

## Administração

### Empresa

- Cadastro
- Configuração
- Dados fiscais
- Logo

---

### Usuários

- Cadastro
- Login
- Recuperação de senha
- Convites
- Perfis

---

### Fazendas

- Cadastro
- Endereço
- Área
- Capacidade
- Situação

---

# Pecuária

## Lotes

O lote será a entidade principal do sistema.

Cada lote possuirá:

- Fazenda
- Categoria
- Data de compra
- Data prevista de venda
- Situação
- Quantidade
- Peso médio
- Peso atual
- Capital investido

---

## Animais

Cadastro individual.

Campos mínimos:

Brinco

RFID (opcional)

Sexo

Categoria

Raça

Origem

Fornecedor

Data da compra

Peso inicial

Situação

---

## Pesagens

Cada pesagem deverá atualizar automaticamente:

Peso médio

GMD

Dias em engorda

Lucro esperado

ROI

Dashboard

---

## Custos

Registrar:

Frete

Medicamentos

Vacinas

Pastagem

Ração

Combustível

Mão de obra

Outros

---

## Venda

Registrar:

Frigorífico

Data

Peso

Preço da arroba

Descontos

Bonificações

Comissões

Resultado financeiro

---

# Financeiro

## Fluxo de Caixa

Entradas

Saídas

Saldo

Projeção

---

## Contas

Receber

Pagar

Pagas

A vencer

Vencidas

---

## Centro de Custos

Cada lote será automaticamente um centro de custo.

Todos os lançamentos financeiros estarão vinculados a um lote.

---

# Dashboard

O Dashboard inicial deverá apresentar:

Capital Investido

Quantidade de Animais

Peso Médio

GMD

ROI

Lucro Esperado

Lucro Real

Fluxo de Caixa

Lotes Ativos

Alertas

---

# Indicadores

O MVP deverá calcular automaticamente:

ROI

Margem Bruta

Margem Líquida

Lucro por Cabeça

Lucro por Arroba

GMD

Dias em Engorda

Capital Investido

Custo Diário

Rentabilidade

---

# Relatórios

Resumo Financeiro

Resumo do Lote

Fluxo de Caixa

Custos

Pesagens

Venda

Indicadores

---

# Inteligência Artificial

A IA do MVP será limitada.

Funções previstas:

Resumo do lote.

Explicação dos indicadores.

Alertas simples.

Sugestões de venda.

Perguntas básicas.

Exemplos:

"Qual lote apresenta menor ROI?"

"Qual fornecedor possui maior lucro médio?"

"Quanto investi este mês?"

---

# Notificações

Alertas para:

Pesagem atrasada.

Contas vencidas.

Lotes próximos da venda.

Queda de GMD.

Custos acima da média.

---

# Funcionalidades Fora do MVP

As funcionalidades abaixo ficam planejadas para versões futuras.

Reprodução.

Leite.

Agricultura.

Marketplace.

Open Finance.

OCR.

IoT.

RFID em tempo real.

Integração com balanças.

Chat entre usuários.

Assinatura eletrônica.

Gestão de estoque avançada.

CRM.

Gestão de contratos.

Business Intelligence avançado.

Machine Learning.

---

# Critérios para Entrar no MVP

Toda funcionalidade deve atender pelo menos um dos critérios abaixo:

- Aumentar lucro.
- Melhorar uma decisão.
- Reduzir tempo operacional.
- Melhorar experiência.
- Eliminar planilhas.
- Produzir indicadores.

Caso contrário, a funcionalidade será adiada.

---

# Critérios de Aceite do MVP

Um produtor deverá conseguir:

Cadastrar sua empresa.

Cadastrar sua fazenda.

Cadastrar um lote.

Cadastrar animais.

Lançar despesas.

Registrar pesagens.

Registrar venda.

Visualizar indicadores.

Gerar relatório.

Tudo sem necessidade de treinamento.

---

# Meta de Desenvolvimento

Tempo estimado:

6 meses.

Equipe mínima:

1 Product Owner

1 UX/UI

2 Backend

2 Frontend

1 QA

1 DevOps

---

# Meta Comercial

Primeiros 10 clientes pagantes.

↓

Validar produto.

↓

Melhorar UX.

↓

Escalar.

---

# Indicadores de Sucesso

O MVP será considerado validado quando atingir:

- 10 clientes pagantes.
- NPS acima de 60.
- Churn inferior a 5%.
- Uso semanal superior a 80%.
- Mais de 90% dos lotes cadastrados com informações completas.

---

# Roadmap Pós-MVP

## Versão 1.1

Aplicativo móvel.

Dashboard avançado.

Mais indicadores.

Exportação Excel.

---

## Versão 1.2

Integração bancária.

OCR.

Importação de notas fiscais.

---

## Versão 2.0

Marketplace.

Integrações.

IoT.

RFID.

Balanças.

---

## Relação com Outros Documentos

00-product-vision.md

01-problema.md

02-personas.md

03-jornada-do-cliente.md

04-proposta-de-valor.md

05-concorrentes.md

06-modelo-de-negocio.md

08-kpis-do-produto.md

09-prd.md
