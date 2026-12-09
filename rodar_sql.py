import sqlite3
import sys
import pandas as pd

if len(sys.argv) < 2:
    print("Uso: python rodar_sql.py <arquivo.sql>")
    sys.exit(1)

arquivo_sql = sys.argv[1]

with open(arquivo_sql, "r", encoding="utf-8") as f:
    conteudo = f.read()

queries = [q.strip() for q in conteudo.split(";") if q.strip()]

conn = sqlite3.connect("ecommerce.db")

for i, query in enumerate(queries, start=1):
    print(f"\n=== CONSULTA {i} ===")
    df_resultado = pd.read_sql_query(query, conn)
    print(df_resultado.to_string(index=False))

conn.close()