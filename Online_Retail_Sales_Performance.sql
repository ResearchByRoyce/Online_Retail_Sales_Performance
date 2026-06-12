-- Milestone 1: Understand and import the dataset

DROP TABLE IF EXISTS online_retail_raw;

CREATE TABLE online_retail_raw (
    customer_id INTEGER,
    order_date DATE,
    product_id INTEGER,
    category_id INTEGER,
    category_name VARCHAR(100),
    product_name VARCHAR(150),
    quantity INTEGER,
    price NUMERIC(10, 2),
    payment_method VARCHAR(50),
    city VARCHAR(120),
    review_score VARCHAR(20),
    gender VARCHAR(20),
    age INTEGER
);


-- Look at the first few rows.
SELECT *
FROM online_retail_raw
LIMIT 20;

-- Count how many rows are in the raw table.
SELECT COUNT(*) AS total_raw_rows
FROM online_retail_raw;

-- Check the first and latest order date.
SELECT
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date
FROM online_retail_raw;

-- See which product categories appear the most.
SELECT
    category_name,
    COUNT(*) AS row_count
FROM online_retail_raw
GROUP BY category_name
ORDER BY row_count DESC;

-- See which payment methods are used the most.
SELECT
    payment_method,
    COUNT(*) AS row_count
FROM online_retail_raw
GROUP BY payment_method
ORDER BY row_count DESC;

-- Milestone 2: Clean the data

-- Check missing values in each column.
-- I use CASE here because it is easier to read than advanced SQL syntax.
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS missing_customer_id,
    SUM(CASE WHEN order_date IS NULL THEN 1 ELSE 0 END) AS missing_order_date,
    SUM(CASE WHEN product_id IS NULL THEN 1 ELSE 0 END) AS missing_product_id,
    SUM(CASE WHEN category_id IS NULL THEN 1 ELSE 0 END) AS missing_category_id,
    SUM(CASE WHEN category_name IS NULL OR TRIM(category_name) = '' THEN 1 ELSE 0 END) AS missing_category_name,
    SUM(CASE WHEN product_name IS NULL OR TRIM(product_name) = '' THEN 1 ELSE 0 END) AS missing_product_name,
    SUM(CASE WHEN quantity IS NULL THEN 1 ELSE 0 END) AS missing_quantity,
    SUM(CASE WHEN price IS NULL THEN 1 ELSE 0 END) AS missing_price,
    SUM(CASE WHEN payment_method IS NULL OR TRIM(payment_method) = '' THEN 1 ELSE 0 END) AS missing_payment_method,
    SUM(CASE WHEN city IS NULL OR TRIM(city) = '' THEN 1 ELSE 0 END) AS missing_city,
    SUM(CASE WHEN review_score IS NULL THEN 1 ELSE 0 END) AS missing_review_score,
    SUM(CASE WHEN gender IS NULL OR TRIM(gender) = '' THEN 1 ELSE 0 END) AS missing_gender,
    SUM(CASE WHEN age IS NULL THEN 1 ELSE 0 END) AS missing_age
FROM online_retail_raw;

-- Check if the same full row appears more than once.
SELECT
    customer_id,
    order_date,
    product_id,
    category_id,
    category_name,
    product_name,
    quantity,
    price,
    payment_method,
    city,
    review_score,
    gender,
    age,
    COUNT(*) AS duplicate_count
FROM online_retail_raw
GROUP BY
    customer_id,
    order_date,
    product_id,
    category_id,
    category_name,
    product_name,
    quantity,
    price,
    payment_method,
    city,
    review_score,
    gender,
    age
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;

-- Make a cleaner version of the table for analysis.
-- This keeps good rows and adds simple columns like revenue and age_group.
DROP VIEW IF EXISTS retail_clean CASCADE;

