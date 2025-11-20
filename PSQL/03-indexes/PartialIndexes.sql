-- Partial Index Examples
-- This file demonstrates partial indexes (indexes with WHERE clause)

-- Clean up
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS logs CASCADE;

-- Setup: Create sample tables
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL,
    total_amount DECIMAL(10, 2),
    region VARCHAR(50)
);

CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100),
    status VARCHAR(20) NOT NULL,
    department_id INTEGER,
    salary DECIMAL(10, 2)
);

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    price DECIMAL(10, 2),
    is_active BOOLEAN DEFAULT TRUE,
    stock_quantity INTEGER
);

CREATE TABLE logs (
    log_id SERIAL PRIMARY KEY,
    message TEXT,
    log_level VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_archived BOOLEAN DEFAULT FALSE
);

-- Insert sample data
INSERT INTO orders (customer_id, order_date, status, total_amount, region)
SELECT 
    (RANDOM() * 1000 + 1)::INTEGER,
    CURRENT_DATE - (RANDOM() * 365)::INTEGER,
    CASE (RANDOM() * 4)::INTEGER 
        WHEN 0 THEN 'pending' 
        WHEN 1 THEN 'processing' 
        WHEN 2 THEN 'shipped' 
        ELSE 'completed' 
    END,
    10 + (RANDOM() * 990),
    CASE (RANDOM() * 4)::INTEGER 
        WHEN 0 THEN 'North' 
        WHEN 1 THEN 'South' 
        WHEN 2 THEN 'East' 
        ELSE 'West' 
    END
FROM generate_series(1, 20000) i;

INSERT INTO employees (first_name, last_name, email, status, department_id, salary)
SELECT 
    'First' || i,
    'Last' || i,
    'email' || i || '@example.com',
    CASE (RANDOM() * 3)::INTEGER 
        WHEN 0 THEN 'active' 
        WHEN 1 THEN 'inactive' 
        ELSE 'on_leave' 
    END,
    (RANDOM() * 5 + 1)::INTEGER,
    50000 + (RANDOM() * 50000)::INTEGER
FROM generate_series(1, 10000) i;

INSERT INTO products (product_name, category, price, is_active, stock_quantity)
SELECT 
    'Product ' || i,
    CASE (i % 5) 
        WHEN 0 THEN 'Electronics' 
        WHEN 1 THEN 'Clothing' 
        WHEN 2 THEN 'Books' 
        WHEN 3 THEN 'Food' 
        ELSE 'Other' 
    END,
    10 + (RANDOM() * 990),
    (RANDOM() * 10)::INTEGER > 2,  -- Most products are active
    (RANDOM() * 1000)::INTEGER
FROM generate_series(1, 5000) i;

INSERT INTO logs (message, log_level, is_archived)
SELECT 
    'Log message ' || i,
    CASE (RANDOM() * 4)::INTEGER 
        WHEN 0 THEN 'DEBUG' 
        WHEN 1 THEN 'INFO' 
        WHEN 2 THEN 'WARNING' 
        ELSE 'ERROR' 
    END,
    (RANDOM() * 10)::INTEGER > 7  -- Some logs are archived
FROM generate_series(1, 10000) i;

-- Example 1: Partial index for active records only
CREATE INDEX idx_orders_active ON orders(order_date, customer_id)
WHERE status = 'active';

-- Example 2: Partial index for specific status
CREATE INDEX idx_orders_pending ON orders(order_date)
WHERE status = 'pending';

-- Example 3: Partial index with multiple conditions
CREATE INDEX idx_employees_active_dept ON employees(department_id, salary)
WHERE status = 'active' AND salary > 50000;

-- Example 4: Partial index for NULL values
CREATE INDEX idx_employees_no_email ON employees(first_name, last_name)
WHERE email IS NULL;

-- Example 5: Partial index for non-NULL values
CREATE INDEX idx_products_active_price ON products(category, price)
WHERE is_active = TRUE AND price IS NOT NULL;

-- Example 6: Partial index with range condition
CREATE INDEX idx_orders_recent ON orders(customer_id, order_date)
WHERE order_date >= CURRENT_DATE - INTERVAL '30 days';

-- Example 7: Partial unique index
CREATE UNIQUE INDEX uk_orders_active_number ON orders(customer_id, order_date)
WHERE status = 'active';

