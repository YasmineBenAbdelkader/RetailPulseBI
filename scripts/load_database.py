
import sqlite3
import pandas as pd
from pathlib import Path

# Project paths
BASE_DIR = Path(__file__).resolve().parents[1]

DATA_DIR = BASE_DIR / "data" / "raw"
SQL_DIR = BASE_DIR / "sql"
DB_DIR = BASE_DIR / "database"

DB_DIR.mkdir(parents=True, exist_ok=True)

DB_PATH = DB_DIR / "retailpulse.db"
SCHEMA_PATH = SQL_DIR / "schema.sql"

# CSV files
files = {
    "DimProduct": "products.csv",
    "DimCustomer": "customers.csv",
    "DimRegion": "regions.csv",
    "DimDate": "dates.csv",
    "FactSales": "sales.csv"
}

print("RETAILPULSE BI - DATABASE LOADING")
print("=" * 45)

# Connect to SQLite
connection = sqlite3.connect(DB_PATH)

try:
    connection.execute("PRAGMA foreign_keys = ON")

    # Create database schema
    schema = SCHEMA_PATH.read_text(encoding="utf-8")
    connection.executescript(schema)

    # Load datasets in dependency order
    for table_name, filename in files.items():

        df = pd.read_csv(DATA_DIR / filename)

        # Rename the date column to match the SQL schema
        if table_name == "DimDate":
            df = df.rename(columns={"Date": "DateValue"})

        df.to_sql(
            table_name,
            connection,
            if_exists="append",
            index=False
        )

        print(f"{table_name}: {len(df)} records inserted")

    # Validate database
    connection.commit()

    print("\nDATABASE TABLE COUNTS")
    print("-" * 45)

    for table_name in files:
        count = connection.execute(
            f"SELECT COUNT(*) FROM {table_name}"
        ).fetchone()[0]

        print(f"{table_name}: {count}")

    # Foreign key validation
    foreign_key_errors = connection.execute(
        "PRAGMA foreign_key_check"
    ).fetchall()

    print("\nForeign key errors:", len(foreign_key_errors))

    integrity = connection.execute(
        "PRAGMA integrity_check"
    ).fetchone()[0]

    print("Database integrity:", integrity)

    print("\nDATABASE CREATED SUCCESSFULLY!")

except Exception as error:
    connection.rollback()
    print("ERROR:", error)
    raise

finally:
    connection.close()

print(f"\nDatabase location: {DB_PATH}")
