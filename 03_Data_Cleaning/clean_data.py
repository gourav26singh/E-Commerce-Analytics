import pandas as pd
import os


# ============================================================
# PROJECT PATHS
# ============================================================

PROJECT_ROOT = os.path.dirname(
    os.path.dirname(
        os.path.abspath(__file__)
    )
)

RAW_FOLDER = os.path.join(
    PROJECT_ROOT,
    "02_Raw_Data"
)

OUTPUT_FOLDER = os.path.join(
    PROJECT_ROOT,
    "03_Data_Cleaning"
)

OUTPUT_FILE = os.path.join(
    OUTPUT_FOLDER,
    "cleaned_data.xlsx"
)


# ============================================================
# LOAD RAW DATA
# ============================================================

print("=" * 70)
print("E-COMMERCE DATA CLEANING & TRANSFORMATION")
print("=" * 70)

customers = pd.read_csv(
    os.path.join(RAW_FOLDER, "customers.csv")
)

products = pd.read_csv(
    os.path.join(RAW_FOLDER, "products.csv")
)

orders = pd.read_csv(
    os.path.join(RAW_FOLDER, "orders.csv")
)

order_items = pd.read_csv(
    os.path.join(RAW_FOLDER, "order_items.csv")
)

payments = pd.read_csv(
    os.path.join(RAW_FOLDER, "payments.csv")
)

returns = pd.read_csv(
    os.path.join(RAW_FOLDER, "returns.csv")
)


# ============================================================
# TEXT STANDARDIZATION FUNCTION
# ============================================================

def clean_text_columns(df):

    text_columns = df.select_dtypes(
        include=["object"]
    ).columns

    for column in text_columns:

        df[column] = (
            df[column]
            .astype("string")
            .str.strip()
        )

    return df


# ============================================================
# APPLY TEXT CLEANING
# ============================================================

customers = clean_text_columns(customers)

products = clean_text_columns(products)

orders = clean_text_columns(orders)

order_items = clean_text_columns(order_items)

payments = clean_text_columns(payments)

returns = clean_text_columns(returns)


# ============================================================
# DATA TYPE STANDARDIZATION
# ============================================================

# Customer
customers["phone"] = (
    customers["phone"]
    .astype("string")
)

customers["registration_date"] = pd.to_datetime(
    customers["registration_date"],
    errors="coerce"
)


# Orders
orders["order_date"] = pd.to_datetime(
    orders["order_date"],
    errors="coerce"
)

orders["delivery_date"] = pd.to_datetime(
    orders["delivery_date"],
    errors="coerce"
)


# Payments
payments["payment_date"] = pd.to_datetime(
    payments["payment_date"],
    errors="coerce"
)


# Returns
returns["return_date"] = pd.to_datetime(
    returns["return_date"],
    errors="coerce"
)


# ============================================================
# NUMERIC DATA TYPES
# ============================================================

products["cost_price"] = pd.to_numeric(
    products["cost_price"],
    errors="coerce"
)

products["selling_price"] = pd.to_numeric(
    products["selling_price"],
    errors="coerce"
)


order_items["quantity"] = pd.to_numeric(
    order_items["quantity"],
    errors="coerce"
)

order_items["unit_price"] = pd.to_numeric(
    order_items["unit_price"],
    errors="coerce"
)

order_items["discount"] = pd.to_numeric(
    order_items["discount"],
    errors="coerce"
)

order_items["total_amount"] = pd.to_numeric(
    order_items["total_amount"],
    errors="coerce"
)


payments["payment_amount"] = pd.to_numeric(
    payments["payment_amount"],
    errors="coerce"
)


returns["refund_amount"] = pd.to_numeric(
    returns["refund_amount"],
    errors="coerce"
)


# ============================================================
# ROUND MONETARY VALUES
# ============================================================

products["cost_price"] = (
    products["cost_price"].round(2)
)

products["selling_price"] = (
    products["selling_price"].round(2)
)

order_items["unit_price"] = (
    order_items["unit_price"].round(2)
)

order_items["discount"] = (
    order_items["discount"].round(4)
)

order_items["total_amount"] = (
    order_items["total_amount"].round(2)
)

payments["payment_amount"] = (
    payments["payment_amount"].round(2)
)

returns["refund_amount"] = (
    returns["refund_amount"].round(2)
)


# ============================================================
# DATA VALIDATION AFTER TRANSFORMATION
# ============================================================

print("\n")
print("-" * 70)
print("POST-CLEANING VALIDATION")
print("-" * 70)


print(
    f"Customers rows:     {len(customers):,}"
)

print(
    f"Products rows:      {len(products):,}"
)

print(
    f"Orders rows:        {len(orders):,}"
)

print(
    f"Order Items rows:   {len(order_items):,}"
)

print(
    f"Payments rows:      {len(payments):,}"
)

print(
    f"Returns rows:       {len(returns):,}"
)


# ============================================================
# NULL CHECK
# ============================================================

print("\nMissing values after cleaning:")

print(
    "\nCustomers:"
)

print(
    customers.isnull().sum()
)


print(
    "\nProducts:"
)

print(
    products.isnull().sum()
)


print(
    "\nOrders:"
)

print(
    orders.isnull().sum()
)


print(
    "\nOrder Items:"
)

print(
    order_items.isnull().sum()
)


print(
    "\nPayments:"
)

print(
    payments.isnull().sum()
)


print(
    "\nReturns:"
)

print(
    returns.isnull().sum()
)


# ============================================================
# EXPORT TO EXCEL
# ============================================================

with pd.ExcelWriter(
    OUTPUT_FILE,
    engine="openpyxl"
) as writer:

    customers.to_excel(
        writer,
        sheet_name="Customers",
        index=False
    )

    products.to_excel(
        writer,
        sheet_name="Products",
        index=False
    )

    orders.to_excel(
        writer,
        sheet_name="Orders",
        index=False
    )

    order_items.to_excel(
        writer,
        sheet_name="Order_Items",
        index=False
    )

    payments.to_excel(
        writer,
        sheet_name="Payments",
        index=False
    )

    returns.to_excel(
        writer,
        sheet_name="Returns",
        index=False
    )


# ============================================================
# COMPLETE
# ============================================================

print("\n")
print("=" * 70)
print("DATA CLEANING COMPLETED")
print("=" * 70)

print(
    f"\nClean dataset created at:\n{OUTPUT_FILE}"
)

print(
    "\nRaw CSV files were NOT modified."
)