CREATE VIEW retail_clean AS
SELECT
    customer_id,
    order_date,
    DATE_TRUNC('month', order_date)::DATE AS order_month,
    product_id,
    category_id,
    INITCAP(TRIM(category_name)) AS category_name,
    INITCAP(TRIM(product_name)) AS product_name,
    quantity,
    price,
    quantity * price AS revenue,
    INITCAP(TRIM(payment_method)) AS payment_method,
    INITCAP(TRIM(city)) AS city,
    review_score,
    CASE
        WHEN UPPER(TRIM(gender)) = 'M' THEN 'Male'
        WHEN UPPER(TRIM(gender)) = 'MALE' THEN 'Male'
        WHEN UPPER(TRIM(gender)) = 'F' THEN 'Female'
        WHEN UPPER(TRIM(gender)) = 'FEMALE' THEN 'Female'
        ELSE 'Unknown'
    END AS gender,
    age,
    CASE
        WHEN age < 25 THEN '18-24'
        WHEN age BETWEEN 25 AND 34 THEN '25-34'
        WHEN age BETWEEN 35 AND 44 THEN '35-44'
        WHEN age BETWEEN 45 AND 54 THEN '45-54'
        WHEN age >= 55 THEN '55+'
        ELSE 'Unknown'
    END AS age_group
FROM online_retail_raw
WHERE customer_id IS NOT NULL
  AND order_date IS NOT NULL
  AND product_id IS NOT NULL
  AND quantity > 0
  AND price > 0;

-- Compare the raw table with the cleaned view.
SELECT
    (SELECT COUNT(*) FROM online_retail_raw) AS raw_rows,
    (SELECT COUNT(*) FROM retail_clean) AS clean_rows,
    (SELECT COUNT(*) FROM online_retail_raw) - (SELECT COUNT(*) FROM retail_clean) AS rows_removed;


-- Small views to make joins easier to practice.

DROP VIEW IF EXISTS dim_customers CASCADE;
DROP VIEW IF EXISTS dim_products CASCADE;
DROP VIEW IF EXISTS fact_order_items CASCADE;
DROP VIEW IF EXISTS fact_orders CASCADE;
DROP VIEW IF EXISTS fact_payments CASCADE;

CREATE VIEW dim_customers AS
SELECT
    customer_id,
    MAX(city) AS city,
    MAX(gender) AS gender,
    MAX(age) AS age,
    MAX(age_group) AS age_group,
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    COUNT(*) AS total_order_lines,
    SUM(revenue) AS lifetime_revenue
FROM retail_clean
GROUP BY customer_id;

CREATE VIEW dim_products AS
SELECT
    product_id,
    MAX(product_name) AS product_name,
    MAX(category_id) AS category_id,
    MAX(category_name) AS category_name,
    AVG(price) AS average_unit_price
FROM retail_clean
GROUP BY product_id;

CREATE VIEW fact_order_items AS
SELECT
    customer_id,
    order_date,
    order_month,
    product_id,
    quantity,
    price,
    revenue
FROM retail_clean;

CREATE VIEW fact_orders AS
SELECT
    customer_id,
    order_date,
    order_month,
    SUM(quantity) AS total_items,
    SUM(revenue) AS order_revenue
FROM retail_clean
GROUP BY customer_id, order_date, order_month;

CREATE VIEW fact_payments AS
SELECT
    customer_id,
    order_date,
    payment_method,
    SUM(revenue) AS payment_amount
FROM retail_clean
GROUP BY customer_id, order_date, payment_method;

-- Quick join example using the views above.
SELECT
    o.customer_id,
    o.order_date,
    c.city,
    c.age_group,
    p.payment_method,
    o.order_revenue
FROM fact_orders AS o
JOIN dim_customers AS c
    ON o.customer_id = c.customer_id
JOIN fact_payments AS p
    ON o.customer_id = p.customer_id
   AND o.order_date = p.order_date
ORDER BY o.order_date, o.customer_id
LIMIT 25;

-- Milestone 3: Build core KPIs

-- Main business numbers.
SELECT
    ROUND(SUM(order_revenue), 2) AS total_revenue,
    COUNT(*) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    ROUND(AVG(order_revenue), 2) AS average_order_value
FROM fact_orders;

