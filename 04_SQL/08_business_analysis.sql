-- ============================================================
-- E-COMMERCE ANALYTICS PROJECT
-- BUSINESS ANALYSIS
-- ============================================================
--
-- Purpose:
-- Answer real-world business questions using SQL.
--
-- Database:
-- ecommerce_analytics
--
-- ============================================================

USE ecommerce_analytics;


-- ============================================================
-- SECTION 1: EXECUTIVE KPIs
-- ============================================================


-- ============================================================
-- KPI 1: TOTAL CUSTOMERS
-- Business Question:
-- How many customers are registered on the platform?
-- ============================================================

SELECT
    COUNT(*) AS total_customers
FROM customers;


-- ============================================================
-- KPI 2: TOTAL ORDERS
-- Business Question:
-- How many orders have been placed?
-- ============================================================

SELECT
    COUNT(*) AS total_orders
FROM orders;


-- ============================================================
-- KPI 3: TOTAL PRODUCTS
-- Business Question:
-- How many products are available?
-- ============================================================

SELECT
    COUNT(*) AS total_products
FROM products;


-- ============================================================
-- KPI 4: TOTAL QUANTITY SOLD
-- Business Question:
-- How many individual product units have been sold?
-- ============================================================

SELECT
    SUM(quantity) AS total_units_sold
FROM order_items;


-- ============================================================
-- KPI 5: GROSS SALES / REVENUE
-- Business Question:
-- What is the total sales value generated from order items?
-- ============================================================

SELECT
    ROUND(SUM(total_amount), 2) AS total_revenue
FROM order_items;


-- ============================================================
-- KPI 6: AVERAGE ORDER VALUE
-- Business Question:
-- What is the average revenue generated per order?
-- ============================================================

SELECT
    ROUND(
        SUM(order_total) / COUNT(*),
        2
    ) AS average_order_value
FROM
(
    SELECT
        order_id,
        SUM(total_amount) AS order_total
    FROM order_items
    GROUP BY order_id
) order_summary;


-- ============================================================
-- KPI 7: TOTAL DISCOUNT GIVEN
-- Business Question:
-- How much discount value was provided to customers?
-- ============================================================

SELECT
    ROUND(
        SUM(quantity * unit_price * discount),
        2
    ) AS total_discount
FROM order_items;


-- ============================================================
-- KPI 8: TOTAL REFUNDS
-- Business Question:
-- How much money was refunded because of returns?
-- ============================================================

SELECT
    ROUND(SUM(refund_amount), 2) AS total_refunds
FROM returns;


-- ============================================================
-- KPI 9: NET REVENUE AFTER REFUNDS
-- Business Question:
-- What is revenue after subtracting customer refunds?
-- ============================================================

SELECT
    ROUND(
        (SELECT SUM(total_amount) FROM order_items)
        -
        (SELECT SUM(refund_amount) FROM returns),
        2
    ) AS net_revenue;


-- ============================================================
-- KPI 10: TOTAL COST
-- Business Question:
-- What is the estimated product cost associated with sales?
-- ============================================================

SELECT
    ROUND(
        SUM(oi.quantity * p.cost_price),
        2
    ) AS total_cost
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id;


-- ============================================================
-- KPI 11: GROSS PROFIT
-- Business Question:
-- How much gross profit was generated?
-- ============================================================

SELECT
    ROUND(
        SUM(oi.total_amount)
        -
        SUM(oi.quantity * p.cost_price),
        2
    ) AS gross_profit
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id;


-- ============================================================
-- KPI 12: GROSS PROFIT MARGIN
-- Business Question:
-- What percentage of revenue is retained as gross profit?
-- ============================================================

SELECT
    ROUND(
        (
            SUM(oi.total_amount)
            -
            SUM(oi.quantity * p.cost_price)
        )
        /
        SUM(oi.total_amount)
        * 100,
        2
    ) AS gross_profit_margin_percentage
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id;


-- ============================================================
-- KPI 13: CANCELLED ORDERS
-- Business Question:
-- How many orders were cancelled?
-- ============================================================

SELECT
    COUNT(*) AS cancelled_orders
FROM orders
WHERE order_status = 'Cancelled';


-- ============================================================
-- KPI 14: CANCELLED ORDER RATE
-- Business Question:
-- What percentage of all orders were cancelled?
-- ============================================================

SELECT
    ROUND(
        SUM(order_status = 'Cancelled')
        /
        COUNT(*) * 100,
        2
    ) AS cancellation_rate_percentage
FROM orders;


-- ============================================================
-- KPI 15: RETURN COUNT
-- Business Question:
-- How many product return transactions occurred?
-- ============================================================

SELECT
    COUNT(*) AS total_returns
FROM returns;


-- ============================================================
-- KPI 16: RETURN RATE
-- Business Question:
-- What percentage of orders resulted in a return?
-- ============================================================

SELECT
    ROUND(
        COUNT(DISTINCT r.order_id)
        /
        COUNT(DISTINCT o.order_id)
        * 100,
        2
    ) AS return_rate_percentage
FROM orders o
LEFT JOIN returns r
    ON o.order_id = r.order_id;


-- ============================================================
-- KPI 17: PAYMENT SUCCESS RATE
-- Business Question:
-- What percentage of payments were successful?
-- ============================================================

SELECT
    ROUND(
        SUM(payment_status = 'Paid')
        /
        COUNT(*) * 100,
        2
    ) AS payment_success_rate_percentage
FROM payments;


-- ============================================================
-- KPI 18: DELIVERY RATE
-- Business Question:
-- What percentage of orders have been delivered?
-- ============================================================

SELECT
    ROUND(
        SUM(order_status = 'Delivered')
        /
        COUNT(*) * 100,
        2
    ) AS delivery_rate_percentage
FROM orders;


-- ============================================================
-- SECTION 1 COMPLETE
-- ============================================================



-- ============================================================
-- SECTION 2: SALES PERFORMANCE ANALYSIS
-- ============================================================


-- ============================================================
-- 2.1 MONTHLY REVENUE
-- Business Question:
-- How much revenue did the business generate each month?
-- ============================================================

SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    ROUND(SUM(oi.total_amount), 2) AS monthly_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;


-- ============================================================
-- 2.2 MONTHLY ORDER VOLUME
-- Business Question:
-- How many orders were placed each month?
-- ============================================================

SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
    COUNT(*) AS total_orders
FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY sales_month;


-- ============================================================
-- 2.3 MONTHLY UNITS SOLD
-- Business Question:
-- How many product units were sold each month?
-- ============================================================

SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    SUM(oi.quantity) AS units_sold
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;


-- ============================================================
-- 2.4 MONTHLY AVERAGE ORDER VALUE
-- Business Question:
-- What is the average value of an order each month?
-- ============================================================

SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
    ROUND(AVG(order_total), 2) AS average_order_value
FROM
(
    SELECT
        o.order_id,
        o.order_date,
        SUM(oi.total_amount) AS order_total
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY
        o.order_id,
        o.order_date
) monthly_orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY sales_month;


-- ============================================================
-- 2.5 YEARLY REVENUE
-- Business Question:
-- How does revenue compare across years?
-- ============================================================

SELECT
    YEAR(o.order_date) AS sales_year,
    ROUND(SUM(oi.total_amount), 2) AS yearly_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY YEAR(o.order_date)
ORDER BY sales_year;


-- ============================================================
-- 2.6 YEARLY ORDER VOLUME
-- Business Question:
-- How many orders were placed each year?
-- ============================================================

SELECT
    YEAR(order_date) AS sales_year,
    COUNT(*) AS total_orders
FROM orders
GROUP BY YEAR(order_date)
ORDER BY sales_year;


-- ============================================================
-- 2.7 BEST PERFORMING MONTHS
-- Business Question:
-- Which months generated the highest revenue?
-- ============================================================

SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    ROUND(SUM(oi.total_amount), 2) AS monthly_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY monthly_revenue DESC
LIMIT 10;


-- ============================================================
-- 2.8 LOWEST PERFORMING MONTHS
-- Business Question:
-- Which months generated the lowest revenue?
-- ============================================================

SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    ROUND(SUM(oi.total_amount), 2) AS monthly_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY monthly_revenue ASC
LIMIT 10;


-- ============================================================
-- 2.9 ORDER STATUS DISTRIBUTION
-- Business Question:
-- What percentage of orders are Delivered, Shipped,
-- Pending, or Cancelled?
-- ============================================================

SELECT
    order_status,
    COUNT(*) AS order_count,
    ROUND(
        COUNT(*) / (SELECT COUNT(*) FROM orders) * 100,
        2
    ) AS percentage_of_orders
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;


-- ============================================================
-- 2.10 MONTHLY ORDER STATUS TREND
-- Business Question:
-- How does each order status change over time?
-- ============================================================

SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
    order_status,
    COUNT(*) AS order_count
FROM orders
GROUP BY
    DATE_FORMAT(order_date, '%Y-%m'),
    order_status
ORDER BY
    sales_month,
    order_status;


-- ============================================================
-- 2.11 CANCELLED ORDERS BY MONTH
-- Business Question:
-- Are cancellations increasing or decreasing over time?
-- ============================================================

SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
    COUNT(*) AS cancelled_orders
FROM orders
WHERE order_status = 'Cancelled'
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY sales_month;


-- ============================================================
-- 2.12 CANCELLATION RATE BY MONTH
-- Business Question:
-- What percentage of monthly orders are cancelled?
-- ============================================================

SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS sales_month,

    COUNT(*) AS total_orders,

    SUM(order_status = 'Cancelled') AS cancelled_orders,

    ROUND(
        SUM(order_status = 'Cancelled')
        / COUNT(*) * 100,
        2
    ) AS cancellation_rate_percentage

FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY sales_month;


-- ============================================================
-- SECTION 2 COMPLETE
-- ============================================================


-- ============================================================
-- SECTION 3: PRODUCT & CATEGORY ANALYSIS
-- ============================================================


-- ============================================================
-- 3.1 REVENUE BY CATEGORY
-- Business Question:
-- Which product categories generate the most revenue?
-- ============================================================

SELECT
    p.category,
    ROUND(SUM(oi.total_amount), 2) AS revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY p.category
