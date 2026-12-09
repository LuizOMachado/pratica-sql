from pathlib import Path
import sqlite3
import pandas as pd

# 1. Extração e limpeza inicial do CSV
df = pd.read_csv(str(Path(__file__).resolve().parent.parent / 'data' / 'data.csv'), encoding="latin1")

# Mantém vendas válidas e cancelamentos (descarta preços zerados ou ajustes contábeis)
df_valido = df[(df["UnitPrice"] > 0) & (df["Quantity"] != 0)].copy()
df_valido["InvoiceNo"] = df_valido["InvoiceNo"].astype(str).str.strip()
df_valido["StockCode"] = df_valido["StockCode"].astype(str).str.strip()
df_valido["Description"] = df_valido["Description"].fillna("Sem descrição").str.strip()
df_valido["Country"] = df_valido["Country"].str.strip()
df_valido["InvoiceDate"] = pd.to_datetime(df_valido["InvoiceDate"]).dt.strftime("%Y-%m-%d %H:%M:%S")

# 2. Preparação dos DataFrames normalizados (garantindo chaves únicas)
clientes_df = (
    df_valido.dropna(subset=["CustomerID"])
    .assign(customer_id=lambda x: x["CustomerID"].astype(int))
    .groupby("customer_id", as_index=False)
    .agg(pais_principal=("Country", "first"))
)

produtos_df = (
    df_valido.groupby("StockCode", as_index=False)
    .agg(descricao=("Description", "first"))
    .rename(columns={"StockCode": "stock_code"})
)

pedidos_df = (
    df_valido.groupby("InvoiceNo", as_index=False)
    .agg(
        customer_id=("CustomerID", "first"),
        data_pedido=("InvoiceDate", "first"),
        pais_entrega=("Country", "first"),
    )
    .rename(columns={"InvoiceNo": "invoice_no"})
)
pedidos_df["cancelado"] = pedidos_df["invoice_no"].str.startswith("C").astype(int)

itens_df = df_valido[["InvoiceNo", "StockCode", "Quantity", "UnitPrice"]].rename(
    columns={
        "InvoiceNo": "invoice_no",
        "StockCode": "stock_code",
        "Quantity": "quantidade",
        "UnitPrice": "preco_unitario",
    }
)

# 3. Criação do banco SQLite e definição das tabelas (DDL)
conn = sqlite3.connect(str(Path(__file__).resolve().parent.parent / 'data' / 'ecommerce.db'))
conn.execute("PRAGMA foreign_keys = ON;")

conn.executescript("""
DROP TABLE IF EXISTS itens_pedido;
DROP TABLE IF EXISTS pedidos;
DROP TABLE IF EXISTS produtos;
DROP TABLE IF EXISTS clientes;

CREATE TABLE clientes (
    customer_id INTEGER PRIMARY KEY,
    pais_principal TEXT NOT NULL
);

CREATE TABLE produtos (
    stock_code TEXT PRIMARY KEY,
    descricao TEXT NOT NULL
);

CREATE TABLE pedidos (
    invoice_no TEXT PRIMARY KEY,
    customer_id INTEGER,
    data_pedido TEXT NOT NULL,
    pais_entrega TEXT NOT NULL,
    cancelado INTEGER NOT NULL DEFAULT 0 CHECK (cancelado IN (0, 1)),
    FOREIGN KEY (customer_id) REFERENCES clientes(customer_id)
);

CREATE TABLE itens_pedido (
    item_id INTEGER PRIMARY KEY AUTOINCREMENT,
    invoice_no TEXT NOT NULL,
    stock_code TEXT NOT NULL,
    quantidade INTEGER NOT NULL CHECK (quantidade != 0),
    preco_unitario REAL NOT NULL CHECK (preco_unitario > 0),
    FOREIGN KEY (invoice_no) REFERENCES pedidos(invoice_no),
    FOREIGN KEY (stock_code) REFERENCES produtos(stock_code)
);
""")

# 4. Carga dos dados respeitando a ordem das chaves estrangeiras
clientes_df.to_sql("clientes", conn, if_exists="append", index=False)
produtos_df.to_sql("produtos", conn, if_exists="append", index=False)
pedidos_df.to_sql("pedidos", conn, if_exists="append", index=False)
itens_df.to_sql("itens_pedido", conn, if_exists="append", index=False)

conn.commit()
conn.close()
print("Banco ecommerce.db criado com sucesso!")