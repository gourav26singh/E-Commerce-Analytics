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

CLEAN_FILE = os.path.join(
    PROJECT_ROOT,
    "03_Data_Cleaning",
    "cleaned_data.xlsx"
)


# ============================================================
# LOAD RAW DATA
# ============================================================

raw_customers = pd.read_csv(
    os.path.join(RAW_FOLDER, "customers.csv")
)

raw_products = pd.read_csv(
    os.path.join(RAW_FOLDER, "products.csv")
)

raw_orders = pd.read_csv(
    os.path.join(RAW_FOLDER, "orders.csv")
)

raw_order_items = pd.read_csv(
    os.path.join(RAW_FOLDER, "order_items.csv")
)

raw_payments = pd.read_csv(
    os.path.join(RAW_FOLDER, "payments.csv")
)

raw_returns = pd.read_csv(
    os.path.join(RAW_FOLDER, "returns.csv")
)


# ============================================================
# LOAD CLEAN DATA
# ============================================================

clean_customers = pd.read_excel(
    CLEAN_FILE,
    sheet_name="Customers"
)

clean_products = pd.read_excel(
    CLEAN_FILE,
    sheet_name="Products"
)

clean_orders = pd.read_excel(
    CLEAN_FILE,
    sheet_name="Orders"
)

clean_order_items = pd.read_excel(
    CLEAN_FILE,
    sheet_name="Order_Items"
)

clean_payments = pd.read_excel(
    CLEAN_FILE,
    sheet_name="Payments"
)

clean_returns = pd.read_excel(
    CLEAN_FILE,
    sheet_name="Returns"
)


# ============================================================
# HEADER
# ============================================================

print("\n")
print("=" * 75)
print("RAW vs CLEAN DATA RECONCILIATION")
print("=" * 75)


# ============================================================
# ROW COUNT RECONCILIATION
# ============================================================

print("\n")
print("-" * 75)
print("1. ROW COUNT RECONCILIATION")
print("-" * 75)


datasets = [
    ("Customers", raw_customers, clean_customers),
    ("Products", raw_products, clean_products),
    ("Orders", raw_orders, clean_orders),
    ("Order Items", raw_order_items, clean_order_items),
    ("Payments", raw_payments, clean_payments),
    ("Returns", raw_returns, clean_returns),
]


for name, raw, clean in datasets:

    difference = len(clean) - len(raw)

    status = "PASS" if difference == 0 else "CHECK"

    print(
        f"{status:<8} | "
        f"{name:<15} | "
        f"Raw: {len(raw):>8,} | "
        f"Clean: {len(clean):>8,} | "
        f"Difference: {difference:>6,}"
    )


# ============================================================
# PRIMARY KEY RECONCILIATION
# ============================================================

print("\n")
print("-" * 75)
print("2. PRIMARY KEY RECONCILIATION")
print("-" * 75)


primary_keys = [
    ("Customers", raw_customers, clean_customers, "customer_id"),
    ("Products", raw_products, clean_products, "product_id"),
    ("Orders", raw_orders, clean_orders, "order_id"),
    ("Order Items", raw_order_items, clean_order_items, "order_item_id"),
    ("Payments", raw_payments, clean_payments, "payment_id"),
    ("Returns", raw_returns, clean_returns, "return_id"),
]


for name, raw, clean, key in primary_keys:

    raw_keys = set(raw[key].astype(str))

    clean_keys = set(clean[key].astype(str))

    missing_from_clean = raw_keys - clean_keys

    new_in_clean = clean_keys - raw_keys

    if not missing_from_clean and not new_in_clean:
        status = "PASS"
    else:
        status = "CHECK"

    print(
        f"{status:<8} | "
        f"{name:<15} | "
        f"Missing IDs: {len(missing_from_clean):,} | "
        f"New IDs: {len(new_in_clean):,}"
    )


# ============================================================
# DUPLICATE CHECK
# ============================================================

print("\n")
print("-" * 75)
print("3. DUPLICATE CHECK AFTER CLEANING")
print("-" * 75)


for name, raw, clean, key in primary_keys:

    duplicate_count = clean[key].duplicated().sum()

    status = "PASS" if duplicate_count == 0 else "CHECK"

    print(
        f"{status:<8} | "
        f"{name:<15} | "
        f"Duplicate {key}: {duplicate_count:,}"
    )


# ============================================================
# NULL RECONCILIATION
# ============================================================

print("\n")
print("-" * 75)
print("4. NULL VALUE RECONCILIATION")
print("-" * 75)


for name, raw, clean in datasets:

    raw_nulls = raw.isna().sum().sum()

    clean_nulls = clean.isna().sum().sum()

    print(
        f"{name:<15} | "
        f"Raw NULLs: {raw_nulls:>8,} | "
        f"Clean NULLs: {clean_nulls:>8,}"
    )


# ============================================================
# DELIVERY DATE BUSINESS RULE
# ============================================================

print("\n")
print("-" * 75)
print("5. DELIVERY DATE BUSINESS RULE")
print("-" * 75)


raw_orders_status = raw_orders["order_status"]

clean_orders_status = clean_orders["order_status"]


raw_null_delivery = (
    raw_orders["delivery_date"].isna()
).sum()

clean_null_delivery = (
    clean_orders["delivery_date"].isna()
).sum()


raw_non_delivered = (
    raw_orders["order_status"] != "Delivered"
).sum()

clean_non_delivered = (
    clean_orders["order_status"] != "Delivered"
).sum()


print(
    f"Raw NULL delivery dates:   {raw_null_delivery:,}"
)

print(
    f"Clean NULL delivery dates: {clean_null_delivery:,}"
)

print(
    f"Raw non-delivered orders:   {raw_non_delivered:,}"
)

print(
    f"Clean non-delivered orders: {clean_non_delivered:,}"
)


if (
    raw_null_delivery == clean_null_delivery
    and
    clean_null_delivery == clean_non_delivered
):
    print(
        "\nPASS | Legitimate delivery_date NULLs preserved."
    )
else:
    print(
        "\nCHECK | Delivery date business rule changed."
    )


# ============================================================
# FINANCIAL RECONCILIATION
# ============================================================

print("\n")
print("-" * 75)
print("6. FINANCIAL RECONCILIATION")
print("-" * 75)


financial_checks = [
    (
        "Order Items Total Amount",
        raw_order_items["total_amount"].sum(),
        clean_order_items["total_amount"].sum()
    ),

    (
        "Payment Amount",
        raw_payments["payment_amount"].sum(),
        clean_payments["payment_amount"].sum()
    ),

    (
        "Refund Amount",
        raw_returns["refund_amount"].sum(),
        clean_returns["refund_amount"].sum()
    ),

    (
        "Product Cost Price",
        raw_products["cost_price"].sum(),
        clean_products["cost_price"].sum()
    ),

    (
        "Product Selling Price",
        raw_products["selling_price"].sum(),
        clean_products["selling_price"].sum()
    ),
]


for name, raw_value, clean_value in financial_checks:

    difference = clean_value - raw_value

    if abs(difference) < 0.01:
        status = "PASS"
    else:
        status = "CHECK"

    print(
        f"{status:<8} | "
        f"{name:<30} | "
        f"Difference: {difference:,.2f}"
    )


# ============================================================
# FINAL RESULT
# ============================================================

print("\n")
print("=" * 75)
print("RECONCILIATION COMPLETE")
print("=" * 75)

print(
    "\nIf all checks show PASS, the cleaned dataset is ready "
    "for SQL database loading."
)

print(
    "\nRaw CSV files were not modified."
)