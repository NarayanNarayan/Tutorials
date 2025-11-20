-- Composite Index Examples
-- This file demonstrates indexes on multiple columns

-- Clean up
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;

-- Setup: Create sample tables
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    department_id INTEGER,
    status VARCHAR(20),
    hire_date DATE,
    salary DECIMAL(10, 2)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date DATE NOT NULL,
    status VARCHAR(20),
    total_amount DECIMAL(10, 2),
    region VARCHAR(50)
);

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    subcategory VARCHAR(50),
    price DECIMAL(10, 2),
    stock_quantity INTEGER
);

-- Insert sample data
INSERT INTO employees (first_name, last_name, department_id, status, hire_date, salary)
SELECT 
    'First' || i,
    'Last' || i,
    (RANDOM() * 5 + 1)::INTEGER,
    CASE (RANDOM() * 3)::INTEGER WHEN 0 THEN 'active' WHEN 1 THEN 'inactive' ELSE 'on_leave' END,
    CURRENT_DATE - (RANDOM() * 1000)::INTEGER,
    50000 + (RANDOM() * 50000)::INTEGER
FROM generate_series(1, 10000) i;

INSERT INTO orders (customer_id, order_date, status, total_amount, region)
SELECT 
    (RANDOM() * 1000 + 1)::INTEGER,
    CURRENT_DATE - (RANDOM() * 365)::INTEGER,
    CASE (RANDOM() * 4)::INTEGER WHEN 0 THEN 'pending' WHEN 1 THEN 'processing' WHEN 2 THEN 'shipped' ELSE 'completed' END,
    10 + (RANDOM() * 990),
    CASE (RANDOM() * 4)::INTEGER WHEN 0 THEN 'North' WHEN 1 THEN 'South' WHEN 2 THEN 'East' ELSE 'West' END
FROM generate_series(1, 20000) i;

INSERT INTO products (product_name, category, subcategory, price, stock_quantity)
SELECT 
    'Product ' || i,
    CASE (i % 3) WHEN 0 THEN 'Electronics' WHEN 1 THEN 'Clothing' ELSE 'Food' END,
    CASE (i % 5) WHEN 0 THEN 'A' WHEN 1 THEN 'B' WHEN 2 THEN 'C' WHEN 3 THEN 'D' ELSE 'E' END,
    10 + (RANDOM() * 990),
    (RANDOM() * 1000)::INTEGER
FROM generate_series(1, 5000) i;

-- Example 1: Composite index on two columns
CREATE INDEX idx_employees_dept_status ON employees(department_id, status);

-- Example 2: Composite index with different sort orders
CREATE INDEX idx_employees_dept_hire_desc ON employees(department_id, hire_date DESC);

-- Example 3: Composite index on three columns
CREATE INDEX idx_orders_customer_date_status ON orders(customer_id, order_date, status);

-- Example 4: Composite index on product category and subcategory
CREATE INDEX idx_products_category_subcat ON products(category, subcategory);

-- Example 5: Composite index with INCLUDE columns
CREATE INDEX idx_employees_dept_status_include ON employees(department_id, status)
INCLUDE (first_name, last_name, salary);

-- Important: Column order matters in composite indexes!
-- The index can be used for queries on:
-- 1. First column only
-- 2. First and second columns
-- 3. First, second, and third columns (if exists)
-- But NOT for queries on just the second or third column alone

-- Example 6: Query using first column of composite index
EXPLAIN ANALYZE
SELECT * FROM employees WHERE department_id = 3;

-- Example 7: Query using both columns of composite index
EXPLAIN ANALYZE
SELECT * FROM employees 
WHERE department_id = 3 AND status = 'active';

-- Example 8: Query using all three columns
EXPLAIN ANALYZE
SELECT * FROM orders 
WHERE customer_id = 100 
    AND order_date > '2024-01-01' 
    AND status = 'completed';

-- Example 9: Query that CANNOT use composite index efficiently
-- (only uses second column without first)
EXPLAIN ANALYZE
SELECT * FROM employees WHERE status = 'active';
-- This won't use idx_employees_dept_status efficiently

-- Example 10: Query with range on first column, equality on second
EXPLAIN ANALYZE
SELECT * FROM employees 
WHERE department_id BETWEEN 2 AND 4 
    AND status = 'active';

-- Example 11: Query with equality on first, range on second
EXPLAIN ANALYZE
SELECT * FROM employees 
WHERE department_id = 3 
    AND hire_date > '2020-01-01';

-- Example 12: Using covering index (INCLUDE columns)
EXPLAIN ANALYZE
SELECT department_id, status, first_name, last_name, salary
FROM employees
WHERE department_id = 3 AND status = 'active';
-- Can use index-only scan with INCLUDE columns

-- Example 13: Composite index for sorting
CREATE INDEX idx_employees_dept_salary ON employees(department_id, salary DESC);

EXPLAIN ANALYZE
SELECT * FROM employees 
WHERE department_id = 3 
ORDER BY salary DESC;

-- Example 14: Composite index for JOIN operations
CREATE INDEX idx_orders_customer_region ON orders(customer_id, region);

EXPLAIN ANALYZE
SELECT o.*, c.customer_name
FROM orders o
JOIN (SELECT customer_id, 'Customer ' || customer_id AS customer_name 
      FROM generate_series(1, 1000) customer_id) c
ON o.customer_id = c.customer_id
WHERE o.region = 'North';

-- Example 15: Multiple composite indexes for different query patterns
CREATE INDEX idx_products_cat_price ON products(category, price);
CREATE INDEX idx_products_cat_stock ON products(category, stock_quantity);

EXPLAIN ANALYZE
SELECT * FROM products 
WHERE category = 'Electronics' 
ORDER BY price;

EXPLAIN ANALYZE
SELECT * FROM products 
WHERE category = 'Electronics' 
    AND stock_quantity < 100;

-- Example 16: View index usage
SELECT
    indexname,
    indexdef
FROM pg_indexes
WHERE tablename = 'employees'
    AND indexname LIKE '%dept%'
ORDER BY indexname;

-- Example 17: Compare single vs composite index
-- Single index on department_id
CREATE INDEX idx_employees_dept_only ON employees(department_id);

-- Query that can use both indexes
EXPLAIN ANALYZE
SELECT * FROM employees WHERE department_id = 3;

-- Example 18: Best practices for composite indexes
-- Order columns by:
-- 1. Equality conditions first
-- 2. Range conditions last
-- 3. Most selective columns first

-- Good: equality, then range
CREATE INDEX idx_orders_status_date ON orders(status, order_date);

-- Better for: WHERE status = 'completed' AND order_date > '2024-01-01'
EXPLAIN ANALYZE
SELECT * FROM orders 
WHERE status = 'completed' 
    AND order_date > '2024-01-01';

-- Clean up
-- DROP INDEX IF EXISTS idx_employees_dept_status;
-- DROP INDEX IF EXISTS idx_employees_dept_hire_desc;
-- DROP INDEX IF EXISTS idx_orders_customer_date_status;
-- DROP INDEX IF EXISTS idx_products_category_subcat;
-- DROP INDEX IF EXISTS idx_employees_dept_status_include;
-- DROP INDEX IF EXISTS idx_employees_dept_salary;
-- DROP INDEX IF EXISTS idx_orders_customer_region;
-- DROP INDEX IF EXISTS idx_products_cat_price;
-- DROP INDEX IF EXISTS idx_products_cat_stock;
-- DROP INDEX IF EXISTS idx_employees_dept_only;
-- DROP INDEX IF EXISTS idx_orders_status_date;
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS products CASCADE;
-- DROP TABLE IF EXISTS orders CASCADE;

