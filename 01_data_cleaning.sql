-- 01_data_cleaning.sql
-- Raw table sales_orders was loaded from data/sales_orders.csv (912 rows).
-- Issues found: 12 duplicate rows, 10 missing quantities, extra spaces/CAPS in city, lowercase payment_method.

create database if not exists sales_project;
use  sales_project;

DROP TABLE IF EXISTS sales_clean;

CREATE TABLE sales_clean (order_id INT,customer_id VARCHAR(10),customer_name VARCHAR(100),city VARCHAR(100),
state VARCHAR(100),product_name VARCHAR(255),category VARCHAR(100),quantity INT,unit_price DECIMAL(10,2),
order_date DATE,promised_date DATE,delivery_date DATE,order_status VARCHAR(50),payment_method VARCHAR(50),review_score INT
);

INSERT INTO sales_clean
SELECT DISTINCT
    order_id, customer_id, customer_name,
    CONCAT(UPPER(LEFT(TRIM(city),1)), LOWER(SUBSTRING(TRIM(city),2))),
    state, product_name, category, quantity, unit_price,
    order_date, promised_date,
    NULLIF(delivery_date, ''),
    order_status,
    CONCAT(UPPER(LEFT(TRIM(payment_method),1)), LOWER(SUBSTRING(TRIM(payment_method),2))),
    NULLIF(review_score, '')
FROM sales_orders
WHERE quantity IS NOT NULL AND quantity <> '';

-- Check: should return 890
select count(*) from sales_clean;
