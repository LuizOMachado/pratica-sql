from pathlib import Path
import sqlite3

conn = sqlite3.connect(str(Path(__file__).resolve().parent.parent / 'data' / 'ecommerce.db'))
conn.execute("PRAGMA foreign_keys = ON;")
cur = conn.cursor()

# 1. Contagem de registros por tabela
print("--- CONTAGEM DE LINHAS ---")
for tabela in ["clientes", "produtos", "pedidos", "itens_pedido"]:
    total = cur.execute(f"SELECT COUNT(*) FROM {tabela}").fetchone()[0]
    print(f"{tabela}: {total:,} registros")

# 2. Verificação de integridade referencial (deve retornar lista vazia [])
erros_fk = cur.execute("PRAGMA foreign_key_check;").fetchall()
print("\n--- INTEGRIDADE DE CHAVES ---")
print("Erros de chave estrangeira:", erros_fk)

# 3. Batimento financeiro e de pedidos (vendas válidas vs cancelamentos)
print("\n--- BATIMENTO FINANCEIRO ---")
resumo = cur.execute("""
    SELECT
        p.cancelado,
        COUNT(DISTINCT p.invoice_no) AS total_pedidos,
        COUNT(i.item_id) AS total_itens,
        ROUND(SUM(ABS(i.quantidade) * i.preco_unitario), 2) AS valor_total
    FROM pedidos p
    JOIN itens_pedido i ON p.invoice_no = i.invoice_no
    GROUP BY p.cancelado
""").fetchall()

for cancelado, pedidos, itens, valor in resumo:
    status = "Cancelados (1)" if cancelado == 1 else "Válidos (0)   "
    print(f"{status} -> Pedidos: {pedidos:,} | Itens: {itens:,} | Valor: £ {valor:,.2f}")

# 4. Teste prático da trava CHECK (deve bloquear preço zero)
print("\n--- TESTE DE TRAVA CHECK ---")
try:
    cur.execute("""
        INSERT INTO itens_pedido (invoice_no, stock_code, quantidade, preco_unitario)
        VALUES ('536365', '85123A', 1, 0.0)
    """)
    print("FALHA: O banco aceitou preço zero!")
except sqlite3.IntegrityError as erro:
    print(f"SUCESSO: O banco bloqueou a inserção inválida ({erro})")

conn.close()