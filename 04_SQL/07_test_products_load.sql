USE ecommerce_analytics;

LOAD DATA LOCAL INFILE
'D:/E-Commerce-Analytics/03_Data_Cleaning/mysql_ready/Products.csv'
INTO TABLE products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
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

SELECT COUNT(*) AS product_count
FROM products;


USE ecommerce_analytics;

LOAD DATA INFILE
'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Customers.csv'
INTO TABLE customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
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



LOAD DATA LOCAL INFILE
'D:/E-Commerce-Analytics/03_Data_Cleaning/mysql_ready/Orders.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    order_id,
    customer_id,
    order_date,
    order_status,
    shipping_city,
    shipping_state,
    delivery_date
);