-- Consulta 1: CTE (WITH) para segmentar clientes por faixa de gasto
WITH gasto_por_cliente AS (
    SELECT
        c.customer_id,
        c.pais_principal,
        COUNT(DISTINCT p.invoice_no) AS total_pedidos,
        ROUND(SUM(i.quantidade * i.preco_unitario), 2) AS total_gasto
    FROM clientes c
    INNER JOIN pedidos p ON c.customer_id = p.customer_id
    INNER JOIN itens_pedido i ON p.invoice_no = i.invoice_no
    WHERE p.cancelado = 0
    GROUP BY c.customer_id, c.pais_principal
)
SELECT
    CASE
        WHEN total_gasto >= 10000 THEN 'VIP (>= 10k)'
        WHEN total_gasto >= 1000 THEN 'Recorrente (1k - 10k)'
        ELSE 'Ocasional (< 1k)'
    END AS segmento,
    COUNT(*) AS qtd_clientes,
    ROUND(AVG(total_gasto), 2) AS gasto_medio_segmento
FROM gasto_por_cliente
GROUP BY segmento
ORDER BY gasto_medio_segmento DESC;

-- Consulta 2: Faturamento acumulado (Running Total) ao longo dos meses com SUM() OVER()
WITH faturamento_mensal AS (
    SELECT
        SUBSTR(p.data_pedido, 1, 7) AS ano_mes,
        ROUND(SUM(i.quantidade * i.preco_unitario), 2) AS receita_mes
    FROM pedidos p
    INNER JOIN itens_pedido i ON p.invoice_no = i.invoice_no
    WHERE p.cancelado = 0
    GROUP BY ano_mes
)
SELECT
    ano_mes,
    receita_mes,
    ROUND(SUM(receita_mes) OVER (ORDER BY ano_mes ASC), 2) AS receita_acumulada
FROM faturamento_mensal
ORDER BY ano_mes ASC;

-- Consulta 3: Comparação mês contra mês anterior (MoM) com LAG()
WITH faturamento_mensal AS (
    SELECT
        SUBSTR(p.data_pedido, 1, 7) AS ano_mes,
        ROUND(SUM(i.quantidade * i.preco_unitario), 2) AS receita_mes
    FROM pedidos p
    INNER JOIN itens_pedido i ON p.invoice_no = i.invoice_no
    WHERE p.cancelado = 0
    GROUP BY ano_mes
)
SELECT
    ano_mes,
    receita_mes,
    LAG(receita_mes) OVER (ORDER BY ano_mes ASC) AS mes_anterior,
    ROUND(
        (receita_mes - LAG(receita_mes) OVER (ORDER BY ano_mes ASC))
        / LAG(receita_mes) OVER (ORDER BY ano_mes ASC) * 100,
    2) AS variacao_pct
FROM faturamento_mensal
ORDER BY ano_mes ASC;

-- Consulta 4: Top 3 produtos DENTRO de cada país com RANK() OVER (PARTITION BY ...)
WITH vendas_pais_produto AS (
    SELECT
        p.pais_entrega,
        pr.stock_code,
        pr.descricao,
        ROUND(SUM(i.quantidade * i.preco_unitario), 2) AS faturamento
    FROM pedidos p
    INNER JOIN itens_pedido i ON p.invoice_no = i.invoice_no
    INNER JOIN produtos pr ON i.stock_code = pr.stock_code
    WHERE p.cancelado = 0
      AND p.pais_entrega IN ('Germany', 'France', 'EIRE')
    GROUP BY p.pais_entrega, pr.stock_code, pr.descricao
),
ranking_produtos AS (
    SELECT
        pais_entrega,
        stock_code,
        descricao,
        faturamento,
        RANK() OVER (PARTITION BY pais_entrega ORDER BY faturamento DESC) AS posicao
    FROM vendas_pais_produto
)
SELECT
    pais_entrega,
    posicao,
    stock_code,
    descricao,
    faturamento
FROM ranking_produtos
WHERE posicao <= 3
ORDER BY pais_entrega ASC, posicao ASC;


-- Consulta 5: Top 2 clientes por país (CTEs + RANK OVER PARTITION BY)
WITH gasto_clientes AS (
    SELECT
        c.pais_principal,
        c.customer_id,
        ROUND(SUM(i.quantidade * i.preco_unitario), 2) AS total_gasto
    FROM clientes c
    INNER JOIN pedidos p ON c.customer_id = p.customer_id
    INNER JOIN itens_pedido i ON p.invoice_no = i.invoice_no
    WHERE p.cancelado = 0
      AND c.pais_principal IN ('United Kingdom', 'Germany', 'France')
    GROUP BY c.pais_principal, c.customer_id
),
ranking_clientes AS (
    SELECT
        pais_principal,
        customer_id,
        total_gasto,
        RANK() OVER (PARTITION BY pais_principal ORDER BY total_gasto DESC) AS posicao
    FROM gasto_clientes
)
SELECT
    pais_principal,
    posicao,
    customer_id,
    total_gasto
FROM ranking_clientes
WHERE posicao <= 2
ORDER BY pais_principal ASC, posicao ASC;

-- Consulta 6: Volume acumulado de pedidos ao longo dos meses
WITH pedidos_mensais AS (
    SELECT
        SUBSTR(data_pedido, 1, 7) AS ano_mes,
        COUNT(*) AS total_pedidos
    FROM pedidos
    WHERE cancelado = 0
    GROUP BY ano_mes
)
SELECT
    ano_mes,
    total_pedidos,
    SUM(total_pedidos) OVER (ORDER BY ano_mes ASC) AS pedidos_acumulados
FROM pedidos_mensais
ORDER BY ano_mes ASC;