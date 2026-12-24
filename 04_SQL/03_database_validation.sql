-- ============================================================
-- E-COMMERCE ANALYTICS PROJECT
-- DATABASE STRUCTURE VALIDATION
-- ============================================================

USE ecommerce_analytics;


-- ============================================================
-- 1. CHECK TABLES
-- ============================================================

SHOW TABLES;


-- ============================================================
-- 2. CHECK CUSTOMERS TABLE
-- ============================================================

DESCRIBE customers;


-- ============================================================
-- 3. CHECK PRODUCTS TABLE
-- ============================================================

DESCRIBE products;


-- ============================================================
-- 4. CHECK ORDERS TABLE
-- ============================================================

DESCRIBE orders;


-- ============================================================
-- 5. CHECK ORDER ITEMS TABLE
-- ============================================================

DESCRIBE order_items;


-- ============================================================
-- 6. CHECK PAYMENTS TABLE
-- ============================================================

DESCRIBE payments;


-- ============================================================
-- 7. CHECK RETURNS TABLE
-- ============================================================

DESCRIBE returns;


-- ============================================================
-- E-COMMERCE ANALYTICS PROJECT
-- DATABASE VALIDATION
-- ============================================================
--
-- Purpose:
-- Validate the cleaned data after loading into MySQL.
--
-- Database:
-- ecommerce_analytics
--
-- ============================================================


-- ============================================================
-- 1. SELECT DATABASE
-- ============================================================

USE ecommerce_analytics;


-- ============================================================
-- 2. TABLE ROW COUNT VALIDATION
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
-- 3. PRIMARY KEY DUPLICATE VALIDATION
-- ============================================================

SELECT
    'customers' AS table_name,
    COUNT(*) - COUNT(DISTINCT customer_id) AS duplicate_ids
FROM customers

UNION ALL

SELECT
    'products',
    COUNT(*) - COUNT(DISTINCT product_id)
FROM products

UNION ALL

SELECT
    'orders',
    COUNT(*) - COUNT(DISTINCT order_id)
FROM orders

UNION ALL

SELECT
    'order_items',
    COUNT(*) - COUNT(DISTINCT order_item_id)
FROM order_items

UNION ALL

SELECT
    'payments',
    COUNT(*) - COUNT(DISTINCT payment_id)
FROM payments

UNION ALL

SELECT
    'returns',
    COUNT(*) - COUNT(DISTINCT return_id)
FROM returns;


-- ============================================================
-- 4. ORDERS → CUSTOMERS REFERENTIAL INTEGRITY
-- ============================================================

SELECT COUNT(*) AS invalid_customer_orders
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- ============================================================
-- 5. ORDER ITEMS → ORDERS REFERENTIAL INTEGRITY
-- ============================================================

SELECT COUNT(*) AS invalid_order_items
FROM order_items oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;


-- ============================================================
-- 6. ORDER ITEMS → PRODUCTS REFERENTIAL INTEGRITY
-- ============================================================

SELECT COUNT(*) AS invalid_product_items
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;


-- ============================================================
-- 7. PAYMENTS → ORDERS REFERENTIAL INTEGRITY
-- ============================================================

SELECT COUNT(*) AS invalid_payments
FROM payments p
LEFT JOIN orders o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL;


-- ============================================================
-- 8. RETURNS → ORDERS REFERENTIAL INTEGRITY
-- ============================================================

SELECT COUNT(*) AS invalid_return_orders
FROM returns r
LEFT JOIN orders o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL;


-- ============================================================
-- 9. RETURNS → PRODUCTS REFERENTIAL INTEGRITY
-- ============================================================

SELECT COUNT(*) AS invalid_return_products
FROM returns r
LEFT JOIN products p
    ON r.product_id = p.product_id
WHERE p.product_id IS NULL;


-- ============================================================
-- 10. ORDER STATUS VALIDATION
-- ============================================================

SELECT
    order_status,
    COUNT(*) AS order_count
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;


-- ============================================================
-- 11. DELIVERY DATE BUSINESS RULE
-- ============================================================

SELECT COUNT(*) AS delivered_without_delivery_date
FROM orders
WHERE order_status = 'Delivered'
AND delivery_date IS NULL;


SELECT COUNT(*) AS non_delivered_with_delivery_date
FROM orders
WHERE order_status <> 'Delivered'
AND delivery_date IS NOT NULL;


-- ============================================================
-- 12. DELIVERY DATE LOGIC
-- ============================================================

SELECT COUNT(*) AS invalid_delivery_dates
FROM orders
WHERE delivery_date IS NOT NULL
AND delivery_date < order_date;


-- ============================================================
-- 13. PAYMENT DATE LOGIC
-- ============================================================

