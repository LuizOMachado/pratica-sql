# Modelagem Relacional e Análise de Dados com SQL e Python

Projeto prático de engenharia e análise de dados construído sobre a base **Online Retail** (~540 mil transações de um e-commerce britânico entre 2010 e 2011). O objetivo é estruturar um banco relacional normalizado em **SQLite**, validar a qualidade da carga via ETL em Python e evoluir de consultas básicas até análises avançadas, otimização de performance e acesso seguro contra SQL Injection.

---

## Arquitetura do Banco de Dados (`ecommerce.db`)

O dataset original em CSV foi limpo (remoção de preços zerados ou negativos e separação entre vendas concluídas e cancelamentos) e normalizado em **4 tabelas relacionais** com integridade referencial ativa (`PRAGMA foreign_keys = ON`) e regras de validação (`CHECK`):

* **`clientes`**: Cadastro único de compradores (`customer_id` PK, `pais_principal`).
* **`produtos`**: Catálogo único de itens (`stock_code` PK, `descricao`).
* **`pedidos`**: Cabeçalho das notas fiscais (`invoice_no` PK, `customer_id` FK anulável para preservar vendas sem cadastro, `data_pedido`, `pais_entrega`, `cancelado` com `CHECK (cancelado IN (0, 1))`).
* **`itens_pedido`**: Detalhamento de produtos por pedido (`item_id` PK autoincremento, `invoice_no` FK, `stock_code` FK, `quantidade` com `CHECK (quantidade != 0)`, `preco_unitario` com `CHECK (preco_unitario > 0)`).

### Batimento Financeiro Validado
* **Pedidos Válidos (`cancelado = 0`):** 19.960 pedidos | 530.104 itens | **£ 10.666.684,54**
* **Pedidos Cancelados (`cancelado = 1`):** 3.836 pedidos | 9.288 itens | **£ 896.812,49**

---

## Estrutura do Repositório

| Arquivo | Etapa | Descrição |
| :--- | :--- | :--- |
| `src/criar_banco.py` | Fase 1 | Script ETL em Pandas/SQLite que cria o schema relacional e popula as 4 tabelas. |
| `src/validar_banco.py` | Fase 1 | Testes de qualidade de dados (*Data Quality*): contagem de linhas, `PRAGMA foreign_key_check`, batimento financeiro e teste de trava `CHECK`. |
| `src/rodar_sql.py` | Fase 2 / 5 | Executor de arquivos `.sql` via terminal compatível com consultas `SELECT` e comandos DDL (`CREATE INDEX`, `CREATE VIEW`). |
| `sql/01_consultas.sql` | Fase 2 | Consultas DQL com `CASE WHEN`, `IS NULL`, `LIKE`, `SUBSTR`, `GROUP BY` e `HAVING`. |
| `sql/02_joins.sql` | Fase 3 | Cruzamento entre múltiplas tabelas com `INNER JOIN`, `LEFT JOIN` e `COALESCE`. |
| `sql/03_analitico.sql` | Fase 4 | Consultas analíticas avançadas usando CTEs (`WITH`) e Window Functions (`SUM() OVER`, `LAG()`, `RANK() OVER PARTITION BY`). |
| `sql/04_otimizacao.sql` | Fase 5 | Criação de índices, comparação de planos de busca com `EXPLAIN QUERY PLAN` (`SCAN` vs `SEARCH USING INDEX`) e criação da view `vw_vendas_detalhadas`. |
| `src/acesso_seguro.py` | Fase 5 | Camada de consultas em Python utilizando *placeholders* (`?`) para prevenir **SQL Injection**. |

---

## Destaques Técnicos

1. **Impacto de `INNER JOIN` vs. `LEFT JOIN`:** Identificação prática de **1.428 pedidos válidos** (`£ 1.755.276,64`) realizados por clientes sem cadastro (`customer_id IS NULL`), que seriam silenciosamente descartados em junções internas.
2. **Otimização de Leitura:** Criação de índices nas chaves estrangeiras (`idx_itens_stock_code`, `idx_itens_invoice_no`, `idx_pedidos_customer_id`), reduzindo o custo de consulta de varredura completa (`SCAN`) para busca indexada (`SEARCH`).
3. **Segurança na Aplicação:** Uso estrito de queries parametrizadas no driver `sqlite3`, neutralizando tentativas de injeção de código SQL em filtros dinâmicos.

---

## Como Executar Localmente

```powershell
# 1. Crie e ative o ambiente virtual
py -m venv venv
.\venv\Scripts\Activate.ps1

# 2. Instale as dependências
pip install -r requirements.txt

# 3. Gere e valide o banco de dados local
py src/criar_banco.py
py src/validar_banco.py

# 4. Execute os roteiros SQL de cada fase
py src/rodar_sql.py sql/01_consultas.sql
py src/rodar_sql.py sql/02_joins.sql
py src/rodar_sql.py sql/03_analitico.sql
py src/rodar_sql.py sql/04_otimizacao.sql

# 5. Teste a camada segura em Python
py src/acesso_seguro.py