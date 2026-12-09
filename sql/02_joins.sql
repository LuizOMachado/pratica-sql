-- Consulta 1: Cruzando 3 tabelas (itens_pedido + pedidos + produtos) com INNER JOIN
SELECT
    pr.stock_code,
    pr.descricao,
    SUM(i.quantidade) AS unidades_vendidas,
    ROUND(SUM(i.quantidade * i.preco_unitario), 2) AS faturamento
FROM itens_pedido i
INNER JOIN pedidos p ON i.invoice_no = p.invoice_no
INNER JOIN produtos pr ON i.stock_code = pr.stock_code
WHERE p.cancelado = 0
GROUP BY pr.stock_code, pr.descricao
ORDER BY faturamento DESC
LIMIT 10;

-- Consulta 2: A armadilha do INNER JOIN na tabela clientes (perde pedidos com customer_id NULL)
SELECT
    'INNER JOIN (só identificados)' AS tipo_juncao,
    COUNT(DISTINCT p.invoice_no) AS pedidos_validos,
    ROUND(SUM(i.quantidade * i.preco_unitario), 2) AS faturamento_total
FROM pedidos p
INNER JOIN itens_pedido i ON p.invoice_no = i.invoice_no
INNER JOIN clientes c ON p.customer_id = c.customer_id
WHERE p.cancelado = 0;

-- Consulta 3: A solução com LEFT JOIN na tabela clientes (preserva 100% das vendas)
SELECT
    'LEFT JOIN (todos os pedidos)' AS tipo_juncao,
    COUNT(DISTINCT p.invoice_no) AS pedidos_validos,
    ROUND(SUM(i.quantidade * i.preco_unitario), 2) AS faturamento_total
FROM pedidos p
INNER JOIN itens_pedido i ON p.invoice_no = i.invoice_no
LEFT JOIN clientes c ON p.customer_id = c.customer_id
WHERE p.cancelado = 0;

-- Consulta 4: Tratando nulos com COALESCE após o LEFT JOIN
SELECT
    COALESCE(c.pais_principal, 'Sem Cadastro') AS origem_cliente,
    COUNT(DISTINCT p.invoice_no) AS total_pedidos,
    ROUND(SUM(i.quantidade * i.preco_unitario), 2) AS faturamento
FROM pedidos p
INNER JOIN itens_pedido i ON p.invoice_no = i.invoice_no
LEFT JOIN clientes c ON p.customer_id = c.customer_id
WHERE p.cancelado = 0
GROUP BY origem_cliente
ORDER BY faturamento DESC
LIMIT 10;

-- Consulta 5: Ranking dos 10 maiores clientes identificados (clientes + pedidos + itens_pedido)
SELECT
    c.customer_id,
    c.pais_principal,
    COUNT(DISTINCT p.invoice_no) AS qtd_pedidos,
    SUM(i.quantidade) AS total_itens,
    ROUND(SUM(i.quantidade * i.preco_unitario), 2) AS total_gasto
FROM clientes c
INNER JOIN pedidos p ON c.customer_id = p.customer_id
INNER JOIN itens_pedido i ON p.invoice_no = i.invoice_no
WHERE p.cancelado = 0
GROUP BY c.customer_id, c.pais_principal
ORDER BY total_gasto DESC
LIMIT 10;

-- Consulta 6: Top 5 produtos mais vendidos na Alemanha (pedidos + itens_pedido + produtos)
SELECT
    pr.stock_code,
    pr.descricao,
    SUM(i.quantidade) AS unidades_vendidas
FROM itens_pedido i
INNER JOIN pedidos p ON i.invoice_no = p.invoice_no
INNER JOIN produtos pr ON i.stock_code = pr.stock_code
WHERE p.cancelado = 0
  AND p.pais_entrega = 'Germany'
GROUP BY pr.stock_code, pr.descricao
ORDER BY unidades_vendidas DESC
LIMIT 5;

-- Consulta 7: Produtos mais vendidos sem cliente identificado (pedidos + itens_pedido + produtos)
SELECT
    pr.stock_code,
    pr.descricao,
    ROUND(SUM(i.quantidade * i.preco_unitario), 2) AS faturamento
FROM itens_pedido i
INNER JOIN pedidos p ON i.invoice_no = p.invoice_no
INNER JOIN produtos pr ON i.stock_code = pr.stock_code
WHERE p.cancelado = 0
  AND p.customer_id IS NULL
GROUP BY pr.stock_code, pr.descricao
ORDER BY faturamento DESC
LIMIT 5;