-- Sales by month.
SELECT
    order_month,
    ROUND(SUM(order_revenue), 2) AS monthly_revenue,
    COUNT(*) AS monthly_orders,
    COUNT(DISTINCT customer_id) AS monthly_customers,
    ROUND(AVG(order_revenue), 2) AS monthly_average_order_value
FROM fact_orders
GROUP BY order_month
ORDER BY order_month;

-- Monthly growth.
-- I first save monthly sales, then compare each month with the month before it.
DROP VIEW IF EXISTS monthly_sales_simple CASCADE;

CREATE VIEW monthly_sales_simple AS
SELECT
    order_month,
    SUM(order_revenue) AS monthly_revenue
FROM fact_orders
GROUP BY order_month;

SELECT
    current_month.order_month,
    ROUND(current_month.monthly_revenue, 2) AS monthly_revenue,
    ROUND(previous_month.monthly_revenue, 2) AS previous_month_revenue,
    ROUND(
        100.0 * (current_month.monthly_revenue - previous_month.monthly_revenue)
        / NULLIF(previous_month.monthly_revenue, 0),
        2
    ) AS revenue_growth_percent
FROM monthly_sales_simple AS current_month
LEFT JOIN monthly_sales_simple AS previous_month
    ON current_month.order_month = previous_month.order_month + INTERVAL '1 month'
ORDER BY current_month.order_month;

-- Sales by payment method.
SELECT
    payment_method,
    COUNT(*) AS payment_rows,
    ROUND(SUM(payment_amount), 2) AS revenue,
    ROUND(
        100.0 * SUM(payment_amount) / (SELECT SUM(payment_amount) FROM fact_payments),
        2
    ) AS revenue_share_percent
FROM fact_payments
GROUP BY payment_method
ORDER BY revenue DESC;


-- Milestone 4: Product and category analysis

-- Best selling products.
SELECT
    p.product_id,
    p.product_name,
    p.category_name,
    SUM(i.quantity) AS units_sold,
    ROUND(SUM(i.revenue), 2) AS product_revenue
FROM fact_order_items AS i
JOIN dim_products AS p
    ON i.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.category_name
ORDER BY product_revenue DESC
LIMIT 10;

-- Best categories by revenue.
SELECT
    p.category_name,
    COUNT(*) AS order_lines,
    SUM(i.quantity) AS units_sold,
    ROUND(SUM(i.revenue), 2) AS category_revenue,
    ROUND(
        100.0 * SUM(i.revenue) / (SELECT SUM(revenue) FROM fact_order_items),
        2
    ) AS revenue_share_percent
FROM fact_order_items AS i
JOIN dim_products AS p
    ON i.product_id = p.product_id
GROUP BY p.category_name
ORDER BY category_revenue DESC;

-- Categories with lower sales, but at least 5 rows.
SELECT
    p.category_name,
    COUNT(*) AS order_lines,
    ROUND(SUM(i.revenue), 2) AS category_revenue,
    ROUND(AVG(i.revenue), 2) AS average_line_revenue
FROM fact_order_items AS i
JOIN dim_products AS p
    ON i.product_id = p.product_id
GROUP BY p.category_name
HAVING COUNT(*) >= 5
ORDER BY category_revenue ASC;

-- Find the best and worst sales month.
SELECT
    order_month,
    ROUND(monthly_revenue, 2) AS monthly_revenue,
    CASE
        WHEN monthly_revenue = (SELECT MAX(monthly_revenue) FROM monthly_sales_simple)
            THEN 'Best Month'
        WHEN monthly_revenue = (SELECT MIN(monthly_revenue) FROM monthly_sales_simple)
            THEN 'Worst Month'
        ELSE 'Middle Performer'
    END AS month_performance
FROM monthly_sales_simple
WHERE monthly_revenue = (SELECT MAX(monthly_revenue) FROM monthly_sales_simple)
   OR monthly_revenue = (SELECT MIN(monthly_revenue) FROM monthly_sales_simple)
ORDER BY monthly_revenue DESC;


-- Milestone 5: Customer, region, and business insights


