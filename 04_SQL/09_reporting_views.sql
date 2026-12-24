-- ============================================================
-- E-COMMERCE ANALYTICS PROJECT
-- REPORTING / KPI VIEW LAYER
-- ============================================================

USE ecommerce_analytics;


-- ============================================================
-- 1. SALES SUMMARY VIEW
-- ============================================================

DROP VIEW IF EXISTS vw_sales_summary;

CREATE VIEW vw_sales_summary AS

SELECT

    o.order_id,
    o.customer_id,
    o.order_date,
    o.order_status,

    oi.order_item_id,
    oi.product_id,

    oi.quantity,
    oi.unit_price,
    oi.discount,
    oi.total_amount,

    p.product_name,
    p.category,
    p.sub_category,
    p.brand,

    p.cost_price,

    ROUND(
        oi.quantity * p.cost_price,
        2
    ) AS product_cost,

    ROUND(
        oi.total_amount
        -
        (oi.quantity * p.cost_price),
        2
    ) AS gross_profit

FROM orders o

JOIN order_items oi
    ON o.order_id = oi.order_id

JOIN products p
    ON oi.product_id = p.product_id

WHERE o.order_status <> 'Cancelled';


-- ============================================================
-- 2. CUSTOMER SALES SUMMARY
-- ============================================================

DROP VIEW IF EXISTS vw_customer_sales;

CREATE VIEW vw_customer_sales AS

SELECT

    c.customer_id,
    c.customer_name,
    c.email,
    c.gender,
    c.age,
    c.city,
    c.state,

    COUNT(DISTINCT o.order_id) AS total_orders,

    SUM(oi.quantity) AS total_units,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS total_revenue,

    ROUND(
        SUM(
            oi.quantity * p.cost_price
        ),
        2
    ) AS total_product_cost,

    ROUND(
        SUM(oi.total_amount)
        -
        SUM(
            oi.quantity * p.cost_price
        ),
        2
    ) AS gross_profit,

    MAX(o.order_date) AS last_order_date,

    MIN(o.order_date) AS first_order_date

FROM customers c

JOIN orders o
    ON c.customer_id = o.customer_id

JOIN order_items oi
    ON o.order_id = oi.order_id

JOIN products p
    ON oi.product_id = p.product_id

WHERE o.order_status <> 'Cancelled'

GROUP BY

    c.customer_id,
    c.customer_name,
    c.email,
    c.gender,
    c.age,
    c.city,
    c.state;


-- ============================================================
-- 3. PRODUCT PERFORMANCE VIEW
-- ============================================================

DROP VIEW IF EXISTS vw_product_performance;

CREATE VIEW vw_product_performance AS

SELECT

    p.product_id,
    p.product_name,
    p.category,
    p.sub_category,
    p.brand,

    p.cost_price,
    p.selling_price,

    COALESCE(
        SUM(oi.quantity),
        0
    ) AS units_sold,

    ROUND(
        COALESCE(
            SUM(oi.total_amount),
            0
        ),
        2
    ) AS revenue,

    ROUND(
        COALESCE(
            SUM(
                oi.quantity * p.cost_price
            ),
            0
        ),
        2
    ) AS product_cost,

    ROUND(
        COALESCE(
            SUM(oi.total_amount),
            0
        )
        -
        COALESCE(
            SUM(
                oi.quantity * p.cost_price
            ),
            0
        ),
        2
    ) AS gross_profit,

    ROUND(
        (
            COALESCE(
                SUM(oi.total_amount),
                0
            )
            -
            COALESCE(
                SUM(
                    oi.quantity * p.cost_price
                ),
                0
            )
        )
        /
        NULLIF(
            SUM(oi.total_amount),
            0
        ) * 100,
        2
    ) AS gross_margin_percentage

FROM products p

LEFT JOIN order_items oi
    ON p.product_id = oi.product_id

LEFT JOIN orders o
    ON oi.order_id = o.order_id
    AND o.order_status <> 'Cancelled'

GROUP BY

    p.product_id,
    p.product_name,
    p.category,
    p.sub_category,
    p.brand,
    p.cost_price,
    p.selling_price;


-- ============================================================
-- 4. MONTHLY SALES VIEW
-- ============================================================

DROP VIEW IF EXISTS vw_monthly_sales;

CREATE VIEW vw_monthly_sales AS

