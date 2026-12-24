-- ============================================================
-- E-COMMERCE ANALYTICS PROJECT
-- CLEANED DATA LOAD INTO MYSQL
-- ============================================================
--
-- SOURCE:
-- 03_Data_Cleaning/mysql_ready/
--
-- MYSQL UPLOAD DIRECTORY:
-- C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/
--
-- IMPORTANT:
-- This script uses LOAD DATA INFILE.
-- It does NOT use LOAD DATA LOCAL INFILE.
--
-- ============================================================


-- ============================================================
-- 1. SELECT DATABASE
-- ============================================================

USE ecommerce_analytics;


-- ============================================================
-- 2. CLEAR EXISTING DATA
-- ============================================================
--
-- This is necessary because we previously tested Products
-- and the previous loading attempt partially loaded Customers
-- and Products.
--
-- We disable FK checks temporarily so tables can be cleared
-- safely in dependency order.
--
-- ============================================================

SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE returns;
TRUNCATE TABLE payments;
TRUNCATE TABLE order_items;
TRUNCATE TABLE orders;
TRUNCATE TABLE products;
TRUNCATE TABLE customers;

SET FOREIGN_KEY_CHECKS = 1;


-- ============================================================
-- 3. LOAD CUSTOMERS
-- ============================================================

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Customers.csv'
INTO TABLE customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    customer_id,
    customer_name,
    email,
    phone,
    gender,
    age,
    city,
    state,
    registration_date
);


-- ============================================================
-- 4. LOAD PRODUCTS
-- ============================================================

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Products.csv'
INTO TABLE products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    product_id,
    product_name,
    category,
    sub_category,
    brand,
    cost_price,
    selling_price
);


-- ============================================================
-- 5. LOAD ORDERS
-- ============================================================
--
-- IMPORTANT:
--
-- delivery_date contains legitimate blank values for
-- non-delivered orders.
--
-- CSV:
--     empty string ''
--
-- MySQL:
--     NULL
--
-- Therefore we first load the value into @delivery_date
-- and then convert an empty string to NULL using NULLIF().
--
-- ============================================================

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Orders.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    order_id,
    customer_id,
    order_date,
    order_status,
    shipping_city,
    shipping_state,
    @delivery_date
)
SET delivery_date = NULLIF(@delivery_date, '');


-- ============================================================
-- 6. LOAD ORDER ITEMS
-- ============================================================
--
-- IMPORTANT:
-- Actual filename is "Order Items.csv"
-- with a SPACE between Order and Items.
--
-- ============================================================
-- ============================================================
-- 6. LOAD ORDER ITEMS
-- ============================================================

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Order_Items.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    discount,
    total_amount
);

-- ============================================================
-- 7. LOAD PAYMENTS
-- ============================================================

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Payments.csv'
INTO TABLE payments
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    payment_id,
    order_id,
    payment_method,
    payment_date,
    payment_amount,
    payment_status
);


-- ============================================================
-- 8. LOAD RETURNS
-- ============================================================

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Returns.csv'
INTO TABLE returns
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    return_id,
    order_id,
    product_id,
    return_date,
    return_reason,
    refund_amount
);


-- ============================================================
-- 9. FINAL ROW COUNT VALIDATION
-- ============================================================

SELECT
    'customers' AS table_name,
    COUNT(*) AS row_count
FROM customers

UNION ALL

SELECT
    'products',
    COUNT(*)
FROM products

UNION ALL

SELECT
    'orders',
    COUNT(*)
FROM orders

UNION ALL

SELECT
    'order_items',
    COUNT(*)
FROM order_items

UNION ALL

SELECT
    'payments',
    COUNT(*)
FROM payments

UNION ALL

SELECT
    'returns',
    COUNT(*)
FROM returns;


-- ============================================================
-- 10. EXPECTED ROW COUNTS
-- ============================================================
--
-- customers       = 10,000
-- products        =    800
-- orders          = 50,000
-- order_items     = 80,530
-- payments        = 50,000
-- returns         =  3,992
--
-- ============================================================


-- ============================================================
-- 11. DELIVERY DATE VALIDATION
-- ============================================================
--
-- We expect exactly 10,079 NULL delivery dates because
-- those belong to non-delivered orders.
--
-- ============================================================

SELECT
    COUNT(*) AS null_delivery_dates
FROM orders
WHERE delivery_date IS NULL;


-- ============================================================
-- 12. ORDER STATUS VALIDATION
-- ============================================================

SELECT
    order_status,
    COUNT(*) AS order_count
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;


-- ============================================================
-- 13. FINAL STATUS
-- ============================================================

SELECT
    'CLEANED DATA LOAD COMPLETED SUCCESSFULLY'
    AS status;