"""Phase 2: Store.

Loads the raw JSON files from Phase 1, plus the hand-made seed CSVs in seeds/,
into DuckDB tables in the `raw` schema of data/warehouse.duckdb. Every column
is loaded as text (VARCHAR), exactly as it arrived; cleaning and type casting
happen in the SQL files in sql/ (Phase 3). Run from the repo folder:

    python pipeline\\load.py
"""

import json
from pathlib import Path

import duckdb

DATA_DIR = Path(__file__).resolve().parent.parent / "data"
RAW_DIR = DATA_DIR / "raw"
DB_PATH = DATA_DIR / "warehouse.duckdb"

# raw JSON file -> table it loads into (inside the `raw` schema)
TABLES = {
    "hospital_general_info.json": "hospital_general_info",
    "inpatient_provider_drg_2024.json": "inpatient_provider_drg_2024",
}

# Hand-made seed CSVs (seeds/) -> (table in `raw`, column names in the file)
SEEDS_DIR = Path(__file__).resolve().parent.parent / "seeds"
SEEDS = {
    "unc_health_hospitals.csv": ("unc_health_hospitals", ["ccn", "hospital_name", "relationship", "joined_year"]),
    "county_region.csv": ("county_region", ["county", "region"]),
}


def all_text_columns(records):
    """Build DuckDB's `columns` setting: every field name in the file, typed VARCHAR.

    DuckDB's read_json guesses types by default and has no "read everything as
    text" switch, so we list the columns ourselves. Example result:
    {'facility_id': 'VARCHAR', 'facility_name': 'VARCHAR', ...}
    """
    names = []
    for record in records:
        for name in record:
            if name not in names:
                names.append(name)
    return "{" + ", ".join(f"'{name}': 'VARCHAR'" for name in names) + "}"


def load_table(con, filename, table):
    """Replace raw.<table> with the contents of data/raw/<filename>, then check the row count."""
    path = RAW_DIR / filename
    records = json.loads(path.read_text(encoding="utf-8"))

    # CREATE OR REPLACE makes this safe to rerun: same table, never doubled rows.
    con.execute(f"""
        CREATE OR REPLACE TABLE raw.{table} AS
        SELECT *
        FROM read_json('{path.as_posix()}', format = 'array', columns = {all_text_columns(records)})
    """)

    table_rows = con.execute(f"SELECT COUNT(*) FROM raw.{table}").fetchone()[0]
    print(f"  raw.{table}: {table_rows:,} rows in table / {len(records):,} records in {filename}")
    if table_rows != len(records):
        raise RuntimeError(f"Row count mismatch for raw.{table}")


def load_seed(con, filename, table, columns):
    """Replace raw.<table> with the hand-made CSV seeds/<filename>, every column as text.

    We list the columns ourselves (instead of letting DuckDB guess) so the load
    still works while a seed has only its header row, and so codes stay text.
    """
    path = SEEDS_DIR / filename
    column_types = "{" + ", ".join(f"'{name}': 'VARCHAR'" for name in columns) + "}"
    con.execute(f"""
        CREATE OR REPLACE TABLE raw.{table} AS
        SELECT *
        FROM read_csv('{path.as_posix()}', header = true, delim = ',', columns = {column_types})
    """)
    table_rows = con.execute(f"SELECT COUNT(*) FROM raw.{table}").fetchone()[0]
    print(f"  raw.{table}: {table_rows:,} rows from seeds/{filename}")


def main():
    print(f"Loading into {DB_PATH} ...")
    con = duckdb.connect(str(DB_PATH))  # creates the file if it doesn't exist
    try:
        con.execute("CREATE SCHEMA IF NOT EXISTS raw")
        for filename, table in TABLES.items():
            load_table(con, filename, table)
        for filename, (table, columns) in SEEDS.items():
            load_seed(con, filename, table, columns)
    finally:
        con.close()
    print("Done.")


if __name__ == "__main__":
    main()