-- Example 8: Partial index for archived records
CREATE INDEX idx_logs_archived ON logs(created_at, log_level)
WHERE is_archived = TRUE;

-- Example 9: Partial index for error logs only
CREATE INDEX idx_logs_errors ON logs(created_at)
WHERE log_level = 'ERROR';

-- Query examples demonstrating partial index usage

-- Example 10: Query that uses partial index (active orders)
EXPLAIN ANALYZE
SELECT * FROM orders 
WHERE status = 'active' 
    AND order_date > '2024-01-01'
ORDER BY order_date;

-- Example 11: Query that uses partial index (pending orders)
EXPLAIN ANALYZE
SELECT COUNT(*) FROM orders WHERE status = 'pending';

-- Example 12: Query that uses partial index (active employees)
EXPLAIN ANALYZE
SELECT * FROM employees 
WHERE status = 'active' 
    AND department_id = 3 
    AND salary > 50000;

-- Example 13: Query that uses partial index (products)
EXPLAIN ANALYZE
SELECT * FROM products 
WHERE is_active = TRUE 
    AND category = 'Electronics'
ORDER BY price;

-- Example 14: Query that uses partial index (recent orders)
EXPLAIN ANALYZE
SELECT * FROM orders 
WHERE order_date >= CURRENT_DATE - INTERVAL '30 days'
    AND customer_id = 100;

-- Example 15: Query that uses partial unique index
EXPLAIN ANALYZE
SELECT * FROM orders 
WHERE status = 'active' 
    AND customer_id = 50 
    AND order_date = '2024-01-15';

-- Example 16: Query that uses partial index (archived logs)
EXPLAIN ANALYZE
SELECT * FROM logs 
WHERE is_archived = TRUE 
    AND created_at > '2024-01-01'
ORDER BY created_at DESC;

-- Example 17: Query that uses partial index (error logs)
EXPLAIN ANALYZE
SELECT * FROM logs 
WHERE log_level = 'ERROR' 
    AND created_at > CURRENT_DATE - INTERVAL '7 days';

-- Example 18: Query that CANNOT use partial index (different condition)
EXPLAIN ANALYZE
SELECT * FROM orders WHERE status = 'completed';
-- This won't use idx_orders_active

-- Example 19: Benefits of partial indexes
-- 1. Smaller index size (only indexes subset of rows)
-- 2. Faster index maintenance
-- 3. Better query performance for filtered queries

-- Check index sizes
SELECT
    schemaname,
    tablename,
    indexname,
    pg_size_pretty(pg_relation_size(indexrelid)) AS index_size
FROM pg_stat_user_indexes
WHERE tablename IN ('orders', 'employees', 'products', 'logs')
    AND indexname LIKE 'idx_%'
ORDER BY pg_relation_size(indexrelid) DESC;

-- Example 20: View partial index definitions
SELECT
    indexname,
    indexdef
FROM pg_indexes
WHERE tablename IN ('orders', 'employees', 'products', 'logs')
    AND indexdef LIKE '%WHERE%'
ORDER BY tablename, indexname;

-- Example 21: Partial index usage statistics
SELECT
    schemaname,
    tablename,
    indexname,
    idx_scan AS index_scans
FROM pg_stat_user_indexes
WHERE tablename IN ('orders', 'employees', 'products', 'logs')
    AND indexname LIKE 'idx_%'
ORDER BY idx_scan DESC;

-- Example 22: When to use partial indexes
-- Use partial indexes when:
-- 1. A significant portion of rows are rarely queried
-- 2. Queries frequently filter on a specific condition
-- 3. You want to reduce index size and maintenance overhead
-- 4. You need unique constraints on a subset of rows

-- Clean up
-- DROP INDEX IF EXISTS idx_orders_active;
-- DROP INDEX IF EXISTS idx_orders_pending;
-- DROP INDEX IF EXISTS idx_employees_active_dept;
-- DROP INDEX IF EXISTS idx_employees_no_email;
-- DROP INDEX IF EXISTS idx_products_active_price;
-- DROP INDEX IF EXISTS idx_orders_recent;
-- DROP INDEX IF EXISTS uk_orders_active_number;
-- DROP INDEX IF EXISTS idx_logs_archived;
-- DROP INDEX IF EXISTS idx_logs_errors;
-- DROP TABLE IF EXISTS orders CASCADE;
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS products CASCADE;
-- DROP TABLE IF EXISTS logs CASCADE;

