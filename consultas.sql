-- Consulta 1: Classificação condicional (CASE WHEN) e contagem de nulos (IS NULL)
SELECT
    CASE
        WHEN cancelado = 1 THEN 'Cancelado'
        ELSE 'Válido'
    END AS status_pedido,
    COUNT(*) AS total_pedidos,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS sem_cliente_identificado
FROM pedidos
GROUP BY cancelado;

-- Consulta 2: Filtros antes (WHERE) e depois do agrupamento (HAVING)
SELECT
    pais_entrega,
    COUNT(*) AS total_pedidos
FROM pedidos
WHERE cancelado = 0
  AND pais_entrega != 'United Kingdom'
GROUP BY pais_entrega
HAVING COUNT(*) > 100
ORDER BY total_pedidos DESC
LIMIT 10;

-- Consulta 3: Manipulação de texto/data com SUBSTR para série mensal
SELECT
    SUBSTR(data_pedido, 1, 7) AS ano_mes,
    COUNT(*) AS pedidos_validos
FROM pedidos
WHERE cancelado = 0
GROUP BY ano_mes
ORDER BY ano_mes ASC;

-- Consulta 4: Agregações financeiras em itens_pedido
SELECT
    stock_code,
    SUM(quantidade) AS unidades_vendidas,
    ROUND(AVG(preco_unitario), 2) AS preco_medio,
    ROUND(SUM(quantidade * preco_unitario), 2) AS faturamento
FROM itens_pedido
WHERE quantidade > 0
GROUP BY stock_code
HAVING faturamento > 50000
ORDER BY faturamento DESC;

-- Consulta 5: Filtro de produtos com descrição específica
SELECT
    stock_code,
    descricao
    
FROM produtos 
WHERE descricao LIKE '%CHRISTMAS%';

-- Consulta 6: Contagem de cancelamentos por país com limite
SELECT
    pais_entrega,
    COUNT(*) AS total_cancelamentos
FROM pedidos
WHERE cancelado = 1
GROUP BY pais_entrega
HAVING COUNT(*) > 10
ORDER BY total_cancelamentos DESC
LIMIT 5;