ORDER BY revenue DESC;


-- ============================================================
-- 3.2 UNITS SOLD BY CATEGORY
-- Business Question:
-- Which categories sell the most units?
-- ============================================================

SELECT
    p.category,
    SUM(oi.quantity) AS units_sold
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY p.category
ORDER BY units_sold DESC;


-- ============================================================
-- 3.3 PROFIT BY CATEGORY
-- Business Question:
-- Which categories generate the highest gross profit?
-- ============================================================

SELECT
    p.category,

    ROUND(SUM(oi.total_amount), 2) AS revenue,

    ROUND(
        SUM(oi.quantity * p.cost_price),
        2
    ) AS cost,

    ROUND(
        SUM(oi.total_amount)
        -
        SUM(oi.quantity * p.cost_price),
        2
    ) AS gross_profit

FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY p.category
ORDER BY gross_profit DESC;


-- ============================================================
-- 3.4 CATEGORY PROFIT MARGIN
-- Business Question:
-- Which categories are the most profitable relative to revenue?
-- ============================================================

SELECT
    p.category,

    ROUND(SUM(oi.total_amount), 2) AS revenue,

    ROUND(
        SUM(oi.total_amount)
        -
        SUM(oi.quantity * p.cost_price),
        2
    ) AS gross_profit,

    ROUND(
        (
            SUM(oi.total_amount)
            -
            SUM(oi.quantity * p.cost_price)
        )
        /
        SUM(oi.total_amount) * 100,
        2
    ) AS profit_margin_percentage

FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY p.category
ORDER BY profit_margin_percentage DESC;


-- ============================================================
-- 3.5 REVENUE BY SUB-CATEGORY
-- Business Question:
-- Which sub-categories generate the most revenue?
-- ============================================================

SELECT
    p.category,
    p.sub_category,
    ROUND(SUM(oi.total_amount), 2) AS revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY
    p.category,
    p.sub_category
ORDER BY revenue DESC;


-- ============================================================
-- 3.6 TOP 20 PRODUCTS BY REVENUE
-- Business Question:
-- Which products generate the most revenue?
-- ============================================================

SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.sub_category,
    p.brand,

    SUM(oi.quantity) AS units_sold,

    ROUND(SUM(oi.total_amount), 2) AS revenue

FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY
    p.product_id,
    p.product_name,
    p.category,
    p.sub_category,
    p.brand
ORDER BY revenue DESC
LIMIT 20;


-- ============================================================
-- 3.7 TOP 20 PRODUCTS BY UNITS SOLD
-- Business Question:
-- Which products have the highest sales volume?
-- ============================================================

SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.brand,

    SUM(oi.quantity) AS units_sold,

    ROUND(SUM(oi.total_amount), 2) AS revenue

FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY
    p.product_id,
    p.product_name,
    p.category,
    p.brand
ORDER BY units_sold DESC
LIMIT 20;


-- ============================================================
-- 3.8 TOP 20 PRODUCTS BY PROFIT
-- Business Question:
-- Which products generate the highest gross profit?
-- ============================================================

SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.brand,

    ROUND(SUM(oi.total_amount), 2) AS revenue,

    ROUND(
        SUM(oi.quantity * p.cost_price),
        2
    ) AS cost,

    ROUND(
        SUM(oi.total_amount)
        -
        SUM(oi.quantity * p.cost_price),
        2
    ) AS gross_profit

FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY
    p.product_id,
    p.product_name,
    p.category,
    p.brand
ORDER BY gross_profit DESC
LIMIT 20;


-- ============================================================
-- 3.9 BRAND PERFORMANCE
-- Business Question:
-- Which brands generate the most revenue?
-- ============================================================

SELECT
    p.brand,

    SUM(oi.quantity) AS units_sold,

    ROUND(SUM(oi.total_amount), 2) AS revenue,

    ROUND(
        SUM(oi.total_amount)
        -
        SUM(oi.quantity * p.cost_price),
        2
    ) AS gross_profit

FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY p.brand
ORDER BY revenue DESC;


-- ============================================================
-- 3.10 DISCOUNT ANALYSIS BY CATEGORY
-- Business Question:
-- Which categories receive the highest discounts?
-- ============================================================

SELECT
    p.category,

    ROUND(
        SUM(oi.quantity * oi.unit_price * oi.discount),
        2
    ) AS discount_value,

    ROUND(
        AVG(oi.discount) * 100,
        2
    ) AS average_discount_percentage

FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY p.category
ORDER BY discount_value DESC;


-- ============================================================
-- 3.11 TOP DISCOUNTED PRODUCTS
-- Business Question:
-- Which products receive the highest average discounts?
-- ============================================================

SELECT
    p.product_id,
    p.product_name,
    p.category,

    ROUND(
        AVG(oi.discount) * 100,
        2
    ) AS average_discount_percentage,

    SUM(oi.quantity) AS units_sold,

    ROUND(SUM(oi.total_amount), 2) AS revenue

FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY
    p.product_id,
    p.product_name,
    p.category
ORDER BY average_discount_percentage DESC
LIMIT 20;


-- ============================================================
-- 3.12 LOWEST REVENUE PRODUCTS
-- Business Question:
-- Which products generate the least revenue?
-- ============================================================

SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.brand,

    SUM(oi.quantity) AS units_sold,

    ROUND(SUM(oi.total_amount), 2) AS revenue

FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY
    p.product_id,
    p.product_name,
    p.category,
    p.brand
ORDER BY revenue ASC
LIMIT 20;


-- ============================================================
-- 3.13 PRODUCT PROFIT MARGIN
-- Business Question:
-- Which products have the strongest profit margins?
-- ============================================================

SELECT
    p.product_id,
    p.product_name,
    p.category,

    ROUND(SUM(oi.total_amount), 2) AS revenue,

    ROUND(
        SUM(oi.total_amount)
        -
        SUM(oi.quantity * p.cost_price),
        2
    ) AS gross_profit,

    ROUND(
        (
            SUM(oi.total_amount)
            -
            SUM(oi.quantity * p.cost_price)
        )
        /
        SUM(oi.total_amount) * 100,
        2
    ) AS profit_margin_percentage

FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY
    p.product_id,
    p.product_name,
    p.category
HAVING revenue > 0
ORDER BY profit_margin_percentage DESC
LIMIT 20;


-- ============================================================
-- SECTION 3 COMPLETE
-- ============================================================


-- ============================================================
-- SECTION 4: CUSTOMER ANALYSIS
-- ============================================================


-- ============================================================
-- 4.1 TOTAL CUSTOMERS
-- Business Question:
-- How many customers are registered?
-- ============================================================

SELECT
    COUNT(*) AS total_customers
FROM customers;


-- ============================================================
-- 4.2 CUSTOMERS WHO HAVE PLACED ORDERS
-- Business Question:
-- How many registered customers have actually purchased?
-- ============================================================

SELECT
    COUNT(DISTINCT customer_id) AS purchasing_customers
FROM orders
WHERE order_status <> 'Cancelled';


-- ============================================================
-- 4.3 CUSTOMERS WITH NO PURCHASE
-- Business Question:
-- How many registered customers have never completed an order?
-- ============================================================

SELECT
    COUNT(*) AS customers_without_purchase
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
    AND o.order_status <> 'Cancelled'
WHERE o.order_id IS NULL;


-- ============================================================
-- 4.4 CUSTOMER PURCHASE FREQUENCY
-- Business Question:
-- How many customers are one-time vs repeat customers?
-- ============================================================

SELECT
    CASE
        WHEN order_count = 1 THEN 'One-Time Customer'
        WHEN order_count >= 2 THEN 'Repeat Customer'
    END AS customer_type,
    COUNT(*) AS customer_count
FROM
(
    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS order_count
    FROM orders
    WHERE order_status <> 'Cancelled'
    GROUP BY customer_id
) customer_orders
GROUP BY
    CASE
        WHEN order_count = 1 THEN 'One-Time Customer'
        WHEN order_count >= 2 THEN 'Repeat Customer'
    END
ORDER BY customer_count DESC;


-- ============================================================
-- 4.5 REPEAT CUSTOMER RATE
-- Business Question:
-- What percentage of purchasing customers are repeat customers?
-- ============================================================

SELECT
    ROUND(
        SUM(order_count >= 2)
        /
        COUNT(*) * 100,
        2
    ) AS repeat_customer_rate_percentage
FROM
(
    SELECT
        customer_id,
        COUNT(DISTINCT order_id) AS order_count
    FROM orders
    WHERE order_status <> 'Cancelled'
    GROUP BY customer_id
) customer_orders;


-- ============================================================
-- 4.6 TOP 20 CUSTOMERS BY REVENUE
-- Business Question:
-- Which customers generate the most revenue?
-- ============================================================

SELECT
    c.customer_id,
    c.customer_name,
    c.city,
    c.state,

    COUNT(DISTINCT o.order_id) AS total_orders,

    SUM(oi.quantity) AS units_purchased,

    ROUND(SUM(oi.total_amount), 2) AS customer_revenue

FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    c.customer_id,
    c.customer_name,
    c.city,
    c.state

ORDER BY customer_revenue DESC
LIMIT 20;


-- ============================================================
-- 4.7 TOP CUSTOMERS BY ORDER FREQUENCY
-- Business Question:
-- Which customers place the most orders?
-- ============================================================

SELECT
    c.customer_id,
    c.customer_name,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(SUM(oi.total_amount), 2) AS customer_revenue

FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    c.customer_id,
    c.customer_name

ORDER BY total_orders DESC
LIMIT 20;


-- ============================================================
-- 4.8 CUSTOMER AVERAGE ORDER VALUE
-- Business Question:
-- What is the average order value per customer?
-- ============================================================

