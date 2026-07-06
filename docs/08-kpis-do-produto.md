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

# Documento: 08-kpis-do-produto.md

Projeto: BoviControl

Versão: 1.0.0

Status: Product Discovery

Sprint: 0

---

# Objetivo

Este documento define os indicadores de desempenho (KPIs) que serão utilizados para medir a evolução do produto BoviControl.

Os KPIs descritos aqui não representam indicadores zootécnicos ou financeiros da fazenda.

Eles medem a saúde do SaaS.

---

# Objetivos Estratégicos

O produto deverá crescer de forma:

- Escalável
- Lucrativa
- Sustentável
- Baseada em dados

Todas as decisões de produto deverão considerar os indicadores definidos neste documento.

---

# Categorias

Os KPIs serão divididos em:

- Aquisição
- Conversão
- Ativação
- Engajamento
- Retenção
- Receita
- Performance
- Suporte
- Qualidade
- Produto

---

# 1. Aquisição

## KP-001

### Novos Cadastros

Objetivo

Medir novos usuários.

Fórmula

Número de contas criadas.

Meta

Crescimento mensal.

---

## KP-002

### Origem dos Clientes

Exemplos

Google

Instagram

YouTube

Indicação

Consultores

Eventos

Parceiros

---

## KP-003

### CAC

Customer Acquisition Cost.

Quanto custa conquistar um cliente.

Meta

Redução contínua.

---

# 2. Conversão

## KP-010

Conversão Visitante → Cadastro

---

## KP-011

Conversão Cadastro → Cliente

---

## KP-012

Conversão Trial → Assinante

---

# 3. Ativação

O cliente somente será considerado ativo quando:

Criar empresa

↓

Cadastrar fazenda

↓

Cadastrar primeiro lote

↓

Cadastrar animais

↓

Registrar primeira despesa

↓

Visualizar Dashboard

---

KP-020

Tempo para ativação.

Meta

Menos de 30 minutos.

---

# 4. Engajamento

KP-030

Usuários ativos por dia.

DAU

---

KP-031

Usuários ativos por mês.

MAU

---

KP-032

Tempo médio por sessão.

---

KP-033

Sessões por usuário.

---

KP-034

Lotes cadastrados.

---

KP-035

Pesagens registradas.

---

KP-036

Despesas registradas.

---

KP-037

Consultas aos Dashboards.

---

KP-038

Uso da IA.

---

# 5. Retenção

KP-040

Retenção em 30 dias.

---

KP-041

Retenção em 90 dias.

---

KP-042

Retenção anual.

---

KP-043

Churn Mensal.

Meta

Menor que 3%.

---

KP-044

Churn Financeiro.

---

# 6. Receita

KP-050

MRR

Monthly Recurring Revenue.

---

KP-051

ARR

Annual Recurring Revenue.

---

KP-052

ARPU

Receita média por usuário.

---

KP-053

LTV

Lifetime Value.

---

KP-054

LTV/CAC

---

KP-055

Receita por Plano.

---

KP-056

Receita por Add-on.

---

# 7. Produto

KP-060

Tempo para cadastrar lote.

---

KP-061

Tempo para registrar venda.

---

KP-062

Tempo para lançar despesa.

---

KP-063

Tempo para localizar indicador.

---

KP-064

Tempo médio para gerar relatório.

---

# 8. Performance

KP-070

Tempo de Login.

Meta

Menor que 1 segundo.

---

KP-071

Tempo Dashboard.

Meta

Menor que 2 segundos.

---

KP-072

Tempo APIs.

Meta

Menor que 300ms.

---

KP-073

Disponibilidade.

Meta

99,9%

---

KP-074

Tempo de Backup.

---

KP-075

Tempo de Recuperação.

---

# 9. Qualidade

KP-080

Bugs encontrados.

---

KP-081

Bugs críticos.

---

KP-082

Cobertura de testes.

Meta

Acima de 80%.

---

KP-083

Deploys por semana.

---

KP-084

Rollback.

---

# 10. Suporte

KP-090

Tempo médio primeira resposta.

---

KP-091

Tempo resolução.

---

KP-092

Chamados abertos.

---

KP-093

Chamados encerrados.

---

KP-094

Satisfação atendimento.

---

# 11. Inteligência Artificial

KP-100

Consultas realizadas.

---

KP-101

Recomendações aceitas.

---

KP-102

Tempo médio resposta IA.

---

KP-103

Economia de tempo gerada.

---

KP-104

Precisão das recomendações.

---

# 12. Indicadores Executivos

Dashboard Executivo deverá apresentar:

MRR

Clientes

Novos Clientes

Churn

NPS

Receita

Uso da IA

Tempo Médio Sessão

DAU

MAU

---

# 13. Indicadores Técnicos

CPU

Memória

Banco

Cache

Filas

Redis

Storage

Uploads

Logs

Erros

Latência

---

# Metas para o Primeiro Ano

100 clientes.

500 usuários.

2.000 lotes cadastrados.

100.000 animais.

Churn < 3%.

NPS > 65.

Disponibilidade > 99,9%.

---

# Dashboard do CEO

O Dashboard Executivo deverá responder imediatamente:

Quantos clientes temos?

Quanto faturamos?

Qual nossa MRR?

Qual nosso Churn?

Qual nosso LTV?

Qual nosso CAC?

Qual nossa margem?

Qual módulo é mais utilizado?

Qual recurso gera maior retenção?

---

# Relação com Outros Documentos

06-modelo-de-negocio.md

07-mvp.md

09-prd.md

10-arquitetura.md

Todos os KPIs deverão possuir monitoramento automático e histórico para análise da evolução do produto.
