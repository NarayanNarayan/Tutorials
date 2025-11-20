-- Basic Index Examples
-- This file demonstrates basic B-tree index creation and usage

-- Clean up
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS orders CASCADE;

-- Setup: Create sample tables
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100),
    hire_date DATE NOT NULL,
    salary DECIMAL(10, 2),
    department_id INTEGER
);

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    price DECIMAL(10, 2),
    stock_quantity INTEGER
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date DATE NOT NULL,
    total_amount DECIMAL(10, 2),
    status VARCHAR(20)
);

-- Insert sample data
INSERT INTO employees (first_name, last_name, email, hire_date, salary, department_id) 
SELECT 
    'First' || i,
    'Last' || i,
    'email' || i || '@example.com',
    CURRENT_DATE - (RANDOM() * 1000)::INTEGER,
    50000 + (RANDOM() * 50000)::INTEGER,
    (RANDOM() * 5 + 1)::INTEGER
FROM generate_series(1, 10000) i;

INSERT INTO products (product_name, category, price, stock_quantity)
SELECT 
    'Product ' || i,
    CASE (i % 5) WHEN 0 THEN 'Electronics' WHEN 1 THEN 'Clothing' WHEN 2 THEN 'Books' WHEN 3 THEN 'Food' ELSE 'Other' END,
    10 + (RANDOM() * 990),
    (RANDOM() * 1000)::INTEGER
FROM generate_series(1, 5000) i;

INSERT INTO orders (customer_id, order_date, total_amount, status)
SELECT 
    (RANDOM() * 1000 + 1)::INTEGER,
    CURRENT_DATE - (RANDOM() * 365)::INTEGER,
    10 + (RANDOM() * 990),
    CASE (RANDOM() * 4)::INTEGER WHEN 0 THEN 'pending' WHEN 1 THEN 'processing' WHEN 2 THEN 'shipped' ELSE 'completed' END
FROM generate_series(1, 20000) i;

-- Example 1: Create basic index on a single column
CREATE INDEX idx_employees_email ON employees(email);

-- Example 2: Create index with custom name
CREATE INDEX idx_employees_department ON employees(department_id);

-- Example 3: Create index on date column
CREATE INDEX idx_employees_hire_date ON employees(hire_date);

-- Example 4: Create index on multiple columns (composite - covered in detail in CompositeIndexes.sql)
CREATE INDEX idx_orders_customer_date ON orders(customer_id, order_date);

-- Example 5: Create index with sorting order (ASC is default)
CREATE INDEX idx_employees_salary_desc ON employees(salary DESC);

-- Example 6: Create index on expression (covered in detail in ExpressionIndexes.sql)
CREATE INDEX idx_employees_name_lower ON employees(LOWER(last_name));

-- Example 7: Create index with INCLUDE columns (covering index)
CREATE INDEX idx_employees_email_include ON employees(email) 
INCLUDE (first_name, last_name);

-- Example 8: Create index concurrently (doesn't block writes)
-- CREATE INDEX CONCURRENTLY idx_orders_status ON orders(status);

-- Example 9: Check if index exists before creating
-- DROP INDEX IF EXISTS idx_products_category;
CREATE INDEX idx_products_category ON products(category);

-- Example 10: Create index on foreign key (common practice)
CREATE INDEX idx_employees_dept_fk ON employees(department_id);

-- Query examples to demonstrate index usage

-- Example 11: Query that uses index (email lookup)
EXPLAIN ANALYZE
SELECT * FROM employees WHERE email = 'email5000@example.com';

-- Example 12: Query that uses index (range query on date)
EXPLAIN ANALYZE
SELECT * FROM employees 
WHERE hire_date BETWEEN '2020-01-01' AND '2021-12-31'
ORDER BY hire_date;

-- Example 13: Query that uses index (department filter)
EXPLAIN ANALYZE
SELECT COUNT(*) FROM employees WHERE department_id = 3;

-- Example 14: Query that uses index (sorting)
EXPLAIN ANALYZE
SELECT * FROM employees 
ORDER BY salary DESC 
LIMIT 10;

-- Example 15: Query that uses covering index
EXPLAIN ANALYZE
SELECT email, first_name, last_name 
FROM employees 
WHERE email LIKE 'email1%@example.com';

-- Example 16: Query on products using category index
EXPLAIN ANALYZE
SELECT * FROM products WHERE category = 'Electronics';

-- Example 17: Query on orders using composite index
EXPLAIN ANALYZE
SELECT * FROM orders 
WHERE customer_id = 100 AND order_date > '2024-01-01';

-- Example 18: List all indexes on a table
SELECT
    indexname,
    indexdef
FROM pg_indexes
WHERE tablename = 'employees'
ORDER BY indexname;

-- Example 19: Get index size
SELECT
    schemaname,
    tablename,
    indexname,
    pg_size_pretty(pg_relation_size(indexrelid)) AS index_size
FROM pg_stat_user_indexes
WHERE tablename = 'employees'
ORDER BY pg_relation_size(indexrelid) DESC;

-- Example 20: Check index usage statistics
SELECT
    schemaname,
    tablename,
    indexname,
    idx_scan AS index_scans,
    idx_tup_read AS tuples_read,
    idx_tup_fetch AS tuples_fetched
FROM pg_stat_user_indexes
WHERE tablename IN ('employees', 'products', 'orders')
ORDER BY idx_scan DESC;

-- Example 21: Find unused indexes
SELECT
    schemaname,
    tablename,
    indexname,
    idx_scan
FROM pg_stat_user_indexes
WHERE idx_scan = 0
    AND schemaname = 'public'
    AND indexname NOT LIKE 'pg_toast%'
ORDER BY tablename, indexname;

-- Example 22: Dropping an index
-- DROP INDEX idx_employees_email;

-- Example 23: Rebuilding an index
-- REINDEX INDEX idx_employees_email;

-- Example 24: Rebuilding all indexes on a table
-- REINDEX TABLE employees;

-- Example 25: Index maintenance
-- ANALYZE employees;  -- Update statistics for query planner

-- Clean up
-- DROP INDEX IF EXISTS idx_employees_email;
-- DROP INDEX IF EXISTS idx_employees_department;
-- DROP INDEX IF EXISTS idx_employees_hire_date;
-- DROP INDEX IF EXISTS idx_employees_salary_desc;
-- DROP INDEX IF EXISTS idx_employees_name_lower;
-- DROP INDEX IF EXISTS idx_employees_email_include;
-- DROP INDEX IF EXISTS idx_products_category;
-- DROP INDEX IF EXISTS idx_employees_dept_fk;
-- DROP INDEX IF EXISTS idx_orders_customer_date;
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS products CASCADE;
-- DROP TABLE IF EXISTS orders CASCADE;

