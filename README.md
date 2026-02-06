# 🗄️ Sistema de Banco de Dados — Loja de Informática
## Disciplina: Banco de Dados II

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Database-blue)
![SQL](https://img.shields.io/badge/SQL-Advanced-green)
![PLpgSQL](https://img.shields.io/badge/PLpgSQL-Triggers-orange)
![Academic Project](https://img.shields.io/badge/Project-Academic-lightgrey)

---

## Sobre o Projeto

Este projeto consiste na implementação de um modelo lógico completo para uma **Loja de Informática**, desenvolvido como atividade prática da disciplina **Banco de Dados II**.

O principal objetivo foi aplicar conceitos avançados de banco de dados através da criação de:

- Modelagem relacional
- Constraints e integridade de dados
- Automatização de regras de negócio
- Triggers BEFORE e AFTER
- Functions em PL/pgSQL

Diferente de sistemas simples, as regras de negócio foram implementadas diretamente no banco, garantindo consistência e automação.

---

# Estrutura do Banco

## pessoas

Armazena clientes e funcionários.

| Campo | Tipo | Descrição |
|---|---|---|
| codigo | integer | Identificador único |
| nome | varchar(50) | Nome da pessoa |
| tipo_pessoa | char(1) | f = funcionário / c = cliente |

---

## vendas

Registro das vendas realizadas.

| Campo | Descrição |
|---|---|
| data | Data da venda |
| condicao_pagamento | v = à vista / p = a prazo |
| valor_total | Total da venda |
| parcelas | Número de parcelas |
| prazo | Intervalo entre parcelas |
| pessoa_funcionario | Funcionário responsável |
| pessoa_cliente | Cliente |
| pessoa_tecnico | Técnico |

---

## creditos

Controle financeiro das parcelas.

- Gerado automaticamente via trigger.

| Campo | Descrição |
|---|---|
| venda | Referência da venda |
| data_vencimento | Data de vencimento |
| valor | Valor da parcela |
| data_pagamento | Data de pagamento |

---

## mercadorias

Cadastro de produtos e serviços.

| Campo | Descrição |
|---|---|
| descricao | Nome da mercadoria |
| valor | Valor padrão |
| tipo | p = produto / s = serviço |
| estoque | Quantidade disponível |

---

## vendas_mercadorias

Itens vinculados às vendas.

| Campo | Descrição |
|---|---|
| venda | Venda associada |
| mercadoria | Produto/serviço |
| qtde | Quantidade |
| valor_unitario | Preço unitário |
| desconto | Percentual (%) |
| valor_total | Total do item |

---

# Automação com Triggers

## Trigger AFTER INSERT — vendas

Responsável por gerar automaticamente registros na tabela `creditos`.

### Regras:

- Pagamento à vista:
  - Cria um único crédito
  - Pagamento já confirmado

- Pagamento a prazo:
  - Divide em múltiplas parcelas
  - Calcula vencimentos automaticamente

---

## Trigger BEFORE INSERT — vendas_mercadorias

Automatiza:

- Busca do valor unitário da mercadoria
- Cálculo do valor total:

  valor_total = (qtde * valor_unitario) - desconto%


---

## Trigger AFTER INSERT — vendas_mercadorias

Atualizações automáticas:

- Redução do estoque
- Atualização do valor total da venda

---

## Trigger AFTER DELETE — vendas_mercadorias

Ao remover item da venda:

- Devolve estoque
- Recalcula valor total da venda

---

## Trigger BEFORE UPDATE — vendas_mercadorias

Regra de negócio:

- Apenas o campo `qtde` pode ser alterado
- Outras alterações geram exceção:

Só é permitido alterar a quantidade (qtde).


---

## Trigger AFTER UPDATE — vendas_mercadorias

- Ajusta automaticamente o estoque conforme a nova quantidade.

---

# Dados de Teste

O projeto inclui inserts iniciais para:

- Pessoas (clientes e funcionários)
- Vendas
- Créditos
- Mercadorias
- Itens de venda

---

# Como Executar

1. Criar banco PostgreSQL:

CREATE DATABASE loja_informatica;


2. Executar o script SQL na ordem:

- CREATE TABLES
- INSERTS
- FUNCTIONS
- TRIGGERS

3. Realizar operações INSERT/UPDATE/DELETE para testar automações.

---

# Arquitetura da Solução

O sistema segue uma abordagem **database-driven**, onde:

- A lógica crítica fica no banco.
- A aplicação cliente apenas envia operações básicas.
- O banco garante consistência automaticamente.

---

# Contexto Acadêmico

Projeto desenvolvido na disciplina: Banco de Dados II

Foco em:

- Automatização com triggers
- Implementação de regras complexas no banco
- Integridade e consistência de dados