-- Sales by city.
SELECT
    c.city,
    COUNT(*) AS orders,
    COUNT(DISTINCT c.customer_id) AS customers,
    ROUND(SUM(o.order_revenue), 2) AS revenue,
    ROUND(AVG(o.order_revenue), 2) AS average_order_value
FROM fact_orders AS o
JOIN dim_customers AS c
    ON o.customer_id = c.customer_id
GROUP BY c.city
ORDER BY revenue DESC
LIMIT 15;

-- Sales by age group.
SELECT
    c.age_group,
    COUNT(DISTINCT c.customer_id) AS customers,
    COUNT(*) AS orders,
    ROUND(SUM(o.order_revenue), 2) AS revenue,
    ROUND(SUM(o.order_revenue) / NULLIF(COUNT(DISTINCT c.customer_id), 0), 2) AS revenue_per_customer
FROM fact_orders AS o
JOIN dim_customers AS c
    ON o.customer_id = c.customer_id
GROUP BY c.age_group
ORDER BY revenue DESC;

-- Customers who spent the most.
SELECT
    c.customer_id,
    c.city,
    c.gender,
    c.age_group,
    COUNT(*) AS orders,
    ROUND(SUM(o.order_revenue), 2) AS revenue,
    CASE
        WHEN SUM(o.order_revenue) >= 1000 THEN 'High Value'
        WHEN SUM(o.order_revenue) >= 500 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_value_group
FROM fact_orders AS o
JOIN dim_customers AS c
    ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.city, c.gender, c.age_group
ORDER BY revenue DESC
LIMIT 20;

-- Average review score by category.
SELECT
    review_score,
    COUNT(*) AS row_count
FROM retail_clean
GROUP BY review_score
ORDER BY review_score;

SELECT
    category_name,
    COUNT(*) AS order_lines,
    ROUND(AVG(TRIM(review_score)::NUMERIC), 2) AS average_review_score,
    ROUND(SUM(revenue), 2) AS revenue
FROM retail_clean
WHERE review_score IS NOT NULL
  AND TRIM(review_score) <> ''
  AND TRIM(review_score)::NUMERIC BETWEEN 1 AND 5
GROUP BY category_name
ORDER BY average_review_score DESC, revenue DESC;

-- Simple recommendation query.
-- Low sales with good reviews can be a promotion idea.

SELECT
    category_name,
    ROUND(SUM(revenue), 2) AS revenue,
    ROUND(AVG(TRIM(review_score)::NUMERIC), 2) AS average_review_score,
    SUM(quantity) AS units_sold,
    CASE
        WHEN SUM(revenue) < 5000 AND AVG(TRIM(review_score)::NUMERIC) >= 4
            THEN 'Good reviews but low sales - try promotion'
        WHEN SUM(revenue) < 5000
            THEN 'Needs revenue lift'
        WHEN AVG(TRIM(review_score)::NUMERIC) >= 4
            THEN 'Strong satisfaction category'
        ELSE 'Monitor'
    END AS recommendation
FROM retail_clean
WHERE review_score IS NOT NULL
  AND TRIM(review_score) <> ''
  AND TRIM(review_score)::NUMERIC BETWEEN 1 AND 5
GROUP BY category_name
ORDER BY revenue ASC;


-- Final queries for screenshots


-- Screenshot 1: Main KPI table.
SELECT
    ROUND(SUM(order_revenue), 2) AS total_revenue,
    COUNT(*) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    ROUND(AVG(order_revenue), 2) AS average_order_value
FROM fact_orders;

-- Screenshot 2: Monthly revenue.
SELECT
    order_month,
    ROUND(SUM(order_revenue), 2) AS monthly_revenue
FROM fact_orders
GROUP BY order_month
ORDER BY order_month;

-- Screenshot 3: Category revenue.
SELECT
    category_name,
    ROUND(SUM(revenue), 2) AS revenue,
    SUM(quantity) AS units_sold
FROM retail_clean
GROUP BY category_name
ORDER BY revenue DESC;