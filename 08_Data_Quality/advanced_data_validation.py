import pandas as pd
import os


# ============================================================
# PROJECT PATH
# ============================================================

PROJECT_ROOT = os.path.dirname(
    os.path.dirname(
        os.path.abspath(__file__)
    )
)

DATA_FOLDER = os.path.join(
    PROJECT_ROOT,
    "02_Raw_Data"
)


# ============================================================
# LOAD DATA
# ============================================================

print("\n")
print("=" * 75)
print("ADVANCED DATA QUALITY VALIDATION")
print("=" * 75)


customers = pd.read_csv(
    os.path.join(DATA_FOLDER, "customers.csv")
)

products = pd.read_csv(
    os.path.join(DATA_FOLDER, "products.csv")
)

orders = pd.read_csv(
    os.path.join(DATA_FOLDER, "orders.csv")
)

order_items = pd.read_csv(
    os.path.join(DATA_FOLDER, "order_items.csv")
)

payments = pd.read_csv(
    os.path.join(DATA_FOLDER, "payments.csv")
)

returns = pd.read_csv(
    os.path.join(DATA_FOLDER, "returns.csv")
)


# ============================================================
# CONVERT DATES
# ============================================================

orders["order_date"] = pd.to_datetime(
    orders["order_date"],
    errors="coerce"
)

orders["delivery_date"] = pd.to_datetime(
    orders["delivery_date"],
    errors="coerce"
)

customers["registration_date"] = pd.to_datetime(
    customers["registration_date"],
    errors="coerce"
)

payments["payment_date"] = pd.to_datetime(
    payments["payment_date"],
    errors="coerce"
)

returns["return_date"] = pd.to_datetime(
    returns["return_date"],
    errors="coerce"
)


# ============================================================
# HELPER FUNCTION
# ============================================================

def print_result(check_name, count, details=""):

    if count == 0:
        status = "PASS"
    else:
        status = "CHECK"

    print(
        f"{status:<8} | "
        f"{check_name:<55} | "
        f"{count:,}"
    )

    if details:
        print(f"         {details}")


# ============================================================
# PRIMARY KEY VALIDATION
# ============================================================

print("\n")
print("-" * 75)
print("1. PRIMARY KEY VALIDATION")
print("-" * 75)

print_result(
    "Duplicate customer_id",
    customers["customer_id"].duplicated().sum()
)

print_result(
    "Duplicate product_id",
    products["product_id"].duplicated().sum()
)

print_result(
    "Duplicate order_id",
    orders["order_id"].duplicated().sum()
)

print_result(
    "Duplicate order_item_id",
    order_items["order_item_id"].duplicated().sum()
)

print_result(
    "Duplicate payment_id",
    payments["payment_id"].duplicated().sum()
)

print_result(
    "Duplicate return_id",
    returns["return_id"].duplicated().sum()
)


# ============================================================
# FOREIGN KEY VALIDATION
# ============================================================

print("\n")
print("-" * 75)
print("2. FOREIGN KEY / REFERENTIAL INTEGRITY")
print("-" * 75)


invalid_order_customers = (
    ~orders["customer_id"].isin(
        customers["customer_id"]
    )
).sum()

print_result(
    "Orders with invalid customer_id",
    invalid_order_customers
)


invalid_item_orders = (
    ~order_items["order_id"].isin(
        orders["order_id"]
    )
).sum()

print_result(
    "Order Items with invalid order_id",
    invalid_item_orders
)


invalid_item_products = (
    ~order_items["product_id"].isin(
        products["product_id"]
    )
).sum()

print_result(
    "Order Items with invalid product_id",
    invalid_item_products
)


invalid_payment_orders = (
    ~payments["order_id"].isin(
        orders["order_id"]
    )
).sum()

print_result(
    "Payments with invalid order_id",
    invalid_payment_orders
)


invalid_return_orders = (
    ~returns["order_id"].isin(
        orders["order_id"]
    )
).sum()

print_result(
    "Returns with invalid order_id",
    invalid_return_orders
)


invalid_return_products = (
    ~returns["product_id"].isin(
        products["product_id"]
    )
).sum()

print_result(
    "Returns with invalid product_id",
    invalid_return_products
)


# ============================================================
# ORDER STATUS VALIDATION
# ============================================================

print("\n")
print("-" * 75)
print("3. ORDER STATUS / DELIVERY DATE VALIDATION")
print("-" * 75)


delivered_missing_date = (
    (orders["order_status"] == "Delivered")
    &
    (orders["delivery_date"].isna())
).sum()

print_result(
    "Delivered orders with missing delivery_date",
    delivered_missing_date
)


not_delivered_with_date = (
    (orders["order_status"] != "Delivered")
    &
    (orders["delivery_date"].notna())
).sum()

print_result(
    "Non-delivered orders with delivery_date",
    not_delivered_with_date
)


# ============================================================
# DATE LOGIC
# ============================================================

print("\n")
print("-" * 75)
print("4. DATE LOGIC VALIDATION")
print("-" * 75)


delivery_before_order = (
    orders["delivery_date"]
    <
    orders["order_date"]
).sum()

print_result(
    "Delivery date before order date",
    delivery_before_order
)


payment_order_date_check = payments.merge(
    orders[
        [
            "order_id",
            "order_date"
        ]
    ],
    on="order_id",
    how="left"
)


payment_before_order = (
    payment_order_date_check["payment_date"]
    <
    payment_order_date_check["order_date"]
).sum()

print_result(
    "Payment date before order date",
    payment_before_order
)


