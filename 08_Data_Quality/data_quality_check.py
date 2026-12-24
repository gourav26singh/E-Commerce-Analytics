import pandas as pd
import os

# =================================================
# SETTINGS
# =================================================

DATA_FOLDER = os.path.join(
    os.path.dirname(
        os.path.dirname(
            os.path.abspath(__file__)
        )
    ),
    "02_Raw_Data"
)

FILES = [
    "products.csv",
    "customers.csv",
    "orders.csv",
    "order_items.csv",
    "payments.csv",
    "returns.csv"
]

# =================================================
# PROFILE ALL FILES
# =================================================

all_reports = []

for file in FILES:

    file_path = os.path.join(
        DATA_FOLDER,
        file
    )

    df = pd.read_csv(file_path)

    print("\n" + "=" * 60)
    print(f"FILE: {file}")
    print("=" * 60)

    # Basic information
    print(f"Rows: {len(df):,}")
    print(f"Columns: {len(df.columns)}")

    # Missing values
    missing_values = df.isnull().sum().sum()

    print(f"Missing Values: {missing_values:,}")

    # Duplicate rows
    duplicate_rows = df.duplicated().sum()

    print(f"Duplicate Rows: {duplicate_rows:,}")

    # Column details
    print("\nColumn Details:")

    for column in df.columns:

        print(
            f"{column:<25}"
            f"{str(df[column].dtype):<15}"
            f"Missing: "
            f"{df[column].isnull().sum()}"
        )

    # Store summary
    all_reports.append({
        "file_name": file,
        "rows": len(df),
        "columns": len(df.columns),
        "missing_values": missing_values,
        "duplicate_rows": duplicate_rows
    })


# =================================================
# CREATE SUMMARY
# =================================================

summary_df = pd.DataFrame(all_reports)

print("\n\n")
print("=" * 70)
print("DATA QUALITY SUMMARY")
print("=" * 70)

print(
    summary_df.to_string(index=False)
)