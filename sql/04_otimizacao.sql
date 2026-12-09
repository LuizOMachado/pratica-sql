-- Consulta 1: Plano de execução ANTES do índice (lê todas as 539 mil linhas: SCAN)
EXPLAIN QUERY PLAN
SELECT * FROM itens_pedido WHERE stock_code = '85123A';

-- Consulta 2: Criando índices nas chaves estrangeiras e colunas de filtro frequente
CREATE INDEX IF NOT EXISTS idx_itens_stock_code ON itens_pedido(stock_code);
CREATE INDEX IF NOT EXISTS idx_itens_invoice_no ON itens_pedido(invoice_no);
CREATE INDEX IF NOT EXISTS idx_pedidos_customer_id ON pedidos(customer_id);
CREATE INDEX IF NOT EXISTS idx_pedidos_pais_cancelado ON pedidos(pais_entrega, cancelado);

-- Consulta 3: Plano de execução DEPOIS do índice (vai direto ao registro: SEARCH USING INDEX)
EXPLAIN QUERY PLAN
SELECT * FROM itens_pedido WHERE stock_code = '85123A';

-- Consulta 4: Criando uma VIEW para encapsular os JOINs e o filtro de vendas válidas
DROP VIEW IF EXISTS vw_vendas_detalhadas;

CREATE VIEW vw_vendas_detalhadas AS
SELECT
    p.invoice_no,
    p.data_pedido,
    p.pais_entrega,
    p.customer_id,
    COALESCE(c.pais_principal, 'Sem Cadastro') AS pais_cliente,
    pr.stock_code,
    pr.descricao AS produto,
    i.quantidade,
    i.preco_unitario,
    ROUND(i.quantidade * i.preco_unitario, 2) AS valor_total
FROM itens_pedido i
INNER JOIN pedidos p ON i.invoice_no = p.invoice_no
INNER JOIN produtos pr ON i.stock_code = pr.stock_code
LEFT JOIN clientes c ON p.customer_id = c.customer_id
WHERE p.cancelado = 0;

-- Consulta 5: Usando a VIEW como se fosse uma tabela pronta
SELECT
    pais_entrega,
    COUNT(DISTINCT invoice_no) AS pedidos,
    ROUND(SUM(valor_total), 2) AS faturamento
FROM vw_vendas_detalhadas
GROUP BY pais_entrega
ORDER BY faturamento DESC
LIMIT 5;