SELECT
    c.customer_id,
    c.customer_name,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(SUM(oi.total_amount), 2) AS total_revenue,

    ROUND(
        SUM(oi.total_amount)
        /
        COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value

FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    c.customer_id,
    c.customer_name

HAVING total_orders > 0

ORDER BY average_order_value DESC
LIMIT 20;


-- ============================================================
-- 4.9 CUSTOMER REVENUE BY STATE
-- Business Question:
-- Which states generate the most customer revenue?
-- ============================================================

SELECT
    c.state,

    COUNT(DISTINCT c.customer_id) AS customers,

    COUNT(DISTINCT o.order_id) AS orders,

    ROUND(SUM(oi.total_amount), 2) AS revenue

FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY c.state
ORDER BY revenue DESC;


-- ============================================================
-- 4.10 CUSTOMER REVENUE BY CITY
-- Business Question:
-- Which cities generate the most revenue?
-- ============================================================

SELECT
    c.city,
    c.state,

    COUNT(DISTINCT c.customer_id) AS customers,

    COUNT(DISTINCT o.order_id) AS orders,

    ROUND(SUM(oi.total_amount), 2) AS revenue

FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    c.city,
    c.state

ORDER BY revenue DESC
LIMIT 20;


-- ============================================================
-- 4.11 CUSTOMER REVENUE BY GENDER
-- Business Question:
-- How does revenue differ across customer genders?
-- ============================================================

SELECT
    c.gender,

    COUNT(DISTINCT c.customer_id) AS customers,

    COUNT(DISTINCT o.order_id) AS orders,

    ROUND(SUM(oi.total_amount), 2) AS revenue

FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY c.gender
ORDER BY revenue DESC;


-- ============================================================
-- 4.12 CUSTOMER REVENUE BY AGE GROUP
-- Business Question:
-- Which age groups generate the most revenue?
-- ============================================================

SELECT
    CASE
        WHEN c.age < 25 THEN 'Under 25'
        WHEN c.age BETWEEN 25 AND 34 THEN '25-34'
        WHEN c.age BETWEEN 35 AND 44 THEN '35-44'
        WHEN c.age BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55+'
    END AS age_group,

    COUNT(DISTINCT c.customer_id) AS customers,

    COUNT(DISTINCT o.order_id) AS orders,

    ROUND(SUM(oi.total_amount), 2) AS revenue

FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    CASE
        WHEN c.age < 25 THEN 'Under 25'
        WHEN c.age BETWEEN 25 AND 34 THEN '25-34'
        WHEN c.age BETWEEN 35 AND 44 THEN '35-44'
        WHEN c.age BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55+'
    END

ORDER BY revenue DESC;


-- ============================================================
-- 4.13 CUSTOMER ACQUISITION COHORT BY REGISTRATION YEAR
-- Business Question:
-- How many customers registered in each year?
-- ============================================================

SELECT
    YEAR(registration_date) AS registration_year,
    COUNT(*) AS customers_registered
FROM customers
GROUP BY YEAR(registration_date)
ORDER BY registration_year;


-- ============================================================
-- 4.14 TOP 20 HIGH-VALUE REPEAT CUSTOMERS
-- Business Question:
-- Which repeat customers are the most valuable?
-- ============================================================

SELECT
    c.customer_id,
    c.customer_name,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(SUM(oi.total_amount), 2) AS total_revenue,

    ROUND(
        SUM(oi.total_amount)
        /
        COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value

FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    c.customer_id,
    c.customer_name

HAVING total_orders >= 2

ORDER BY total_revenue DESC
LIMIT 20;


-- ============================================================
-- 4.15 CUSTOMER REVENUE CONTRIBUTION
-- Business Question:
-- What percentage of total revenue comes from each customer?
-- ============================================================

SELECT
    customer_id,
    customer_name,
    total_revenue,

    ROUND(
        total_revenue
        /
        SUM(total_revenue) OVER () * 100,
        2
    ) AS revenue_contribution_percentage

FROM
(
    SELECT
        c.customer_id,
        c.customer_name,
        SUM(oi.total_amount) AS total_revenue

    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status <> 'Cancelled'

    GROUP BY
        c.customer_id,
        c.customer_name
) customer_revenue

ORDER BY revenue_contribution_percentage DESC
LIMIT 20;


-- ============================================================
-- SECTION 4 COMPLETE
-- ============================================================



-- ============================================================
-- SECTION 5: GEOGRAPHIC & REGIONAL ANALYSIS
-- ============================================================


-- ============================================================
-- 5.1 CUSTOMERS BY STATE
-- Business Question:
-- Where are our customers located?
-- ============================================================

SELECT
    state,
    COUNT(*) AS customer_count
FROM customers
GROUP BY state
ORDER BY customer_count DESC;


-- ============================================================
-- 5.2 CUSTOMERS BY CITY
-- Business Question:
-- Which cities have the largest customer base?
-- ============================================================

SELECT
    city,
    state,
    COUNT(*) AS customer_count
FROM customers
GROUP BY
    city,
    state
ORDER BY customer_count DESC
LIMIT 20;


-- ============================================================
-- 5.3 REVENUE BY SHIPPING STATE
-- Business Question:
-- Which states generate the most sales revenue?
-- ============================================================

SELECT
    o.shipping_state AS state,

    COUNT(DISTINCT o.order_id) AS total_orders,

    COUNT(DISTINCT o.customer_id) AS customers,

    ROUND(SUM(oi.total_amount), 2) AS revenue

FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY o.shipping_state
ORDER BY revenue DESC;


-- ============================================================
-- 5.4 REVENUE BY SHIPPING CITY
-- Business Question:
-- Which cities generate the most revenue?
-- ============================================================

SELECT
    o.shipping_city AS city,
    o.shipping_state AS state,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(SUM(oi.total_amount), 2) AS revenue

FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    o.shipping_city,
    o.shipping_state

ORDER BY revenue DESC
LIMIT 20;


-- ============================================================
-- 5.5 AVERAGE ORDER VALUE BY STATE
-- Business Question:
-- Which states have customers with the highest average
-- order value?
-- ============================================================

SELECT
    shipping_state AS state,

    COUNT(*) AS total_orders,

    ROUND(
        SUM(order_total) / COUNT(*),
        2
    ) AS average_order_value

FROM
(
    SELECT
        o.order_id,
        o.shipping_state,
        SUM(oi.total_amount) AS order_total

    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status <> 'Cancelled'

    GROUP BY
        o.order_id,
        o.shipping_state
) state_orders

GROUP BY shipping_state
ORDER BY average_order_value DESC;


-- ============================================================
-- 5.6 ORDER VOLUME BY STATE
-- Business Question:
-- Which states generate the highest number of orders?
-- ============================================================

SELECT
    shipping_state AS state,
    COUNT(*) AS total_orders
FROM orders
GROUP BY shipping_state
ORDER BY total_orders DESC;


-- ============================================================
-- 5.7 CANCELLATION RATE BY STATE
-- Business Question:
-- Which states have the highest cancellation rates?
-- ============================================================

SELECT
    shipping_state AS state,

    COUNT(*) AS total_orders,

    SUM(order_status = 'Cancelled') AS cancelled_orders,

    ROUND(
        SUM(order_status = 'Cancelled')
        /
        COUNT(*) * 100,
        2
    ) AS cancellation_rate_percentage

FROM orders

GROUP BY shipping_state

ORDER BY cancellation_rate_percentage DESC;


-- ============================================================
-- 5.8 DELIVERY RATE BY STATE
-- Business Question:
-- Which states have the strongest delivery performance?
-- ============================================================

SELECT
    shipping_state AS state,

    COUNT(*) AS total_orders,

    SUM(order_status = 'Delivered') AS delivered_orders,

    ROUND(
        SUM(order_status = 'Delivered')
        /
        COUNT(*) * 100,
        2
    ) AS delivery_rate_percentage

FROM orders

GROUP BY shipping_state

ORDER BY delivery_rate_percentage DESC;


-- ============================================================
-- 5.9 AVERAGE DELIVERY TIME BY STATE
-- Business Question:
-- Which states receive orders fastest?
-- ============================================================

SELECT
    shipping_state AS state,

    COUNT(*) AS delivered_orders,

    ROUND(
        AVG(
            DATEDIFF(delivery_date, order_date)
        ),
        2
    ) AS average_delivery_days

FROM orders

WHERE order_status = 'Delivered'
AND delivery_date IS NOT NULL

GROUP BY shipping_state

ORDER BY average_delivery_days ASC;


-- ============================================================
-- 5.10 RETURN RATE BY STATE
-- Business Question:
-- Which states have the highest order return rates?
-- ============================================================

SELECT
    o.shipping_state AS state,

    COUNT(DISTINCT o.order_id) AS total_orders,

    COUNT(DISTINCT r.order_id) AS returned_orders,

    ROUND(
        COUNT(DISTINCT r.order_id)
        /
        COUNT(DISTINCT o.order_id) * 100,
        2
    ) AS return_rate_percentage

FROM orders o

LEFT JOIN returns r
    ON o.order_id = r.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY o.shipping_state

ORDER BY return_rate_percentage DESC;


-- ============================================================
-- 5.11 REGIONAL REVENUE RANKING
-- Business Question:
-- How do states rank based on revenue?
-- ============================================================

SELECT
    state,
    revenue,

    RANK() OVER (
        ORDER BY revenue DESC
    ) AS revenue_rank

FROM
(
    SELECT
        shipping_state AS state,
        ROUND(SUM(oi.total_amount), 2) AS revenue

    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status <> 'Cancelled'

    GROUP BY shipping_state
) regional_sales

ORDER BY revenue_rank;


-- ============================================================
-- 5.12 TOP CITIES BY PROFIT
-- Business Question:
-- Which cities generate the highest gross profit?
-- ============================================================

SELECT
    o.shipping_city AS city,
    o.shipping_state AS state,

    ROUND(SUM(oi.total_amount), 2) AS revenue,

    ROUND(
        SUM(oi.total_amount)
        -
        SUM(oi.quantity * p.cost_price),
        2
    ) AS gross_profit

FROM orders o

JOIN order_items oi
    ON o.order_id = oi.order_id

JOIN products p
    ON oi.product_id = p.product_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    o.shipping_city,
    o.shipping_state

ORDER BY gross_profit DESC
LIMIT 20;


-- ============================================================
-- SECTION 5 COMPLETE
-- ============================================================

-- ============================================================
-- SECTION 6: PAYMENT & ORDER OPERATIONS ANALYSIS
-- ============================================================


-- ============================================================
-- 6.1 ORDER STATUS DISTRIBUTION
-- Business Question:
-- What percentage of orders are delivered, shipped,
-- pending, or cancelled?
-- ============================================================

SELECT
    order_status,

    COUNT(*) AS total_orders,

    ROUND(
        COUNT(*) /
        SUM(COUNT(*)) OVER () * 100,
        2
    ) AS percentage_of_orders

FROM orders

GROUP BY order_status

ORDER BY total_orders DESC;


-- ============================================================
-- 6.2 PAYMENT METHOD USAGE
-- Business Question:
-- Which payment methods are most popular?
-- ============================================================

SELECT
    payment_method,

    COUNT(*) AS total_payments,

    ROUND(
        COUNT(*) /
        SUM(COUNT(*)) OVER () * 100,
        2
    ) AS usage_percentage

FROM payments

GROUP BY payment_method

ORDER BY total_payments DESC;


-- ============================================================
-- 6.3 PAYMENT STATUS DISTRIBUTION
-- Business Question:
-- How many payments are successful, failed, or pending?
-- ============================================================

SELECT
    payment_status,

    COUNT(*) AS total_payments,

    ROUND(
        COUNT(*) /
        SUM(COUNT(*)) OVER () * 100,
        2
    ) AS percentage_of_payments

FROM payments

GROUP BY payment_status

ORDER BY total_payments DESC;


-- ============================================================
-- 6.4 PAYMENT SUCCESS RATE
-- Business Question:
-- What percentage of payments are successful?
-- ============================================================

SELECT
    COUNT(*) AS total_payments,

    SUM(payment_status = 'Paid') AS successful_payments,

    SUM(payment_status = 'Failed') AS failed_payments,

    SUM(payment_status = 'Pending') AS pending_payments,

    ROUND(
        SUM(payment_status = 'Paid')
        /
        COUNT(*) * 100,
        2
    ) AS payment_success_rate_percentage

FROM payments;


-- ============================================================
-- 6.5 PAYMENT REVENUE BY METHOD
-- Business Question:
-- Which payment methods generate the most payment value?
-- ============================================================

SELECT
    payment_method,

    COUNT(*) AS transactions,

    ROUND(
        SUM(
            CASE
                WHEN payment_status = 'Paid'
                THEN payment_amount
                ELSE 0
            END
        ),
        2
    ) AS successful_payment_value

FROM payments

GROUP BY payment_method

ORDER BY successful_payment_value DESC;


-- ============================================================
-- 6.6 AVERAGE PAYMENT VALUE BY METHOD
-- Business Question:
-- What is the average successful transaction value
-- for each payment method?
-- ============================================================

SELECT
    payment_method,

    COUNT(*) AS successful_transactions,

    ROUND(
        AVG(
            CASE
                WHEN payment_status = 'Paid'
                THEN payment_amount
            END
        ),
        2
    ) AS average_payment_value

FROM payments

GROUP BY payment_method

ORDER BY average_payment_value DESC;


-- ============================================================
-- 6.7 PAYMENT FAILURE RATE BY METHOD
-- Business Question:
-- Which payment methods have the highest failure rate?
-- ============================================================

SELECT
    payment_method,

    COUNT(*) AS total_transactions,

    SUM(payment_status = 'Failed') AS failed_transactions,

    ROUND(
        SUM(payment_status = 'Failed')
        /
        COUNT(*) * 100,
        2
    ) AS failure_rate_percentage

FROM payments

GROUP BY payment_method

ORDER BY failure_rate_percentage DESC;


-- ============================================================
-- 6.8 PAYMENT STATUS BY METHOD
-- Business Question:
-- How does payment performance differ by payment method?
-- ============================================================

SELECT
    payment_method,

    SUM(payment_status = 'Paid') AS paid,

    SUM(payment_status = 'Failed') AS failed,

    SUM(payment_status = 'Pending') AS pending,

    COUNT(*) AS total_transactions

FROM payments

GROUP BY payment_method

ORDER BY total_transactions DESC;


-- ============================================================
-- 6.9 CANCELLED ORDERS BY MONTH
-- Business Question:
-- Are cancellations increasing or decreasing over time?
-- ============================================================

SELECT
    YEAR(order_date) AS order_year,

    MONTH(order_date) AS order_month,

    COUNT(*) AS cancelled_orders

FROM orders

WHERE order_status = 'Cancelled'

GROUP BY
    YEAR(order_date),
    MONTH(order_date)

ORDER BY
    order_year,
    order_month;


-- ============================================================
-- 6.10 ORDER STATUS BY MONTH
-- Business Question:
-- How does operational order volume change over time?
-- ============================================================

SELECT
    YEAR(order_date) AS order_year,

    MONTH(order_date) AS order_month,

    SUM(order_status = 'Delivered') AS delivered,

    SUM(order_status = 'Shipped') AS shipped,

    SUM(order_status = 'Pending') AS pending,

    SUM(order_status = 'Cancelled') AS cancelled

FROM orders

GROUP BY
    YEAR(order_date),
    MONTH(order_date)

ORDER BY
    order_year,
    order_month;


-- ============================================================
-- 6.11 PAYMENT VALUE BY MONTH
-- Business Question:
-- How does successful payment value change over time?
-- ============================================================

SELECT
    YEAR(payment_date) AS payment_year,

    MONTH(payment_date) AS payment_month,

    COUNT(*) AS successful_transactions,

    ROUND(
        SUM(
            CASE
                WHEN payment_status = 'Paid'
                THEN payment_amount
                ELSE 0
            END
        ),
        2
    ) AS successful_payment_value

FROM payments

GROUP BY
    YEAR(payment_date),
    MONTH(payment_date)

ORDER BY
    payment_year,
    payment_month;


-- ============================================================
-- 6.12 PAYMENT METHOD BY ORDER STATUS
-- Business Question:
-- What payment methods are associated with different
-- order outcomes?
-- ============================================================

SELECT
    p.payment_method,

    o.order_status,

    COUNT(*) AS order_count,

    ROUND(
        SUM(p.payment_amount),
        2
    ) AS payment_value

FROM payments p

JOIN orders o
    ON p.order_id = o.order_id

GROUP BY
    p.payment_method,
    o.order_status

ORDER BY
    p.payment_method,
    payment_value DESC;


-- ============================================================
-- 6.13 CANCELLED ORDER VALUE
-- Business Question:
-- What is the potential sales value of cancelled orders?
-- ============================================================

SELECT
    COUNT(DISTINCT o.order_id) AS cancelled_orders,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS cancelled_order_value

FROM orders o

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status = 'Cancelled';


-- ============================================================
-- 6.14 PAYMENT VS ORDER VALUE
-- Business Question:
-- How much payment value has been collected compared
-- with order-item value?
-- ============================================================

SELECT

    ROUND(
        (
            SELECT SUM(payment_amount)
            FROM payments
            WHERE payment_status = 'Paid'
        ),
        2
    ) AS successful_payment_value,

    ROUND(
        (
            SELECT SUM(oi.total_amount)
            FROM orders o
            JOIN order_items oi
                ON o.order_id = oi.order_id
            WHERE o.order_status <> 'Cancelled'
        ),
        2
    ) AS non_cancelled_order_value;


-- ============================================================
-- 6.15 ORDERS WITHOUT SUCCESSFUL PAYMENT
-- Business Question:
-- Are there orders that do not have a successful payment?
-- ============================================================

SELECT
    COUNT(*) AS orders_without_successful_payment

FROM orders o

LEFT JOIN payments p
    ON o.order_id = p.order_id
    AND p.payment_status = 'Paid'

WHERE o.order_status <> 'Cancelled'

AND p.order_id IS NULL;


-- ============================================================
-- SECTION 6 COMPLETE
-- ============================================================


-- ============================================================
-- SECTION 7: RETURNS & REFUND ANALYSIS
-- ============================================================


-- ============================================================
-- 7.1 TOTAL RETURNS
-- Business Question:
-- How many products/orders have been returned?
-- ============================================================


SELECT
    COUNT(*) AS total_returns
FROM returns;


-- ============================================================
-- 7.2 RETURNED ORDERS
-- Business Question:
-- How many unique orders contain returns?
-- ============================================================

SELECT
    COUNT(DISTINCT order_id) AS returned_orders
FROM returns;


-- ============================================================
-- 7.3 OVERALL RETURN RATE
-- Business Question:
-- What percentage of non-cancelled orders were returned?
-- ============================================================

SELECT
    COUNT(DISTINCT r.order_id) AS returned_orders,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(
        COUNT(DISTINCT r.order_id)
        /
        COUNT(DISTINCT o.order_id) * 100,
        2
    ) AS return_rate_percentage

FROM orders o

LEFT JOIN returns r
    ON o.order_id = r.order_id

WHERE o.order_status <> 'Cancelled';


-- ============================================================
-- 7.4 TOTAL REFUND VALUE
-- Business Question:
-- How much money has been refunded to customers?
-- ============================================================

SELECT
    ROUND(
        SUM(refund_amount),
        2
    ) AS total_refund_value
FROM returns;


-- ============================================================
-- 7.5 AVERAGE REFUND VALUE
-- Business Question:
-- What is the average refund amount?
-- ============================================================

SELECT
    COUNT(*) AS total_returns,

    ROUND(
        AVG(refund_amount),
        2
    ) AS average_refund_value,

    ROUND(
        MIN(refund_amount),
        2
    ) AS minimum_refund,

    ROUND(
        MAX(refund_amount),
        2
    ) AS maximum_refund

FROM returns;


-- ============================================================
-- 7.6 RETURN REASONS
-- Business Question:
-- Why are customers returning products?
-- ============================================================

SELECT
    return_reason,

    COUNT(*) AS return_count,

    ROUND(
        COUNT(*) /
        SUM(COUNT(*)) OVER () * 100,
        2
    ) AS percentage_of_returns

FROM returns

GROUP BY return_reason

ORDER BY return_count DESC;


-- ============================================================
-- 7.7 REFUND VALUE BY RETURN REASON
-- Business Question:
-- Which return reasons create the highest refund cost?
-- ============================================================

SELECT
    return_reason,

    COUNT(*) AS return_count,

    ROUND(
        SUM(refund_amount),
        2
    ) AS total_refund_value,

    ROUND(
        AVG(refund_amount),
        2
    ) AS average_refund_value

FROM returns

GROUP BY return_reason

ORDER BY total_refund_value DESC;


-- ============================================================
-- 7.8 RETURNS BY PRODUCT
-- Business Question:
-- Which products are returned most frequently?
-- ============================================================

SELECT
    r.product_id,
    p.product_name,
    p.category,
    p.sub_category,

    COUNT(*) AS return_count,

    ROUND(
        SUM(r.refund_amount),
        2
    ) AS refund_value

FROM returns r

JOIN products p
    ON r.product_id = p.product_id

GROUP BY
    r.product_id,
    p.product_name,
    p.category,
    p.sub_category

ORDER BY return_count DESC

LIMIT 20;


-- ============================================================
-- 7.9 RETURNS BY CATEGORY
-- Business Question:
-- Which product categories have the most returns?
-- ============================================================

SELECT
    p.category,

    COUNT(*) AS return_count,

    ROUND(
        SUM(r.refund_amount),
        2
    ) AS refund_value

FROM returns r

JOIN products p
    ON r.product_id = p.product_id

GROUP BY p.category

ORDER BY return_count DESC;


-- ============================================================
-- 7.10 RETURN RATE BY CATEGORY
-- Business Question:
-- Which categories have the highest return rates?
-- ============================================================

SELECT
    p.category,

    COUNT(DISTINCT oi.order_item_id) AS items_sold,

    COUNT(DISTINCT r.return_id) AS returned_items,

    ROUND(
        COUNT(DISTINCT r.return_id)
        /
        COUNT(DISTINCT oi.order_item_id) * 100,
        2
    ) AS return_rate_percentage

FROM order_items oi

JOIN products p
    ON oi.product_id = p.product_id

JOIN orders o
    ON oi.order_id = o.order_id

LEFT JOIN returns r
    ON oi.order_id = r.order_id
    AND oi.product_id = r.product_id

WHERE o.order_status <> 'Cancelled'

GROUP BY p.category

ORDER BY return_rate_percentage DESC;


-- ============================================================
-- 7.11 RETURN RATE BY SUB-CATEGORY
-- Business Question:
-- Which sub-categories have the highest return rates?
-- ============================================================

SELECT
    p.sub_category,

    p.category,

    COUNT(DISTINCT oi.order_item_id) AS items_sold,

    COUNT(DISTINCT r.return_id) AS returned_items,

    ROUND(
        COUNT(DISTINCT r.return_id)
        /
        COUNT(DISTINCT oi.order_item_id) * 100,
        2
    ) AS return_rate_percentage

FROM order_items oi

JOIN products p
    ON oi.product_id = p.product_id

JOIN orders o
    ON oi.order_id = o.order_id

LEFT JOIN returns r
    ON oi.order_id = r.order_id
    AND oi.product_id = r.product_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    p.sub_category,
    p.category

ORDER BY return_rate_percentage DESC;


-- ============================================================
-- 7.12 REFUND VALUE BY CATEGORY
-- Business Question:
-- Which categories cost the company the most in refunds?
-- ============================================================

SELECT
    p.category,

    COUNT(*) AS returns,

    ROUND(
        SUM(r.refund_amount),
        2
    ) AS total_refunds,

    ROUND(
        AVG(r.refund_amount),
        2
    ) AS average_refund

FROM returns r

JOIN products p
    ON r.product_id = p.product_id

GROUP BY p.category

ORDER BY total_refunds DESC;


-- ============================================================
-- 7.13 RETURNS BY MONTH
-- Business Question:
-- Are returns increasing or decreasing over time?
-- ============================================================

SELECT
    YEAR(return_date) AS return_year,

    MONTH(return_date) AS return_month,

    COUNT(*) AS return_count,

    ROUND(
        SUM(refund_amount),
        2
    ) AS refund_value

FROM returns

GROUP BY
    YEAR(return_date),
    MONTH(return_date)

ORDER BY
    return_year,
    return_month;


-- ============================================================
-- 7.14 RETURNS BY YEAR
-- Business Question:
-- How many returns occurred each year?
-- ============================================================

SELECT
    YEAR(return_date) AS return_year,

    COUNT(*) AS return_count,

    ROUND(
        SUM(refund_amount),
        2
    ) AS refund_value

FROM returns

GROUP BY YEAR(return_date)

ORDER BY return_year;


-- ============================================================
-- 7.15 TOP PRODUCTS BY REFUND VALUE
-- Business Question:
-- Which products generate the largest refund amounts?
-- ============================================================

SELECT
    p.product_id,
    p.product_name,
    p.category,

    COUNT(*) AS return_count,

    ROUND(
        SUM(r.refund_amount),
        2
    ) AS total_refund_value

FROM returns r

JOIN products p
    ON r.product_id = p.product_id

GROUP BY
    p.product_id,
    p.product_name,
    p.category

ORDER BY total_refund_value DESC

LIMIT 20;


-- ============================================================
-- 7.16 RETURN REASONS BY CATEGORY
-- Business Question:
-- What problems are customers experiencing in each category?
-- ============================================================

SELECT
    p.category,

    r.return_reason,

    COUNT(*) AS return_count,

    ROUND(
        SUM(r.refund_amount),
        2
    ) AS refund_value

FROM returns r

JOIN products p
    ON r.product_id = p.product_id

GROUP BY
    p.category,
    r.return_reason

ORDER BY
    p.category,
    return_count DESC;


-- ============================================================
-- 7.17 RETURN RATE BY PRODUCT
-- Business Question:
-- Which individual products have unusually high return rates?
-- ============================================================

SELECT
    p.product_id,
    p.product_name,
    p.category,

    COUNT(DISTINCT oi.order_item_id) AS units_sold,

    COUNT(DISTINCT r.return_id) AS returned_units,

    ROUND(
        COUNT(DISTINCT r.return_id)
        /
        COUNT(DISTINCT oi.order_item_id) * 100,
        2
    ) AS return_rate_percentage

FROM products p

JOIN order_items oi
    ON p.product_id = oi.product_id

JOIN orders o
    ON oi.order_id = o.order_id

LEFT JOIN returns r
    ON oi.order_id = r.order_id
    AND oi.product_id = r.product_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    p.product_id,
    p.product_name,
    p.category

HAVING units_sold >= 20

ORDER BY return_rate_percentage DESC

LIMIT 20;


-- ============================================================
-- 7.18 REFUND VALUE AS % OF SALES
-- Business Question:
-- What percentage of sales value is being refunded?
-- ============================================================

SELECT

    ROUND(
        (
            SELECT SUM(refund_amount)
            FROM returns
        ),
        2
    ) AS total_refund_value,

    ROUND(
        (
            SELECT SUM(oi.total_amount)
            FROM orders o
            JOIN order_items oi
                ON o.order_id = oi.order_id
            WHERE o.order_status <> 'Cancelled'
        ),
        2
    ) AS total_sales_value,

    ROUND(
        (
            SELECT SUM(refund_amount)
            FROM returns
        )
        /
        (
            SELECT SUM(oi.total_amount)
            FROM orders o
            JOIN order_items oi
                ON o.order_id = oi.order_id
            WHERE o.order_status <> 'Cancelled'
        )
        * 100,
        2
    ) AS refund_percentage_of_sales;


-- ============================================================
-- SECTION 7 COMPLETE
-- ============================================================

-- ============================================================
-- SECTION 8: PROFITABILITY & MARGIN ANALYSIS
-- ============================================================


-- ============================================================
-- 8.1 OVERALL REVENUE, COST & GROSS PROFIT
-- Business Question:
-- How much revenue and gross profit does the business generate?
-- ============================================================

SELECT

    ROUND(SUM(oi.total_amount), 2) AS total_revenue,

    ROUND(
        SUM(oi.quantity * p.cost_price),
        2
    ) AS total_product_cost,

    ROUND(
        SUM(oi.total_amount)
        -
        SUM(oi.quantity * p.cost_price),
        2
    ) AS gross_profit,

    ROUND(
        (
            SUM(oi.total_amount)
            -
            SUM(oi.quantity * p.cost_price)
        )
        /
        SUM(oi.total_amount) * 100,
        2
    ) AS gross_margin_percentage

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN products p
    ON oi.product_id = p.product_id

WHERE o.order_status <> 'Cancelled';


-- ============================================================
-- 8.2 PROFIT BY CATEGORY
-- Business Question:
-- Which product categories are the most profitable?
-- ============================================================

SELECT

    p.category,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS revenue,

    ROUND(
        SUM(oi.quantity * p.cost_price),
        2
    ) AS product_cost,

    ROUND(
        SUM(oi.total_amount)
        -
        SUM(oi.quantity * p.cost_price),
        2
    ) AS gross_profit,

    ROUND(
        (
            SUM(oi.total_amount)
            -
            SUM(oi.quantity * p.cost_price)
        )
        /
        SUM(oi.total_amount) * 100,
        2
    ) AS gross_margin_percentage

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN products p
    ON oi.product_id = p.product_id

WHERE o.order_status <> 'Cancelled'

GROUP BY p.category

ORDER BY gross_profit DESC;


-- ============================================================
-- 8.3 PROFIT BY SUB-CATEGORY
-- Business Question:
-- Which sub-categories generate the highest profit?
-- ============================================================

SELECT

    p.category,
    p.sub_category,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS revenue,

    ROUND(
        SUM(oi.quantity * p.cost_price),
        2
    ) AS product_cost,

    ROUND(
        SUM(oi.total_amount)
        -
        SUM(oi.quantity * p.cost_price),
        2
    ) AS gross_profit,

    ROUND(
        (
            SUM(oi.total_amount)
            -
            SUM(oi.quantity * p.cost_price)
        )
        /
        SUM(oi.total_amount) * 100,
        2
    ) AS gross_margin_percentage

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN products p
    ON oi.product_id = p.product_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    p.category,
    p.sub_category

ORDER BY gross_profit DESC;


-- ============================================================
-- 8.4 PROFIT BY PRODUCT
-- Business Question:
-- Which products generate the highest gross profit?
-- ============================================================

SELECT

    p.product_id,
    p.product_name,
    p.category,

    SUM(oi.quantity) AS units_sold,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS revenue,

    ROUND(
        SUM(oi.quantity * p.cost_price),
        2
    ) AS product_cost,

    ROUND(
        SUM(oi.total_amount)
        -
        SUM(oi.quantity * p.cost_price),
        2
    ) AS gross_profit,

    ROUND(
        (
            SUM(oi.total_amount)
            -
            SUM(oi.quantity * p.cost_price)
        )
        /
        SUM(oi.total_amount) * 100,
        2
    ) AS gross_margin_percentage

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN products p
    ON oi.product_id = p.product_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    p.product_id,
    p.product_name,
    p.category

ORDER BY gross_profit DESC

LIMIT 20;


-- ============================================================
-- 8.5 LOW-MARGIN PRODUCTS
-- Business Question:
-- Which products generate revenue but have weak margins?
-- ============================================================

SELECT

    p.product_id,
    p.product_name,
    p.category,

    SUM(oi.quantity) AS units_sold,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS revenue,

    ROUND(
        SUM(oi.total_amount)
        -
        SUM(oi.quantity * p.cost_price),
        2
    ) AS gross_profit,

    ROUND(
        (
            SUM(oi.total_amount)
            -
            SUM(oi.quantity * p.cost_price)
        )
        /
        SUM(oi.total_amount) * 100,
        2
    ) AS gross_margin_percentage

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN products p
    ON oi.product_id = p.product_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    p.product_id,
    p.product_name,
    p.category

HAVING revenue > 0

ORDER BY gross_margin_percentage ASC

LIMIT 20;


-- ============================================================
-- 8.6 HIGH-MARGIN PRODUCTS
-- Business Question:
-- Which products have the strongest margins?
-- ============================================================

SELECT

    p.product_id,
    p.product_name,
    p.category,

    SUM(oi.quantity) AS units_sold,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS revenue,

    ROUND(
        SUM(oi.total_amount)
        -
        SUM(oi.quantity * p.cost_price),
        2
    ) AS gross_profit,

    ROUND(
        (
            SUM(oi.total_amount)
            -
            SUM(oi.quantity * p.cost_price)
        )
        /
        SUM(oi.total_amount) * 100,
        2
    ) AS gross_margin_percentage

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN products p
    ON oi.product_id = p.product_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    p.product_id,
    p.product_name,
    p.category

HAVING units_sold >= 20

ORDER BY gross_margin_percentage DESC

LIMIT 20;


-- ============================================================
-- 8.7 PROFIT BY BRAND
-- Business Question:
-- Which brands generate the highest profit?
-- ============================================================

SELECT

    p.brand,

    SUM(oi.quantity) AS units_sold,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS revenue,

    ROUND(
        SUM(oi.quantity * p.cost_price),
        2
    ) AS product_cost,

    ROUND(
        SUM(oi.total_amount)
        -
        SUM(oi.quantity * p.cost_price),
        2
    ) AS gross_profit,

    ROUND(
        (
            SUM(oi.total_amount)
            -
            SUM(oi.quantity * p.cost_price)
        )
        /
        SUM(oi.total_amount) * 100,
        2
    ) AS gross_margin_percentage

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN products p
    ON oi.product_id = p.product_id

WHERE o.order_status <> 'Cancelled'

GROUP BY p.brand

ORDER BY gross_profit DESC

LIMIT 20;


-- ============================================================
-- 8.8 PROFIT BY MONTH
-- Business Question:
-- How does profitability change over time?
-- ============================================================

SELECT

    YEAR(o.order_date) AS order_year,
    MONTH(o.order_date) AS order_month,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS revenue,

    ROUND(
        SUM(oi.quantity * p.cost_price),
        2
    ) AS product_cost,

    ROUND(
        SUM(oi.total_amount)
        -
        SUM(oi.quantity * p.cost_price),
        2
    ) AS gross_profit,

    ROUND(
        (
            SUM(oi.total_amount)
            -
            SUM(oi.quantity * p.cost_price)
        )
        /
        SUM(oi.total_amount) * 100,
        2
    ) AS gross_margin_percentage

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN products p
    ON oi.product_id = p.product_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    YEAR(o.order_date),
    MONTH(o.order_date)

ORDER BY
    order_year,
    order_month;


-- ============================================================
-- 8.9 PROFIT BY YEAR
-- Business Question:
-- Is annual profitability improving?
-- ============================================================

SELECT

    YEAR(o.order_date) AS order_year,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS revenue,

    ROUND(
        SUM(oi.quantity * p.cost_price),
        2
    ) AS product_cost,

    ROUND(
        SUM(oi.total_amount)
        -
        SUM(oi.quantity * p.cost_price),
        2
    ) AS gross_profit,

    ROUND(
        (
            SUM(oi.total_amount)
            -
            SUM(oi.quantity * p.cost_price)
        )
        /
        SUM(oi.total_amount) * 100,
        2
    ) AS gross_margin_percentage

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN products p
    ON oi.product_id = p.product_id

WHERE o.order_status <> 'Cancelled'

GROUP BY YEAR(o.order_date)

ORDER BY order_year;


-- ============================================================
-- 8.10 DISCOUNT IMPACT
-- Business Question:
-- How much revenue is being given away through discounts?
-- ============================================================

SELECT

    ROUND(
        SUM(
            oi.quantity
            * oi.unit_price
            * oi.discount
        ),
        2
    ) AS total_discount_value,

    ROUND(
        SUM(
            oi.quantity
            * oi.unit_price
        ),
        2
    ) AS gross_sales_before_discount,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS net_sales_after_discount

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

WHERE o.order_status <> 'Cancelled';


-- ============================================================
-- 8.11 PROFITABILITY BY DISCOUNT BAND
-- Business Question:
-- How does discounting affect profitability?
-- ============================================================

SELECT

    CASE
        WHEN oi.discount = 0 THEN 'No Discount'
        WHEN oi.discount <= 0.10 THEN '0-10%'
        WHEN oi.discount <= 0.20 THEN '10-20%'
        WHEN oi.discount <= 0.30 THEN '20-30%'
        ELSE '30%+'
    END AS discount_band,

    SUM(oi.quantity) AS units_sold,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS revenue,

    ROUND(
        SUM(oi.quantity * p.cost_price),
        2
    ) AS product_cost,

    ROUND(
        SUM(oi.total_amount)
        -
        SUM(oi.quantity * p.cost_price),
        2
    ) AS gross_profit,

    ROUND(
        (
            SUM(oi.total_amount)
            -
            SUM(oi.quantity * p.cost_price)
        )
        /
        SUM(oi.total_amount) * 100,
        2
    ) AS gross_margin_percentage

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN products p
    ON oi.product_id = p.product_id

WHERE o.order_status <> 'Cancelled'

GROUP BY discount_band

ORDER BY
    MIN(oi.discount);


-- ============================================================
-- 8.12 PROFIT BY CATEGORY AFTER REFUNDS
-- Business Question:
-- What is the approximate profit after accounting for refunds?
-- ============================================================

SELECT

    p.category,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS sales_value,

    ROUND(
        SUM(oi.quantity * p.cost_price),
        2
    ) AS product_cost,

    ROUND(
        COALESCE(
            SUM(r.refund_amount),
            0
        ),
        2
    ) AS refund_value,

    ROUND(
        SUM(oi.total_amount)
        -
        SUM(oi.quantity * p.cost_price)
        -
        COALESCE(SUM(r.refund_amount), 0),
        2
    ) AS profit_after_refunds

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN products p
    ON oi.product_id = p.product_id

LEFT JOIN returns r
    ON oi.order_id = r.order_id
    AND oi.product_id = r.product_id

WHERE o.order_status <> 'Cancelled'

GROUP BY p.category

ORDER BY profit_after_refunds DESC;


-- ============================================================
-- SECTION 8 COMPLETE
-- ============================================================

-- ============================================================
-- SECTION 9: TIME-SERIES & TREND ANALYSIS
-- ============================================================


-- ============================================================
-- 9.1 MONTHLY SALES PERFORMANCE
-- Business Question:
-- How much revenue does the business generate each month?
-- ============================================================

SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,

    COUNT(DISTINCT o.order_id) AS total_orders,

    SUM(oi.quantity) AS units_sold,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS revenue

FROM orders o

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    DATE_FORMAT(o.order_date, '%Y-%m')

ORDER BY sales_month;


-- ============================================================
-- 9.2 MONTHLY REVENUE + PROFIT
-- Business Question:
-- How does profitability change month by month?
-- ============================================================

SELECT

    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS revenue,

    ROUND(
        SUM(oi.quantity * p.cost_price),
        2
    ) AS product_cost,

    ROUND(
        SUM(oi.total_amount)
        -
        SUM(oi.quantity * p.cost_price),
        2
    ) AS gross_profit,

    ROUND(
        (
            SUM(oi.total_amount)
            -
            SUM(oi.quantity * p.cost_price)
        )
        /
        SUM(oi.total_amount) * 100,
        2
    ) AS gross_margin_percentage

FROM orders o

JOIN order_items oi
    ON o.order_id = oi.order_id

JOIN products p
    ON oi.product_id = p.product_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    DATE_FORMAT(o.order_date, '%Y-%m')

ORDER BY sales_month;


-- ============================================================
-- 9.3 MONTH-OVER-MONTH REVENUE GROWTH
-- Business Question:
-- Is revenue increasing or decreasing compared with the
-- previous month?
-- ============================================================

WITH monthly_sales AS (

    SELECT

        DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,

        SUM(oi.total_amount) AS revenue

    FROM orders o

    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status <> 'Cancelled'

    GROUP BY
        DATE_FORMAT(o.order_date, '%Y-%m')
),

sales_with_previous AS (

    SELECT

        sales_month,

        revenue,

        LAG(revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue

    FROM monthly_sales
)

SELECT

    sales_month,

    ROUND(revenue, 2) AS revenue,

    ROUND(
        previous_month_revenue,
        2
    ) AS previous_month_revenue,

    ROUND(
        revenue - previous_month_revenue,
        2
    ) AS revenue_change,

    ROUND(
        (
            revenue - previous_month_revenue
        )
        /
        previous_month_revenue * 100,
        2
    ) AS mom_growth_percentage

FROM sales_with_previous

ORDER BY sales_month;


-- ============================================================
-- 9.4 MONTH-OVER-MONTH ORDER GROWTH
-- Business Question:
-- Is the number of orders increasing?
-- ============================================================

WITH monthly_orders AS (

    SELECT

        DATE_FORMAT(order_date, '%Y-%m') AS order_month,

        COUNT(*) AS total_orders

    FROM orders

    WHERE order_status <> 'Cancelled'

    GROUP BY
        DATE_FORMAT(order_date, '%Y-%m')
),

orders_with_previous AS (

    SELECT

        order_month,

        total_orders,

        LAG(total_orders) OVER (
            ORDER BY order_month
        ) AS previous_month_orders

    FROM monthly_orders
)

SELECT

    order_month,

    total_orders,

    previous_month_orders,

    total_orders - previous_month_orders
        AS order_change,

    ROUND(
        (
            total_orders - previous_month_orders
        )
        /
        previous_month_orders * 100,
        2
    ) AS mom_order_growth_percentage

FROM orders_with_previous

ORDER BY order_month;


-- ============================================================
-- 9.5 MONTHLY AVERAGE ORDER VALUE
-- Business Question:
-- Is the average customer order value increasing?
-- ============================================================

SELECT

    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS revenue,

    ROUND(
        SUM(oi.total_amount)
        /
        COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value

FROM orders o

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    DATE_FORMAT(o.order_date, '%Y-%m')

ORDER BY sales_month;


-- ============================================================
-- 9.6 MONTHLY ACTIVE CUSTOMERS
-- Business Question:
-- How many unique customers purchase each month?
-- ============================================================

SELECT

    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,

    COUNT(
        DISTINCT o.customer_id
    ) AS active_customers

FROM orders o

WHERE o.order_status <> 'Cancelled'

GROUP BY
    DATE_FORMAT(o.order_date, '%Y-%m')

ORDER BY sales_month;


-- ============================================================
-- 9.7 MONTHLY UNITS SOLD
-- Business Question:
-- How many products are sold each month?
-- ============================================================

SELECT

    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,

    SUM(oi.quantity) AS units_sold

FROM orders o

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    DATE_FORMAT(o.order_date, '%Y-%m')

ORDER BY sales_month;


-- ============================================================
-- 9.8 YEARLY PERFORMANCE
-- Business Question:
-- How does the business perform year over year?
-- ============================================================

SELECT

    YEAR(o.order_date) AS sales_year,

    COUNT(DISTINCT o.order_id) AS total_orders,

    COUNT(
        DISTINCT o.customer_id
    ) AS unique_customers,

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
    YEAR(o.order_date)

ORDER BY sales_year;


-- ============================================================
-- 9.9 YEAR-OVER-YEAR REVENUE GROWTH
-- Business Question:
-- How quickly is annual revenue growing?
-- ============================================================

WITH yearly_sales AS (

    SELECT

        YEAR(o.order_date) AS sales_year,

        SUM(oi.total_amount) AS revenue

    FROM orders o

    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status <> 'Cancelled'

    GROUP BY
        YEAR(o.order_date)
),

yearly_with_previous AS (

    SELECT

        sales_year,

        revenue,

        LAG(revenue) OVER (
            ORDER BY sales_year
        ) AS previous_year_revenue

    FROM yearly_sales
)

SELECT

    sales_year,

    ROUND(
        revenue,
        2
    ) AS revenue,

    ROUND(
        previous_year_revenue,
        2
    ) AS previous_year_revenue,

    ROUND(
        revenue - previous_year_revenue,
        2
    ) AS revenue_change,

    ROUND(
        (
            revenue - previous_year_revenue
        )
        /
        previous_year_revenue * 100,
        2
    ) AS yoy_growth_percentage

FROM yearly_with_previous

ORDER BY sales_year;


-- ============================================================
-- 9.10 SALES BY DAY OF WEEK
-- Business Question:
-- Which days generate the most sales?
-- ============================================================

SELECT

    DAYNAME(o.order_date) AS day_of_week,

    DAYOFWEEK(o.order_date) AS day_number,

    COUNT(DISTINCT o.order_id) AS total_orders,

    SUM(oi.quantity) AS units_sold,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS revenue

FROM orders o

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY

    DAYNAME(o.order_date),

    DAYOFWEEK(o.order_date)

ORDER BY
    day_number;


-- ============================================================
-- 9.11 SALES BY MONTH OF YEAR
-- Business Question:
-- Which months are historically strongest?
-- ============================================================

SELECT

    MONTH(o.order_date) AS month_number,

    MONTHNAME(o.order_date) AS month_name,

    COUNT(DISTINCT o.order_id) AS total_orders,

    SUM(oi.quantity) AS units_sold,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS revenue

FROM orders o

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY

    MONTH(o.order_date),

    MONTHNAME(o.order_date)

ORDER BY
    month_number;


-- ============================================================
-- 9.12 BEST SALES MONTHS
-- Business Question:
-- Which individual months generated the highest revenue?
-- ============================================================

SELECT

    DATE_FORMAT(
        o.order_date,
        '%Y-%m'
    ) AS sales_month,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS revenue

FROM orders o

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    DATE_FORMAT(
        o.order_date,
        '%Y-%m'
    )

ORDER BY revenue DESC

LIMIT 10;


-- ============================================================
-- 9.13 WORST SALES MONTHS
-- Business Question:
-- Which months generated the lowest revenue?
-- ============================================================

SELECT

    DATE_FORMAT(
        o.order_date,
        '%Y-%m'
    ) AS sales_month,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS revenue

FROM orders o

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY
    DATE_FORMAT(
        o.order_date,
        '%Y-%m'
    )

ORDER BY revenue ASC

LIMIT 10;


-- ============================================================
-- 9.14 ORDER STATUS TREND BY MONTH
-- Business Question:
-- How do order statuses change over time?
-- ============================================================

SELECT

    DATE_FORMAT(
        order_date,
        '%Y-%m'
    ) AS order_month,

    order_status,

    COUNT(*) AS order_count

FROM orders

GROUP BY

    DATE_FORMAT(
        order_date,
        '%Y-%m'
    ),

    order_status

ORDER BY

    order_month,

    order_status;


-- ============================================================
-- 9.15 DELIVERY PERFORMANCE BY MONTH
-- Business Question:
-- How many orders are delivered each month?
-- ============================================================

SELECT

    DATE_FORMAT(
        delivery_date,
        '%Y-%m'
    ) AS delivery_month,

    COUNT(*) AS delivered_orders

FROM orders

WHERE order_status = 'Delivered'

GROUP BY

    DATE_FORMAT(
        delivery_date,
        '%Y-%m'
    )

ORDER BY delivery_month;


-- ============================================================
-- 9.16 AVERAGE DELIVERY TIME BY MONTH
-- Business Question:
-- Is delivery speed improving over time?
-- ============================================================

SELECT

    DATE_FORMAT(
        delivery_date,
        '%Y-%m'
    ) AS delivery_month,

    COUNT(*) AS delivered_orders,

    ROUND(
        AVG(
            DATEDIFF(
                delivery_date,
                order_date
            )
        ),
        2
    ) AS average_delivery_days,

    MIN(
        DATEDIFF(
            delivery_date,
            order_date
        )
    ) AS fastest_delivery_days,

    MAX(
        DATEDIFF(
            delivery_date,
            order_date
        )
    ) AS slowest_delivery_days

FROM orders

WHERE order_status = 'Delivered'

GROUP BY

    DATE_FORMAT(
        delivery_date,
        '%Y-%m'
    )

ORDER BY delivery_month;


-- ============================================================
-- SECTION 9 COMPLETE
-- ============================================================


-- ============================================================
-- SECTION 10: ADVANCED CUSTOMER & PRODUCT INSIGHTS
-- ============================================================


-- ============================================================
-- 10.1 ONE-TIME VS REPEAT CUSTOMERS
-- Business Question:
-- How many customers purchased once versus multiple times?
-- ============================================================

WITH customer_orders AS (

    SELECT

        customer_id,

        COUNT(DISTINCT order_id) AS order_count

    FROM orders

    WHERE order_status <> 'Cancelled'

    GROUP BY customer_id
)

SELECT

    CASE
        WHEN order_count = 1
            THEN 'One-Time Customer'

        WHEN order_count > 1
            THEN 'Repeat Customer'
    END AS customer_type,

    COUNT(*) AS customer_count

FROM customer_orders

GROUP BY

    CASE
        WHEN order_count = 1
            THEN 'One-Time Customer'

        WHEN order_count > 1
            THEN 'Repeat Customer'
    END

ORDER BY customer_count DESC;


-- ============================================================
-- 10.2 CUSTOMER ORDER FREQUENCY
-- Business Question:
-- How frequently do customers place orders?
-- ============================================================

SELECT

    c.customer_id,
    c.customer_name,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS total_spend

FROM customers c

JOIN orders o
    ON c.customer_id = o.customer_id

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY

    c.customer_id,
    c.customer_name

ORDER BY total_orders DESC

LIMIT 20;


-- ============================================================
-- 10.3 TOP CUSTOMERS BY REVENUE
-- Business Question:
-- Who are the highest-value customers?
-- ============================================================

SELECT

    c.customer_id,
    c.customer_name,
    c.city,
    c.state,

    COUNT(DISTINCT o.order_id) AS total_orders,

    SUM(oi.quantity) AS units_purchased,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS lifetime_revenue

FROM customers c

JOIN orders o
    ON c.customer_id = o.customer_id

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY

    c.customer_id,
    c.customer_name,
    c.city,
    c.state

ORDER BY lifetime_revenue DESC

LIMIT 20;


-- ============================================================
-- 10.4 CUSTOMER LIFETIME VALUE
-- Business Question:
-- What is the average lifetime revenue per customer?
-- ============================================================

WITH customer_revenue AS (

    SELECT

        o.customer_id,

        SUM(oi.total_amount) AS revenue

    FROM orders o

    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status <> 'Cancelled'

    GROUP BY o.customer_id
)

SELECT

    COUNT(*) AS purchasing_customers,

    ROUND(
        AVG(revenue),
        2
    ) AS average_customer_lifetime_value,

    ROUND(
        MIN(revenue),
        2
    ) AS minimum_customer_value,

    ROUND(
        MAX(revenue),
        2
    ) AS maximum_customer_value,

    ROUND(
        SUM(revenue),
        2
    ) AS total_customer_revenue

FROM customer_revenue;


-- ============================================================
-- 10.5 CUSTOMER SPENDING SEGMENTS
-- Business Question:
-- How are customers distributed by spending level?
-- ============================================================

WITH customer_revenue AS (

    SELECT

        o.customer_id,

        SUM(oi.total_amount) AS total_spend

    FROM orders o

    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status <> 'Cancelled'

    GROUP BY o.customer_id
)

SELECT

    CASE

        WHEN total_spend < 5000
            THEN 'Low Value'

        WHEN total_spend < 15000
            THEN 'Medium Value'

        WHEN total_spend < 30000
            THEN 'High Value'

        ELSE 'Very High Value'

    END AS customer_segment,

    COUNT(*) AS customer_count,

    ROUND(
        SUM(total_spend),
        2
    ) AS segment_revenue,

    ROUND(
        AVG(total_spend),
        2
    ) AS average_customer_spend

FROM customer_revenue

GROUP BY

    CASE

        WHEN total_spend < 5000
            THEN 'Low Value'

        WHEN total_spend < 15000
            THEN 'Medium Value'

        WHEN total_spend < 30000
            THEN 'High Value'

        ELSE 'Very High Value'

    END

ORDER BY segment_revenue DESC;


-- ============================================================
-- 10.6 CUSTOMER RECENCY
-- Business Question:
-- Which customers purchased most recently?
-- ============================================================

SELECT

    c.customer_id,
    c.customer_name,

    MAX(o.order_date) AS last_order_date,

    DATEDIFF(
        (
            SELECT MAX(order_date)
            FROM orders
        ),
        MAX(o.order_date)
    ) AS days_since_last_order,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS total_spend

FROM customers c

JOIN orders o
    ON c.customer_id = o.customer_id

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY

    c.customer_id,
    c.customer_name

ORDER BY days_since_last_order ASC

LIMIT 20;


-- ============================================================
-- 10.7 CUSTOMER MONETARY VALUE
-- Business Question:
-- Which customers have generated the most revenue?
-- ============================================================

SELECT

    c.customer_id,
    c.customer_name,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS monetary_value,

    COUNT(DISTINCT o.order_id) AS frequency

FROM customers c

JOIN orders o
    ON c.customer_id = o.customer_id

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY

    c.customer_id,
    c.customer_name

ORDER BY monetary_value DESC

LIMIT 20;


-- ============================================================
-- 10.8 RFM-STYLE CUSTOMER ANALYSIS
-- Business Question:
-- Which customers are recent, frequent and high-spending?
-- ============================================================

WITH customer_rfm AS (

    SELECT

        o.customer_id,

        DATEDIFF(
            (
                SELECT MAX(order_date)
                FROM orders
            ),
            MAX(o.order_date)
        ) AS recency_days,

        COUNT(DISTINCT o.order_id) AS frequency,

        SUM(oi.total_amount) AS monetary_value

    FROM orders o

    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status <> 'Cancelled'

    GROUP BY o.customer_id
)

SELECT

    customer_id,

    recency_days,

    frequency,

    ROUND(
        monetary_value,
        2
    ) AS monetary_value,

    CASE

        WHEN recency_days <= 30
             AND frequency >= 5
             AND monetary_value >= 30000
            THEN 'VIP / Champions'

        WHEN recency_days <= 60
             AND frequency >= 3
            THEN 'Loyal Customers'

        WHEN recency_days <= 90
             AND frequency >= 2
            THEN 'Potential Loyalists'

        WHEN recency_days > 180
             AND frequency >= 2
            THEN 'At Risk'

        WHEN recency_days > 180
            THEN 'Inactive'

        ELSE 'Regular Customers'

    END AS customer_segment

FROM customer_rfm

ORDER BY monetary_value DESC;


-- ============================================================
-- 10.9 RFM SEGMENT SUMMARY
-- Business Question:
-- How many customers belong to each RFM segment?
-- ============================================================

WITH customer_rfm AS (

    SELECT

        o.customer_id,

        DATEDIFF(
            (
                SELECT MAX(order_date)
                FROM orders
            ),
            MAX(o.order_date)
        ) AS recency_days,

        COUNT(DISTINCT o.order_id) AS frequency,

        SUM(oi.total_amount) AS monetary_value

    FROM orders o

    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status <> 'Cancelled'

    GROUP BY o.customer_id
),

segmented_customers AS (

    SELECT

        customer_id,

        CASE

            WHEN recency_days <= 30
                 AND frequency >= 5
                 AND monetary_value >= 30000
                THEN 'VIP / Champions'

            WHEN recency_days <= 60
                 AND frequency >= 3
                THEN 'Loyal Customers'

            WHEN recency_days <= 90
                 AND frequency >= 2
                THEN 'Potential Loyalists'

            WHEN recency_days > 180
                 AND frequency >= 2
                THEN 'At Risk'

            WHEN recency_days > 180
                THEN 'Inactive'

            ELSE 'Regular Customers'

        END AS customer_segment,

        monetary_value

    FROM customer_rfm
)

SELECT

    customer_segment,

    COUNT(*) AS customer_count,

    ROUND(
        SUM(monetary_value),
        2
    ) AS segment_revenue,

    ROUND(
        AVG(monetary_value),
        2
    ) AS average_customer_value

FROM segmented_customers

GROUP BY customer_segment

ORDER BY segment_revenue DESC;


-- ============================================================
-- 10.10 CUSTOMER PURCHASE BY CATEGORY
-- Business Question:
-- What categories does each customer spend money on?
-- ============================================================

SELECT

    c.customer_id,
    c.customer_name,

    p.category,

    COUNT(DISTINCT o.order_id) AS orders,

    SUM(oi.quantity) AS units_purchased,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS category_spend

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
    p.category

ORDER BY

    c.customer_id,
    category_spend DESC;


-- ============================================================
-- 10.11 MOST POPULAR PRODUCT COMBINATIONS
-- Business Question:
-- Which products are frequently purchased together?
-- ============================================================

SELECT

    oi1.product_id AS product_1,

    p1.product_name AS product_1_name,

    oi2.product_id AS product_2,

    p2.product_name AS product_2_name,

    COUNT(DISTINCT oi1.order_id) AS orders_together

FROM order_items oi1

JOIN order_items oi2
    ON oi1.order_id = oi2.order_id
    AND oi1.product_id < oi2.product_id

JOIN products p1
    ON oi1.product_id = p1.product_id

JOIN products p2
    ON oi2.product_id = p2.product_id

GROUP BY

    oi1.product_id,
    p1.product_name,

    oi2.product_id,
    p2.product_name

ORDER BY orders_together DESC

LIMIT 20;


-- ============================================================
-- 10.12 CUSTOMER ORDER SIZE
-- Business Question:
-- What is the typical number of items per order?
-- ============================================================

WITH order_size AS (

    SELECT

        o.order_id,

        o.customer_id,

        SUM(oi.quantity) AS items_per_order,

        SUM(oi.total_amount) AS order_value

    FROM orders o

    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status <> 'Cancelled'

    GROUP BY

        o.order_id,
        o.customer_id
)

SELECT

    ROUND(
        AVG(items_per_order),
        2
    ) AS average_items_per_order,

    ROUND(
        AVG(order_value),
        2
    ) AS average_order_value,

    MIN(items_per_order) AS minimum_items,

    MAX(items_per_order) AS maximum_items

FROM order_size;


-- ============================================================
-- 10.13 CUSTOMERS WITH HIGH ORDER FREQUENCY
-- Business Question:
-- Which customers purchase most frequently?
-- ============================================================

SELECT

    c.customer_id,
    c.customer_name,

    COUNT(DISTINCT o.order_id) AS order_count,

    ROUND(
        SUM(oi.total_amount),
        2
    ) AS total_spend

FROM customers c

JOIN orders o
    ON c.customer_id = o.customer_id

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status <> 'Cancelled'

GROUP BY

    c.customer_id,
    c.customer_name

HAVING order_count >= 5

ORDER BY order_count DESC;


-- ============================================================
-- 10.14 AT-RISK HIGH-VALUE CUSTOMERS
-- Business Question:
-- Which valuable customers have not purchased recently?
-- ============================================================

WITH customer_metrics AS (

    SELECT

        o.customer_id,

        MAX(o.order_date) AS last_order_date,

        COUNT(DISTINCT o.order_id) AS order_count,

        SUM(oi.total_amount) AS total_spend

    FROM orders o

    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status <> 'Cancelled'

    GROUP BY o.customer_id
)

SELECT

    c.customer_id,
    c.customer_name,
    c.city,
    c.state,

    cm.last_order_date,

    DATEDIFF(
        (
            SELECT MAX(order_date)
            FROM orders
        ),
        cm.last_order_date
    ) AS days_since_last_order,

    cm.order_count,

    ROUND(
        cm.total_spend,
        2
    ) AS total_spend

FROM customer_metrics cm

JOIN customers c
    ON cm.customer_id = c.customer_id

WHERE

    DATEDIFF(
        (
            SELECT MAX(order_date)
            FROM orders
        ),
        cm.last_order_date
    ) > 180

    AND cm.total_spend >= 30000

ORDER BY cm.total_spend DESC;


-- ============================================================
-- 10.15 CUSTOMER CONTRIBUTION TO TOTAL REVENUE
-- Business Question:
-- How much revenue comes from each customer?
-- ============================================================

WITH customer_revenue AS (

    SELECT

        o.customer_id,

        SUM(oi.total_amount) AS revenue

    FROM orders o

    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status <> 'Cancelled'

    GROUP BY o.customer_id
)

SELECT

    c.customer_id,
    c.customer_name,

    ROUND(
        cr.revenue,
        2
    ) AS customer_revenue,

    ROUND(
        cr.revenue
        /
        (
            SELECT SUM(revenue)
            FROM customer_revenue
        ) * 100,
        2
    ) AS revenue_contribution_percentage

FROM customer_revenue cr

JOIN customers c
    ON cr.customer_id = c.customer_id

ORDER BY customer_revenue DESC

LIMIT 20;


-- ============================================================
-- SECTION 10 COMPLETE
-- ============================================================