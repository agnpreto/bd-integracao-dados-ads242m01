import os
from getpass import getpass
from pathlib import Path
from numbers import Real
from datetime import datetime, timedelta

import pandas as pd
import psycopg2
from psycopg2 import sql

# ==========================================
# 1. CONFIGURACOES
# ==========================================

ARQUIVO = (
    Path(__file__).resolve().parent.parent
    / "dados"
    / "base_teste.xlsx"
)

DB = {
    "host": "localhost",
    "port": 5433,
    "database": "integracao_dados",
    "user": "postgres",
    "password": os.getenv("PGPASSWORD") or getpass(
        "Digite a senha do PostgreSQL: "
    )
}

# ==========================================
# 2. TRATAMENTO DOS DADOS
# ==========================================

def excel_para_data(valor):
    if pd.isna(valor):
        return None

    if isinstance(valor, Real):
        return (
            datetime(1899, 12, 30)
            + timedelta(days=float(valor))
        ).date()

    return pd.to_datetime(valor).date()


def tratar_valor(valor):
    if pd.isna(valor):
        return None

    if isinstance(valor, str):
        return valor.strip()

    if hasattr(valor, "item"):
        return valor.item()

    return valor


# ==========================================
# 3. CHAVES PRIMARIAS
# ==========================================

CHAVES = {
    "fornecedor": [
        "idfornecedor"
    ],
    "produtos_filial": [
        "filial_id", "produto_id"
    ],
    "pedido_compra": [
        "pedido_id", "produto_id", "item"
    ],
    "entradas_mercadoria": [
        "ordem_compra", "item",
        "produto_id", "nro_nfe"
    ],
    "venda": [
        "filial_id", "venda_id",
        "data_emissao", "produto_id",
        "item", "horariomov"
    ]
}

# ==========================================
# 4. PREPARACAO DA PLANILHA
# ==========================================

def preparar_dados(tabela):
    df = pd.read_excel(
        ARQUIVO,
        sheet_name=tabela
    )

    df.columns = df.columns.str.strip()

    # Ignora colunas sem cabecalho definido
    df = df.loc[:, ~df.columns.str.startswith(
        "Unnamed:"
    )].copy()

    if tabela == "produtos_filial":
        df = df.rename(columns={
            "idproduto": "produto_id"
        })

    if tabela == "pedido_compra":
        df["qtde_pendente"] = (
            df["qtde_pedida"]
            - df["qtde_entregue"].fillna(0)
        )

    return df


# ==========================================
# 5. IMPORTACAO
# ==========================================

def importar_tabela(conn, tabela):
    df = preparar_dados(tabela)

    inseridos = 0
    ignorados = 0
    erros = 0

    colunas = list(df.columns)

    comando = sql.SQL("""
        INSERT INTO public.{} ({})
        VALUES ({})
        ON CONFLICT ({}) DO NOTHING
    """).format(
        sql.Identifier(tabela),
        sql.SQL(", ").join(
            map(sql.Identifier, colunas)
        ),
        sql.SQL(", ").join(
            sql.Placeholder() for _ in colunas
        ),
        sql.SQL(", ").join(
            map(sql.Identifier, CHAVES[tabela])
        )
    )

    with conn.cursor() as cur:

        for indice, row in df.iterrows():

            cur.execute("SAVEPOINT registro")

            try:
                valores = []

                for coluna in colunas:
                    valor = row[coluna]

                    if coluna.startswith("data_"):
                        valor = excel_para_data(valor)
                    else:
                        valor = tratar_valor(valor)

                    valores.append(valor)

                cur.execute(comando, valores)

                if cur.rowcount == 1:
                    inseridos += 1
                else:
                    ignorados += 1

            except Exception as e:
                cur.execute(
                    "ROLLBACK TO SAVEPOINT registro"
                )

                erros += 1

                print(
                    f"Erro em {tabela}, "
                    f"linha {indice + 2}: {e}"
                )

            finally:
                cur.execute(
                    "RELEASE SAVEPOINT registro"
                )

    conn.commit()

    print(f"\nTabela: {tabela}")
    print(f"Registros na planilha: {len(df)}")
    print(f"Inseridos: {inseridos}")
    print(f"Ignorados: {ignorados}")
    print(f"Erros: {erros}")

    return inseridos, ignorados, erros


# ==========================================
# 6. EXECUCAO PRINCIPAL
# ==========================================

def main():

    tabelas = [
        "fornecedor",
        "produtos_filial",
        "pedido_compra",
        "entradas_mercadoria",
        "venda"
    ]

    total_inseridos = 0
    total_ignorados = 0
    total_erros = 0

    print("Conectando ao PostgreSQL...")

    conn = psycopg2.connect(**DB)

    try:
        print("Conexao estabelecida!")

        for tabela in tabelas:

            inseridos, ignorados, erros = (
                importar_tabela(conn, tabela)
            )

            total_inseridos += inseridos
            total_ignorados += ignorados
            total_erros += erros

        print("\n" + "=" * 45)
        print("RELATORIO FINAL DA IMPORTACAO")
        print("=" * 45)

        print(f"Total inserido: {total_inseridos}")
        print(f"Total ignorado: {total_ignorados}")
        print(f"Total de erros: {total_erros}")

        if total_erros == 0:
            print("Importacao concluida sem erros!")
        else:
            print("Importacao concluida com erros.")

    finally:
        conn.close()


if __name__ == "__main__":
    main()