-- ============================================================
-- E-COMMERCE ANALYTICS PROJECT
-- TABLE CREATION SCRIPT
-- ============================================================

USE ecommerce_analytics;


-- ============================================================
-- 1. CUSTOMERS TABLE
-- ============================================================

CREATE TABLE IF NOT EXISTS customers (
    customer_id VARCHAR(20) NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    gender VARCHAR(20) NOT NULL,
    age INT NOT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    registration_date DATE NOT NULL,

    CONSTRAINT pk_customers
        PRIMARY KEY (customer_id)
);


-- ============================================================
-- 2. PRODUCTS TABLE
-- ============================================================

CREATE TABLE IF NOT EXISTS products (
    product_id VARCHAR(20) NOT NULL,
    product_name VARCHAR(200) NOT NULL,
    category VARCHAR(100) NOT NULL,
    sub_category VARCHAR(100) NOT NULL,
    brand VARCHAR(100) NOT NULL,
    cost_price DECIMAL(12,2) NOT NULL,
    selling_price DECIMAL(12,2) NOT NULL,

    CONSTRAINT pk_products
        PRIMARY KEY (product_id)
);


-- ============================================================
-- 3. ORDERS TABLE
-- ============================================================

CREATE TABLE IF NOT EXISTS orders (
    order_id VARCHAR(20) NOT NULL,
    customer_id VARCHAR(20) NOT NULL,
    order_date DATE NOT NULL,
    order_status VARCHAR(30) NOT NULL,
    shipping_city VARCHAR(100) NOT NULL,
    shipping_state VARCHAR(100) NOT NULL,
    delivery_date DATE NULL,

    CONSTRAINT pk_orders
        PRIMARY KEY (order_id),

    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);


-- ============================================================
-- 4. ORDER ITEMS TABLE
-- ============================================================

CREATE TABLE IF NOT EXISTS order_items (
    order_item_id VARCHAR(20) NOT NULL,
    order_id VARCHAR(20) NOT NULL,
    product_id VARCHAR(20) NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(12,2) NOT NULL,
    discount DECIMAL(5,4) NOT NULL,
    total_amount DECIMAL(14,2) NOT NULL,

    CONSTRAINT pk_order_items
        PRIMARY KEY (order_item_id),

    CONSTRAINT fk_order_items_order
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id),

    CONSTRAINT fk_order_items_product
        FOREIGN KEY (product_id)
        REFERENCES products(product_id)
);


-- ============================================================
-- 5. PAYMENTS TABLE
-- ============================================================

CREATE TABLE IF NOT EXISTS payments (
    payment_id VARCHAR(20) NOT NULL,
    order_id VARCHAR(20) NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    payment_date DATE NOT NULL,
    payment_amount DECIMAL(14,2) NOT NULL,
    payment_status VARCHAR(30) NOT NULL,

    CONSTRAINT pk_payments
        PRIMARY KEY (payment_id),

    CONSTRAINT fk_payments_order
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
);


-- ============================================================
-- 6. RETURNS TABLE
-- ============================================================

CREATE TABLE IF NOT EXISTS returns (
    return_id VARCHAR(20) NOT NULL,
    order_id VARCHAR(20) NOT NULL,
    product_id VARCHAR(20) NOT NULL,
    return_date DATE NOT NULL,
    return_reason VARCHAR(100) NOT NULL,
    refund_amount DECIMAL(14,2) NOT NULL,

    CONSTRAINT pk_returns
        PRIMARY KEY (return_id),

    CONSTRAINT fk_returns_order
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id),

    CONSTRAINT fk_returns_product
        FOREIGN KEY (product_id)
        REFERENCES products(product_id)
);


-- ============================================================
-- TABLE CREATION COMPLETE
-- ============================================================

SHOW TABLES;