return_order_date_check = returns.merge(
    orders[
        [
            "order_id",
            "order_date",
            "order_status"
        ]
    ],
    on="order_id",
    how="left"
)


return_before_order = (
    return_order_date_check["return_date"]
    <
    return_order_date_check["order_date"]
).sum()

print_result(
    "Return date before order date",
    return_before_order
)


# ============================================================
# NUMERIC VALIDATION
# ============================================================

print("\n")
print("-" * 75)
print("5. NUMERICAL VALIDATION")
print("-" * 75)


negative_cost = (
    products["cost_price"] < 0
).sum()

print_result(
    "Products with negative cost_price",
    negative_cost
)


negative_selling = (
    products["selling_price"] < 0
).sum()

print_result(
    "Products with negative selling_price",
    negative_selling
)


zero_quantity = (
    order_items["quantity"] <= 0
).sum()

print_result(
    "Order items with quantity <= 0",
    zero_quantity
)


negative_unit_price = (
    order_items["unit_price"] < 0
).sum()

print_result(
    "Order items with negative unit_price",
    negative_unit_price
)


invalid_discount = (
    (order_items["discount"] < 0)
    |
    (order_items["discount"] > 1)
).sum()

print_result(
    "Order items with discount outside 0-1",
    invalid_discount
)


negative_total = (
    order_items["total_amount"] < 0
).sum()

print_result(
    "Order items with negative total_amount",
    negative_total
)


negative_payment = (
    payments["payment_amount"] < 0
).sum()

print_result(
    "Payments with negative payment_amount",
    negative_payment
)


negative_refund = (
    returns["refund_amount"] < 0
).sum()

print_result(
    "Returns with negative refund_amount",
    negative_refund
)


# ============================================================
# ORDER ITEM CALCULATION VALIDATION
# ============================================================

print("\n")
print("-" * 75)
print("6. ORDER ITEM CALCULATION VALIDATION")
print("-" * 75)


expected_total = (
    order_items["quantity"]
    *
    order_items["unit_price"]
    *
    (1 - order_items["discount"])
)


calculation_difference = (
    order_items["total_amount"]
    -
    expected_total
).abs()


incorrect_total = (
    calculation_difference > 0.01
).sum()


print_result(
    "Order items with incorrect total_amount",
    incorrect_total
)


# ============================================================
# PAYMENT / ORDER AMOUNT VALIDATION
# ============================================================

print("\n")
print("-" * 75)
print("7. PAYMENT / ORDER AMOUNT VALIDATION")
print("-" * 75)


order_totals = (
    order_items
    .groupby("order_id")["total_amount"]
    .sum()
    .reset_index()
)


order_totals.rename(
    columns={
        "total_amount": "order_total"
    },
    inplace=True
)


payment_check = payments.merge(
    order_totals,
    on="order_id",
    how="left"
)


payment_difference = (
    payment_check["payment_amount"]
    -
    payment_check["order_total"]
).abs()


payment_amount_mismatch = (
    payment_difference > 0.01
).sum()


print_result(
    "Payments with amount different from order total",
    payment_amount_mismatch
)


# ============================================================
# RETURN VALIDATION
# ============================================================

print("\n")
print("-" * 75)
print("8. RETURN BUSINESS RULE VALIDATION")
print("-" * 75)


return_status_check = returns.merge(
    orders[
        [
            "order_id",
            "order_status"
        ]
    ],
    on="order_id",
    how="left"
)


returns_not_delivered = (
    return_status_check["order_status"]
    !=
    "Delivered"
).sum()


print_result(
    "Returns linked to non-delivered orders",
    returns_not_delivered
)


# ============================================================
# CATEGORY / TEXT VALIDATION
# ============================================================

print("\n")
print("-" * 75)
print("9. CATEGORY / TEXT CONSISTENCY")
print("-" * 75)


print(
    "\nProduct Categories:"
)

print(
    products["category"]
    .value_counts()
    .to_string()
)


print(
    "\nProduct Sub-Categories:"
)

print(
    products["sub_category"]
    .value_counts()
    .to_string()
)


print(
    "\nOrder Statuses:"
)

print(
    orders["order_status"]
    .value_counts()
    .to_string()
)


print(
    "\nPayment Methods:"
)

print(
    payments["payment_method"]
    .value_counts()
    .to_string()
)


print(
    "\nPayment Statuses:"
)

print(
    payments["payment_status"]
    .value_counts()
    .to_string()
)


print(
    "\nReturn Reasons:"
)

print(
    returns["return_reason"]
    .value_counts()
    .to_string()
)


# ============================================================
# DATA TYPE OBSERVATIONS
# ============================================================

print("\n")
print("-" * 75)
print("10. DATA TYPE OBSERVATIONS")
print("-" * 75)


print(
    f"Customer phone datatype: "
    f"{customers['phone'].dtype}"
)

print(
    f"Customer registration_date datatype: "
    f"{customers['registration_date'].dtype}"
)

print(
    f"Order order_date datatype: "
    f"{orders['order_date'].dtype}"
)

print(
    f"Payment payment_date datatype: "
    f"{payments['payment_date'].dtype}"
)

print(
    f"Return return_date datatype: "
    f"{returns['return_date'].dtype}"
)


# ============================================================
# FINAL SUMMARY
# ============================================================

print("\n")
print("=" * 75)
print("ADVANCED DATA VALIDATION COMPLETE")
print("=" * 75)

print(
    "\nNo files were modified."
)

print(
    "Review all CHECK results before starting data cleaning."
)

print("\n")