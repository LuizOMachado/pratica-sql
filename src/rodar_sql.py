from pathlib import Path
import sqlite3
import sys
import pandas as pd

if len(sys.argv) < 2:
    print("Uso: py rodar_sql.py <arquivo.sql>")
    sys.exit(1)

arquivo_sql = sys.argv[1]

with open(arquivo_sql, "r", encoding="utf-8") as f:
    conteudo = f.read()

queries = [q.strip() for q in conteudo.split(";") if q.strip()]

conn = sqlite3.connect(str(Path(__file__).resolve().parent.parent / 'data' / 'ecommerce.db'))
cur = conn.cursor()

for i, query in enumerate(queries, start=1):
    print(f"\n=== CONSULTA {i} ===")
    cur.execute(query)
    if cur.description:
        colunas = [col[0] for col in cur.description]
        df_resultado = pd.DataFrame(cur.fetchall(), columns=colunas)
        print(df_resultado.to_string(index=False))
    else:
        conn.commit()
        print("Comando executado com sucesso.")

conn.close()