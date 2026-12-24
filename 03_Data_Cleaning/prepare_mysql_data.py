import pandas as pd
from pathlib import Path


# ============================================================
# E-COMMERCE ANALYTICS
# PREPARE CLEANED DATA FOR MYSQL
# ============================================================

BASE_DIR = Path(__file__).resolve().parent

INPUT_FILE = BASE_DIR / "cleaned_data.xlsx"
OUTPUT_DIR = BASE_DIR / "mysql_ready"

OUTPUT_DIR.mkdir(exist_ok=True)


# ------------------------------------------------------------
# Sheets to export
# ------------------------------------------------------------

tables = [
    "Customers",
    "Products",
    "Orders",
    "Order_Items",
    "Payments",
    "Returns"
]


print("=" * 70)
print("PREPARING CLEANED DATA FOR MYSQL")
print("=" * 70)

print(f"\nInput file:")
print(INPUT_FILE)

print(f"\nOutput folder:")
print(OUTPUT_DIR)


# ------------------------------------------------------------
# Read Excel workbook
# ------------------------------------------------------------

excel_file = pd.ExcelFile(INPUT_FILE)

print("\nSheets found:")
print(excel_file.sheet_names)


# ------------------------------------------------------------
# Export each cleaned sheet as CSV
# ------------------------------------------------------------

for table in tables:

    if table not in excel_file.sheet_names:
        raise ValueError(
            f"Required sheet '{table}' was not found in cleaned_data.xlsx"
        )

    df = pd.read_excel(INPUT_FILE, sheet_name=table)

    output_file = OUTPUT_DIR / f"{table}.csv"

    df.to_csv(
        output_file,
        index=False,
        encoding="utf-8-sig"
    )

    print(
        f"\nPASS | {table:<15} | "
        f"Rows: {len(df):>8,} | "
        f"Columns: {len(df.columns):>2} | "
        f"Created: {output_file.name}"
    )


# ------------------------------------------------------------
# Final validation
# ------------------------------------------------------------

print("\n" + "=" * 70)
print("MYSQL-READY DATA PREPARATION COMPLETE")
print("=" * 70)

print("\nFiles created:")

for table in tables:
    file_path = OUTPUT_DIR / f"{table}.csv"

    if file_path.exists():
        print(f"PASS | {file_path.name}")
    else:
        print(f"FAIL | {file_path.name}")

print("\nCleaned Excel file was NOT modified.")
print("Raw CSV files were NOT modified.")