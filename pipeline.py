import csv
import sqlite3
from pathlib import Path
from typing import Dict, Any


ROOT = Path(__file__).resolve().parent

DB_PATH = ROOT / "data" / "contacts.db"
SCHEMA_SQL = ROOT / "sql" / "01_schema.sql"
TRANSFORM_SQL = ROOT / "sql" / "02_transform.sql"
REPORTS_SQL = ROOT / "sql" / "03_reports.sql"
CSV_PATH = ROOT / "data" / "contacts_raw.csv"


def run_sql(conn: sqlite3.Connection, path: Path) -> None:
    conn.executescript(path.read_text(encoding="utf-8"))


def main() -> None:
    (ROOT / "data").mkdir(exist_ok=True)

    if DB_PATH.exists():
        DB_PATH.unlink()

    conn = sqlite3.connect(DB_PATH)
    conn.execute("PRAGMA foreign_keys = ON;")

    # 1) Schema
    run_sql(conn, SCHEMA_SQL)

    # 2) Import CSV -> contacts_raw
    conn.execute("delete from contacts_raw;")

    with CSV_PATH.open(newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f)

        rows = []
        for r in reader:
            r: Dict[str, Any]  # PyCharm type hint
            rows.append(
                (
                    r["first_name"],
                    r["last_name"],
                    r["email"],
                    r["company"],
                    r["title"],
                    r["source"],
                )
            )

    conn.executemany(
        """
        insert into contacts_raw (first_name, last_name, email, company, title, source)
        values (?, ?, ?, ?, ?, ?);
        """,
        rows,
    )

    # 3) Transform + quality checks
    conn.execute("delete from contacts;")  # deterministic rerun
    run_sql(conn, TRANSFORM_SQL)

    # 4) Reports (views or selects)
    run_sql(conn, REPORTS_SQL)

    conn.commit()

    contacts = conn.execute("select count(*) from contacts;").fetchone()[0]
    issues = conn.execute("select count(*) from quality_issues;").fetchone()[0]

    print("✅ Done")
    print(f"DB: {DB_PATH}")
    print(f"Imported raw rows: {len(rows)}")
    print(f"Contacts: {contacts}")
    print(f"Quality issues: {issues}")

    conn.close()


if __name__ == "__main__":
    main()