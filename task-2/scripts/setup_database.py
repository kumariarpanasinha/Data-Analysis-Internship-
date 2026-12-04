"""Create and populate the normalized Task 2 SQLite database from Task 1's cleaned CSV."""

from pathlib import Path
import sys
import pandas as pd

TASK_ROOT = Path(__file__).resolve().parent.parent
REPO_ROOT = TASK_ROOT.parent
sys.path.insert(0, str(TASK_ROOT / "scripts"))

from db_utils import DEFAULT_DB_PATH, execute_script, get_engine, get_table_counts  # noqa: E402

SOURCE_CSV = REPO_ROOT / "task-1" / "data" / "superstore_cleaned.csv"
SCHEMA_SQL = TASK_ROOT / "sql" / "01_schema_and_views.sql"


def populate_database(
    csv_path: Path = SOURCE_CSV,
    schema_path: Path = SCHEMA_SQL,
    db_path: Path = DEFAULT_DB_PATH,
) -> None:
    """Build normalized tables and views in SQLite and load cleaned Superstore data."""
    if not csv_path.exists():
        raise FileNotFoundError(f"Cleaned dataset not found at: {csv_path}")

    df = pd.read_csv(csv_path, dtype={"postal_code": str})
    df["is_profitable"] = df["is_profitable"].astype(int)

    # Recreate schema & views cleanly
    execute_script(schema_path, db_path=db_path)
    engine = get_engine(db_path)

    # 1. Customers
    customers_df = (
        df[["customer_id", "customer_name", "segment"]]
        .drop_duplicates()
        .sort_values("customer_id")
        .reset_index(drop=True)
    )
    customers_df.to_sql("customers", con=engine, if_exists="append", index=False)

    # 2. Locations
    locations_df = (
        df[["postal_code", "city", "state", "region", "country"]]
        .drop_duplicates()
        .sort_values(["region", "state", "city", "postal_code"])
        .reset_index(drop=True)
    )
    locations_df.to_sql("locations", con=engine, if_exists="append", index=False)
    locations_lookup = pd.read_sql(
        "SELECT location_id, postal_code, city, state, region, country FROM locations",
        con=engine,
    )

    # 3. Products
    products_df = (
        df[["product_id", "product_name", "category", "sub_category"]]
        .drop_duplicates()
        .sort_values(["category", "sub_category", "product_id", "product_name"])
        .reset_index(drop=True)
    )
    products_df.to_sql("products", con=engine, if_exists="append", index=False)
    products_lookup = pd.read_sql(
        "SELECT product_key, product_id, product_name, category, sub_category FROM products",
        con=engine,
    )

    # Map surrogate foreign keys onto order records
    enriched = df.merge(
        locations_lookup,
        on=["postal_code", "city", "state", "region", "country"],
        how="left",
        validate="many_to_one",
    ).merge(
        products_lookup,
        on=["product_id", "product_name", "category", "sub_category"],
        how="left",
        validate="many_to_one",
    )

    # 4. Orders
    orders_df = (
        enriched[
            [
                "order_id",
                "order_date",
                "ship_date",
                "ship_mode",
                "customer_id",
                "location_id",
                "order_year",
                "order_month",
                "order_year_month",
                "order_quarter",
                "shipping_days",
            ]
        ]
        .drop_duplicates(subset=["order_id"])
        .sort_values(["order_date", "order_id"])
        .reset_index(drop=True)
    )
    orders_df.to_sql("orders", con=engine, if_exists="append", index=False)

    # 5. Order Items
    order_items_df = (
        enriched[
            [
                "row_id",
                "order_id",
                "product_key",
                "sales",
                "quantity",
                "discount",
                "profit",
                "profit_margin",
                "is_profitable",
            ]
        ]
        .sort_values("row_id")
        .reset_index(drop=True)
    )
    order_items_df.to_sql("order_items", con=engine, if_exists="append", index=False)

    print(f"Database created at: {db_path}")
    print("\nDatabase object counts:")
    print(get_table_counts(db_path).to_string(index=False))


if __name__ == "__main__":
    populate_database()