SELECT COUNT(*) AS invalid_payment_dates
FROM payments p
JOIN orders o
    ON p.order_id = o.order_id
WHERE p.payment_date < o.order_date;


-- ============================================================
-- 14. RETURN DATE LOGIC
-- ============================================================

SELECT COUNT(*) AS invalid_return_dates
FROM returns r
JOIN orders o
    ON r.order_id = o.order_id
WHERE r.return_date < o.order_date;


-- ============================================================
-- 15. ORDER ITEM NUMERICAL VALIDATION
-- ============================================================

SELECT COUNT(*) AS invalid_quantities
FROM order_items
WHERE quantity <= 0;


SELECT COUNT(*) AS invalid_unit_prices
FROM order_items
WHERE unit_price < 0;


SELECT COUNT(*) AS invalid_discounts
FROM order_items
WHERE discount < 0
   OR discount > 1;


SELECT COUNT(*) AS invalid_total_amounts
FROM order_items
WHERE total_amount < 0;


-- ============================================================
-- 16. PAYMENT AMOUNT VALIDATION
-- ============================================================

SELECT COUNT(*) AS invalid_payment_amounts
FROM payments
WHERE payment_amount < 0;


-- ============================================================
-- 17. RETURN REFUND VALIDATION
-- ============================================================

SELECT COUNT(*) AS invalid_refund_amounts
FROM returns
WHERE refund_amount < 0;


-- ============================================================
-- 18. ORDER ITEM CALCULATION VALIDATION
-- ============================================================
--
-- Expected formula:
--
-- quantity × unit_price × (1 - discount)
--
-- ============================================================

SELECT COUNT(*) AS incorrect_order_item_amounts
FROM order_items
WHERE ABS(
    total_amount -
    (quantity * unit_price * (1 - discount))
) > 0.01;


-- ============================================================
-- 19. PAYMENT vs ORDER TOTAL VALIDATION
-- ============================================================

SELECT COUNT(*) AS payment_order_mismatches
FROM
(
    SELECT
        o.order_id,
        ROUND(SUM(oi.total_amount), 2) AS order_total,
        ROUND(SUM(p.payment_amount), 2) AS payment_total
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN payments p
        ON o.order_id = p.order_id
    GROUP BY o.order_id
) x
WHERE ABS(order_total - payment_total) > 0.01;


-- ============================================================
-- 20. RETURN BUSINESS RULE
-- ============================================================

SELECT COUNT(*) AS returns_for_non_delivered_orders
FROM returns r
JOIN orders o
    ON r.order_id = o.order_id
WHERE o.order_status <> 'Delivered';


-- ============================================================
-- 21. NULL VALUE VALIDATION
-- ============================================================

SELECT
    'customers' AS table_name,
    SUM(
        customer_id IS NULL
        OR customer_name IS NULL
        OR email IS NULL
        OR phone IS NULL
        OR gender IS NULL
        OR age IS NULL
        OR city IS NULL
        OR state IS NULL
        OR registration_date IS NULL
    ) AS problematic_rows
FROM customers

UNION ALL

SELECT
    'products',
    SUM(
        product_id IS NULL
        OR product_name IS NULL
        OR category IS NULL
        OR sub_category IS NULL
        OR brand IS NULL
        OR cost_price IS NULL
        OR selling_price IS NULL
    )
FROM products

UNION ALL

SELECT
    'orders',
    SUM(
        order_id IS NULL
        OR customer_id IS NULL
        OR order_date IS NULL
        OR order_status IS NULL
        OR shipping_city IS NULL
        OR shipping_state IS NULL
    )
FROM orders

UNION ALL

SELECT
    'order_items',
    SUM(
        order_item_id IS NULL
        OR order_id IS NULL
        OR product_id IS NULL
        OR quantity IS NULL
        OR unit_price IS NULL
        OR discount IS NULL
        OR total_amount IS NULL
    )
FROM order_items

UNION ALL

SELECT
    'payments',
    SUM(
        payment_id IS NULL
        OR order_id IS NULL
        OR payment_method IS NULL
        OR payment_date IS NULL
        OR payment_amount IS NULL
        OR payment_status IS NULL
    )
FROM payments

UNION ALL

SELECT
    'returns',
    SUM(
        return_id IS NULL
        OR order_id IS NULL
        OR product_id IS NULL
        OR return_date IS NULL
        OR return_reason IS NULL
        OR refund_amount IS NULL
    )
FROM returns;


-- ============================================================
-- 22. FINAL DATA QUALITY SUMMARY
-- ============================================================

SELECT
    'DATABASE VALIDATION COMPLETED' AS validation_status;