SELECT

    YEAR(o.order_date) AS sales_year,

    MONTH(o.order_date) AS sales_month,

    DATE_FORMAT(
        o.order_date,
        '%Y-%m'
    ) AS sales_period,

    COUNT(DISTINCT o.order_id) AS total_orders,

    COUNT(
        DISTINCT o.customer_id
    ) AS active_customers,

    SUM(oi.quantity) AS units_sold,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS revenue,

    ROUND(
        SUM(
            oi.quantity * p.cost_price
        ),
        2
    ) AS product_cost,

    ROUND(
        SUM(oi.total_amount)
        -
        SUM(
            oi.quantity * p.cost_price
        ),
        2
    ) AS gross_profit

FROM orders o

JOIN order_items oi
    ON o.order_id = oi.order_id

JOIN products p
    ON oi.product_id = p.product_id

WHERE o.order_status <> 'Cancelled'

GROUP BY

    YEAR(o.order_date),
    MONTH(o.order_date),
    DATE_FORMAT(
        o.order_date,
        '%Y-%m'
    );


-- ============================================================
-- 5. RETURNS SUMMARY VIEW
-- ============================================================

DROP VIEW IF EXISTS vw_returns_summary;

CREATE VIEW vw_returns_summary AS

SELECT

    r.return_id,
    r.order_id,
    r.product_id,

    r.return_date,
    r.return_reason,

    r.refund_amount,

    p.product_name,
    p.category,
    p.sub_category,
    p.brand

FROM returns r

JOIN products p
    ON r.product_id = p.product_id;


-- ============================================================
-- 6. PAYMENT SUMMARY VIEW
-- ============================================================

DROP VIEW IF EXISTS vw_payment_summary;

CREATE VIEW vw_payment_summary AS

SELECT

    payment_method,
    payment_status,

    COUNT(*) AS payment_count,

    ROUND(
        SUM(payment_amount),
        2
    ) AS payment_value,

    ROUND(
        AVG(payment_amount),
        2
    ) AS average_payment

FROM payments

GROUP BY

    payment_method,
    payment_status;


-- ============================================================
-- 7. ORDER DELIVERY PERFORMANCE VIEW
-- ============================================================

DROP VIEW IF EXISTS vw_delivery_performance;

CREATE VIEW vw_delivery_performance AS

SELECT

    order_id,
    customer_id,
    order_date,
    delivery_date,
    order_status,

    CASE

        WHEN delivery_date IS NOT NULL

        THEN DATEDIFF(
            delivery_date,
            order_date
        )

        ELSE NULL

    END AS delivery_days

FROM orders;


-- ============================================================
-- 8. EXECUTIVE KPI VIEW
-- ============================================================

DROP VIEW IF EXISTS vw_executive_kpis;

CREATE VIEW vw_executive_kpis AS

SELECT

    (
        SELECT COUNT(*)
        FROM customers
    ) AS total_customers,

    (
        SELECT COUNT(*)
        FROM products
    ) AS total_products,

    (
        SELECT COUNT(*)
        FROM orders
        WHERE order_status <> 'Cancelled'
    ) AS total_orders,

    (
        SELECT SUM(quantity)
        FROM order_items oi
        JOIN orders o
            ON oi.order_id = o.order_id
        WHERE o.order_status <> 'Cancelled'
    ) AS total_units_sold,

    (
        SELECT ROUND(
            SUM(oi.total_amount),
            2
        )
        FROM order_items oi
        JOIN orders o
            ON oi.order_id = o.order_id
        WHERE o.order_status <> 'Cancelled'
    ) AS total_revenue,

    (
        SELECT ROUND(
            SUM(
                oi.quantity * p.cost_price
            ),
            2
        )
        FROM order_items oi
        JOIN orders o
            ON oi.order_id = o.order_id
        JOIN products p
            ON oi.product_id = p.product_id
        WHERE o.order_status <> 'Cancelled'
    ) AS total_product_cost,

    (
        SELECT ROUND(
            SUM(
                oi.total_amount
                -
                (
                    oi.quantity * p.cost_price
                )
            ),
            2
        )
        FROM order_items oi
        JOIN orders o
            ON oi.order_id = o.order_id
        JOIN products p
            ON oi.product_id = p.product_id
        WHERE o.order_status <> 'Cancelled'
    ) AS gross_profit,

    (
        SELECT ROUND(
            SUM(refund_amount),
            2
        )
        FROM returns
    ) AS total_refunds;


-- ============================================================
-- REPORTING VIEWS CREATED
-- ============================================================

SHOW FULL TABLES
WHERE Table_type = 'VIEW';