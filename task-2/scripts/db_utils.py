"""Reusable SQLAlchemy database utilities for SQLite analytics workflows."""

from pathlib import Path
from typing import Any, Mapping
import pandas as pd
from sqlalchemy import create_engine, event, text
from sqlalchemy.engine import Engine

TASK_ROOT = Path(__file__).resolve().parent.parent
DEFAULT_DB_PATH = TASK_ROOT / "data" / "superstore_analytics.db"


def get_engine(db_path: Path | str = DEFAULT_DB_PATH) -> Engine:
    """Create a SQLAlchemy Engine with SQLite foreign-key enforcement enabled."""
    resolved = Path(db_path).resolve()
    resolved.parent.mkdir(parents=True, exist_ok=True)
    engine = create_engine(f"sqlite:///{resolved}")

    @event.listens_for(engine, "connect")
    def _set_sqlite_pragma(dbapi_connection: Any, _connection_record: Any) -> None:
        cursor = dbapi_connection.cursor()
        cursor.execute("PRAGMA foreign_keys=ON")
        cursor.close()

    return engine


def run_query(
    query: str,
    params: Mapping[str, Any] | None = None,
    db_path: Path | str = DEFAULT_DB_PATH,
) -> pd.DataFrame:
    """Execute a SELECT query and return results as a pandas DataFrame."""
    engine = get_engine(db_path)
    with engine.connect() as conn:
        return pd.read_sql(text(query), conn, params=params or {})


def run_sql_file(sql_path: Path | str, db_path: Path | str = DEFAULT_DB_PATH) -> list[pd.DataFrame]:
    """Execute all SELECT statements from a .sql file and return DataFrames for each."""
    raw_sql = Path(sql_path).read_text(encoding="utf-8")
    statements = [stmt.strip() for stmt in raw_sql.split(";") if stmt.strip()]
    engine = get_engine(db_path)
    results: list[pd.DataFrame] = []
    with engine.begin() as conn:
        for stmt in statements:
            lines = [line for line in stmt.splitlines() if not line.strip().startswith("--")]
            cleaned = "\n".join(lines).strip()
            if not cleaned:
                continue
            first_word = cleaned.split(maxsplit=1)[0].upper()
            if first_word in {"SELECT", "WITH", "PRAGMA"}:
                results.append(pd.read_sql(text(cleaned), conn))
            else:
                conn.execute(text(cleaned))
    return results


def execute_script(sql_path: Path | str, db_path: Path | str = DEFAULT_DB_PATH) -> None:
    """Execute DDL/DML statements in a .sql script via SQLite raw connection."""
    raw_sql = Path(sql_path).read_text(encoding="utf-8")
    engine = get_engine(db_path)
    raw_conn = engine.raw_connection()
    try:
        raw_conn.executescript(raw_sql)
        raw_conn.commit()
    finally:
        raw_conn.close()


def list_tables_and_views(db_path: Path | str = DEFAULT_DB_PATH) -> pd.DataFrame:
    """List all user tables and views in the SQLite database."""
    query = """
        SELECT type, name
        FROM sqlite_master
        WHERE type IN ('table', 'view')
          AND name NOT LIKE 'sqlite_%'
        ORDER BY type, name;
    """
    return run_query(query, db_path=db_path)


def get_table_counts(db_path: Path | str = DEFAULT_DB_PATH) -> pd.DataFrame:
    """Return row counts for every table and view in the database."""
    objects = list_tables_and_views(db_path)
    rows = []
    engine = get_engine(db_path)
    with engine.connect() as conn:
        for _, obj in objects.iterrows():
            cnt = conn.execute(text(f'SELECT COUNT(*) FROM "{obj["name"]}"')).scalar_one()
            rows.append({"object_type": obj["type"], "name": obj["name"], "row_count": cnt})
    return pd.DataFrame(rows)
