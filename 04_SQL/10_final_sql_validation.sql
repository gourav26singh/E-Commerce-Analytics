-- ============================================================
-- E-COMMERCE ANALYTICS PROJECT
-- FINAL SQL / REPORTING LAYER VALIDATION
-- ============================================================

USE ecommerce_analytics;


-- ============================================================
-- 1. BASE TABLE ROW COUNTS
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
-- 2. EXECUTIVE KPI CHECK
-- ============================================================

SELECT *
FROM vw_executive_kpis;


-- ============================================================
-- 3. MONTHLY SALES CHECK
-- ============================================================

SELECT

    sales_period,
    total_orders,
    active_customers,
    units_sold,
    revenue,
    product_cost,
    gross_profit

FROM vw_monthly_sales

ORDER BY sales_period;


-- ============================================================
-- 4. TOP 10 PRODUCTS BY REVENUE
-- ============================================================

SELECT

    product_id,
    product_name,
    category,
    units_sold,
    revenue,
    gross_profit,
    gross_margin_percentage

FROM vw_product_performance

ORDER BY revenue DESC

LIMIT 10;


-- ============================================================
-- 5. TOP 10 CUSTOMERS
-- ============================================================

SELECT

    customer_id,
    customer_name,
    total_orders,
    total_units,
    total_revenue,
    gross_profit,
    last_order_date

FROM vw_customer_sales

ORDER BY total_revenue DESC

LIMIT 10;


-- ============================================================
-- 6. PAYMENT SUMMARY
-- ============================================================

SELECT *

FROM vw_payment_summary

ORDER BY payment_value DESC;


-- ============================================================
-- 7. RETURN SUMMARY
-- ============================================================

SELECT

    return_reason,

    COUNT(*) AS return_count,

    ROUND(
        SUM(refund_amount),
        2
    ) AS refund_amount

FROM vw_returns_summary

GROUP BY return_reason

ORDER BY refund_amount DESC;


-- ============================================================
-- 8. DELIVERY PERFORMANCE
-- ============================================================

SELECT

    order_status,

    COUNT(*) AS order_count,

    ROUND(
        AVG(delivery_days),
        2
    ) AS average_delivery_days

FROM vw_delivery_performance

GROUP BY order_status;


-- ============================================================
-- 9. REPORTING VIEWS CHECK
-- ============================================================

SHOW FULL TABLES

WHERE Table_type = 'VIEW';


-- ============================================================
-- FINAL VALIDATION COMPLETE
-- ============================================================