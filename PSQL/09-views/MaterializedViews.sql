-- Materialized View Examples
-- This file demonstrates materialized views in PostgreSQL

-- Clean up
DROP MATERIALIZED VIEW IF EXISTS sales_summary;
DROP TABLE IF EXISTS orders CASCADE;

-- Setup
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER,
    order_date DATE,
    total_amount DECIMAL(10, 2)
);

INSERT INTO orders VALUES
    (1, 101, '2024-01-15', 299.99),
    (2, 102, '2024-02-20', 499.99);

-- Example 1: Create materialized view
CREATE MATERIALIZED VIEW sales_summary AS
SELECT 
    customer_id,
    COUNT(*) AS order_count,
    SUM(total_amount) AS total_sales
FROM orders
GROUP BY customer_id;

-- Example 2: Query materialized view
SELECT * FROM sales_summary;

-- Example 3: Refresh materialized view
REFRESH MATERIALIZED VIEW sales_summary;

-- Example 4: Refresh concurrently (requires unique index)
CREATE UNIQUE INDEX ON sales_summary (customer_id);
REFRESH MATERIALIZED VIEW CONCURRENTLY sales_summary;

-- Clean up
-- DROP MATERIALIZED VIEW IF EXISTS sales_summary;
-- DROP TABLE IF EXISTS orders CASCADE;

