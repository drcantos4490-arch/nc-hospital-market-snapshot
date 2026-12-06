"""Phase 3: Transform.

Runs the SQL files in sql/ against data/warehouse.duckdb, in this order:
  1. sql/staging/*.sql  -> views in the `staging` schema (rename + cast)
  2. sql/marts/*.sql    -> tables in the `marts` schema (star schema for Power BI)
  3. sql/checks/*.sql   -> data quality checks; each returns its bad rows, zero rows = PASS
  4. exports each mart to data/marts/<table>.parquet (only if every check passed)
Files in each folder run in name order (01_, 02_, ...). Run from the repo folder:

    python pipeline\\run_sql.py
"""

from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parent.parent
DB_PATH = ROOT / "data" / "warehouse.duckdb"
SQL_DIR = ROOT / "sql"
PARQUET_DIR = ROOT / "data" / "marts"
MART_TABLES = ["dim_hospital", "dim_drg", "fact_inpatient_drg"]


def run_folder(con, folder):
    """Run every .sql file in sql/<folder>/, in name order.

    The file name is printed before it runs, so if it fails, the last line names it.
    Staging views only run when a mart reads them, so a bad value in a seed or raw
    table shows up as an error while running a marts/ file.
    """
    for path in sorted((SQL_DIR / folder).glob("*.sql")):
        print(f"  running {folder}/{path.name}")
        con.execute(path.read_text(encoding="utf-8"))


def run_checks(con):
    """Run every check. A check passes when its query returns no rows. Stop if any fail."""
    failed = []
    for path in sorted((SQL_DIR / "checks").glob("*.sql")):
        result = con.execute(path.read_text(encoding="utf-8"))
        bad_rows = result.fetchall()
        if not bad_rows:
            print(f"  PASS  {path.name}")
            continue
        failed.append(path.name)
        column_names = [column[0] for column in result.description]
        print(f"  FAIL  {path.name}: {len(bad_rows)} bad row(s). First few:")
        print(f"        {column_names}")
        for row in bad_rows[:10]:
            print(f"        {row}")
    if failed:
        raise RuntimeError(f"Data quality checks failed: {', '.join(failed)}. Parquet files not written.")


def export_marts(con):
    """Write each mart table to data/marts/<table>.parquet and print its row count."""
    PARQUET_DIR.mkdir(parents=True, exist_ok=True)
    for table in MART_TABLES:
        path = (PARQUET_DIR / f"{table}.parquet").as_posix()
        con.execute(f"COPY marts.{table} TO '{path}' (FORMAT parquet)")
        rows = con.execute(f"SELECT COUNT(*) FROM read_parquet('{path}')").fetchone()[0]
        print(f"  data/marts/{table}.parquet: {rows:,} rows")


def main():
    print(f"Transforming in {DB_PATH} ...")
    con = duckdb.connect(str(DB_PATH))
    try:
        con.execute("CREATE SCHEMA IF NOT EXISTS staging")
        con.execute("CREATE SCHEMA IF NOT EXISTS marts")
        run_folder(con, "staging")
        run_folder(con, "marts")
        print("Checks:")
        run_checks(con)
        print("Exporting:")
        export_marts(con)
    finally:
        con.close()
    print("Done.")


if __name__ == "__main__":
    main()
