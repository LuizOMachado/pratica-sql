from pathlib import Path
import sqlite3

DB_PATH = str(Path(__file__).resolve().parent.parent / 'data' / 'ecommerce.db')


def buscar_top_produtos_por_pais(pais: str, limite: int = 5) -> list[dict]:
    """Consulta segura usando parâmetros (?) contra SQL Injection."""
    query = """
        SELECT
            stock_code,
            produto,
            SUM(quantidade) AS unidades_vendidas,
            ROUND(SUM(valor_total), 2) AS faturamento
        FROM vw_vendas_detalhadas
        WHERE pais_entrega = ?
        GROUP BY stock_code, produto
        ORDER BY faturamento DESC
        LIMIT ?;
    """
    with sqlite3.connect(DB_PATH) as conn:
        conn.row_factory = sqlite3.Row
        cursor = conn.cursor()
        cursor.execute(query, (pais, limite))
        return [dict(linha) for linha in cursor.fetchall()]


def historico_cliente(customer_id: int) -> list[dict]:
    """Retorna o resumo de compras válidas de um cliente específico."""
    query = """
        SELECT
            customer_id,
            pais_cliente,
            COUNT(DISTINCT invoice_no) AS total_pedidos,
            SUM(quantidade) AS total_itens,
            ROUND(SUM(valor_total), 2) AS total_gasto
        FROM vw_vendas_detalhadas
        WHERE customer_id = ?
        GROUP BY customer_id, pais_cliente;
    """
    with sqlite3.connect(DB_PATH) as conn:
        conn.row_factory = sqlite3.Row
        cursor = conn.cursor()
        cursor.execute(query, (customer_id,))
        return [dict(linha) for linha in cursor.fetchall()]


def simular_sql_injection(entrada_maliciosa: str) -> list[dict]:
    """Demonstra que o placeholder (?) neutraliza tentativas de invasão."""
    query = "SELECT COUNT(*) AS total FROM pedidos WHERE pais_entrega = ?;"
    with sqlite3.connect(DB_PATH) as conn:
        conn.row_factory = sqlite3.Row
        cursor = conn.cursor()
        cursor.execute(query, (entrada_maliciosa,))
        return [dict(linha) for linha in cursor.fetchall()]


if __name__ == "__main__":
    print("--- TOP 5 PRODUTOS NA FRANÇA (CONSULTA SEGURA) ---")
    for item in buscar_top_produtos_por_pais("France", limite=5):
        print(item)

    print("\n--- HISTÓRICO DO CLIENTE 14646 ---")
    print(historico_cliente(14646))

    print("\n--- TESTE DE SEGURANÇA CONTRA SQL INJECTION ---")
    ataque = "France' OR '1'='1"
    print(f"Entrada simulada: {ataque}")
    print("Resultado retornado pelo banco:", simular_sql_injection(ataque))