-- Expression Index Examples
-- This file demonstrates indexes on expressions and functions

-- Clean up
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS orders CASCADE;

-- Setup: Create sample tables
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50),
    email VARCHAR(100),
    first_name VARCHAR(50),
    last_name VARCHAR(50)
);

CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    hire_date DATE,
    salary DECIMAL(10, 2)
);

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    description TEXT,
    price DECIMAL(10, 2),
    category VARCHAR(50)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    order_number VARCHAR(20),
    customer_name VARCHAR(100),
    order_date DATE,
    total_amount DECIMAL(10, 2)
);

-- Insert sample data
INSERT INTO users (username, email, first_name, last_name)
SELECT 
    'user' || i,
    'email' || i || '@example.com',
    'First' || i,
    'Last' || i
FROM generate_series(1, 5000) i;

INSERT INTO employees (first_name, last_name, email, hire_date, salary)
SELECT 
    'First' || i,
    'Last' || i,
    'emp' || i || '@example.com',
    CURRENT_DATE - (RANDOM() * 1000)::INTEGER,
    50000 + (RANDOM() * 50000)::INTEGER
FROM generate_series(1, 10000) i;

INSERT INTO products (product_name, description, price, category)
SELECT 
    'Product ' || i,
    'Description for product ' || i,
    10 + (RANDOM() * 990),
    CASE (i % 5) 
        WHEN 0 THEN 'Electronics' 
        WHEN 1 THEN 'Clothing' 
        WHEN 2 THEN 'Books' 
        WHEN 3 THEN 'Food' 
        ELSE 'Other' 
    END
FROM generate_series(1, 5000) i;

INSERT INTO orders (order_number, customer_name, order_date, total_amount)
SELECT 
    'ORD' || LPAD(i::TEXT, 6, '0'),
    'Customer ' || (RANDOM() * 1000 + 1)::INTEGER,
    CURRENT_DATE - (RANDOM() * 365)::INTEGER,
    10 + (RANDOM() * 990)
FROM generate_series(1, 10000) i;

-- Example 1: Case-insensitive index on text column
CREATE INDEX idx_users_username_lower ON users(LOWER(username));

-- Example 2: Case-insensitive index on email
CREATE INDEX idx_users_email_lower ON users(LOWER(email));

-- Example 3: Index on concatenated columns
CREATE INDEX idx_employees_full_name ON employees((first_name || ' ' || last_name));

-- Example 4: Index on function result (UPPER)
CREATE INDEX idx_products_name_upper ON products(UPPER(product_name));

-- Example 5: Index on date extraction
CREATE INDEX idx_employees_hire_year ON employees(EXTRACT(YEAR FROM hire_date));

-- Example 6: Index on date calculation
CREATE INDEX idx_employees_hire_month ON employees(DATE_TRUNC('month', hire_date));

-- Example 7: Index on mathematical expression
CREATE INDEX idx_products_price_tax ON products((price * 1.10));

-- Example 8: Index on substring
CREATE INDEX idx_orders_number_prefix ON orders(SUBSTRING(order_number, 1, 3));

-- Example 9: Index on pattern matching (using function)
CREATE INDEX idx_products_name_pattern ON products(product_name text_pattern_ops);

-- Example 10: Index on JSON/JSONB expression (if we had JSON column)
-- CREATE TABLE user_profiles (
--     user_id INTEGER PRIMARY KEY,
--     profile JSONB
-- );
-- CREATE INDEX idx_profiles_email ON user_profiles((profile->>'email'));

-- Example 11: Index on array length (if we had array column)
-- CREATE TABLE tags (
--     id SERIAL PRIMARY KEY,
--     tags TEXT[]
-- );
-- CREATE INDEX idx_tags_count ON tags(array_length(tags, 1));

-- Example 12: Unique index on expression
CREATE UNIQUE INDEX uk_users_email_lower_unique ON users(LOWER(email));

-- Query examples demonstrating expression index usage

-- Example 13: Query using case-insensitive index
EXPLAIN ANALYZE
SELECT * FROM users WHERE LOWER(username) = 'user100';

EXPLAIN ANALYZE
SELECT * FROM users WHERE LOWER(email) = 'email500@example.com';

-- Example 14: Query using concatenated column index
EXPLAIN ANALYZE
SELECT * FROM employees 
WHERE first_name || ' ' || last_name = 'First100 Last100';

-- Example 15: Query using UPPER function index
EXPLAIN ANALYZE
SELECT * FROM products WHERE UPPER(product_name) = 'PRODUCT 100';

-- Example 16: Query using date extraction index
EXPLAIN ANALYZE
SELECT * FROM employees 
WHERE EXTRACT(YEAR FROM hire_date) = 2020;

-- Example 17: Query using date truncation index
EXPLAIN ANALYZE
SELECT * FROM employees 
WHERE DATE_TRUNC('month', hire_date) = '2020-01-01'::DATE;

-- Example 18: Query using mathematical expression index
EXPLAIN ANALYZE
SELECT * FROM products WHERE price * 1.10 > 100;

-- Example 19: Query using substring index
EXPLAIN ANALYZE
SELECT * FROM orders WHERE SUBSTRING(order_number, 1, 3) = 'ORD';

-- Example 20: Query that CANNOT use expression index (different expression)
EXPLAIN ANALYZE
SELECT * FROM users WHERE username = 'user100';
-- This won't use idx_users_username_lower because it's not using LOWER()

-- Example 21: Query with LIKE using pattern ops index
EXPLAIN ANALYZE
SELECT * FROM products 
WHERE product_name LIKE 'Product 1%';

-- Example 22: View expression indexes
SELECT
    indexname,
    indexdef
FROM pg_indexes
WHERE tablename IN ('users', 'employees', 'products', 'orders')
    AND indexdef LIKE '%(%'
ORDER BY tablename, indexname;

-- Example 23: Expression index with WHERE clause (partial expression index)
CREATE INDEX idx_users_active_email_lower ON users(LOWER(email))
WHERE email IS NOT NULL;

EXPLAIN ANALYZE
SELECT * FROM users 
WHERE LOWER(email) = 'email100@example.com' 
    AND email IS NOT NULL;

-- Example 24: Expression index for full-text search preparation
CREATE INDEX idx_products_description_tsvector ON products 
USING GIN(to_tsvector('english', description));

-- Example 25: Expression index on computed column (PostgreSQL 12+)
-- Can use generated columns instead
ALTER TABLE products 
ADD COLUMN name_upper VARCHAR(100) 
GENERATED ALWAYS AS (UPPER(product_name)) STORED;

CREATE INDEX idx_products_name_upper_stored ON products(name_upper);

-- Example 26: Benefits of expression indexes
-- 1. Enable fast searches on computed values
-- 2. Case-insensitive searches
-- 3. Date/time queries on extracted parts
-- 4. Mathematical calculations
-- 5. String manipulations

-- Example 27: Considerations for expression indexes
-- 1. Index maintenance overhead (expression must be computed)
-- 2. Query must use exact same expression
-- 3. Cannot use index if expression differs slightly

-- Example 28: Index size comparison
SELECT
    schemaname,
    tablename,
    indexname,
    pg_size_pretty(pg_relation_size(indexrelid)) AS index_size
FROM pg_stat_user_indexes
WHERE tablename IN ('users', 'employees', 'products')
    AND indexname LIKE 'idx_%'
ORDER BY pg_relation_size(indexrelid) DESC;

-- Clean up
-- DROP INDEX IF EXISTS idx_users_username_lower;
-- DROP INDEX IF EXISTS idx_users_email_lower;
-- DROP INDEX IF EXISTS idx_employees_full_name;
-- DROP INDEX IF EXISTS idx_products_name_upper;
-- DROP INDEX IF EXISTS idx_employees_hire_year;
-- DROP INDEX IF EXISTS idx_employees_hire_month;
-- DROP INDEX IF EXISTS idx_products_price_tax;
-- DROP INDEX IF EXISTS idx_orders_number_prefix;
-- DROP INDEX IF EXISTS idx_products_name_pattern;
-- DROP INDEX IF EXISTS uk_users_email_lower_unique;
-- DROP INDEX IF EXISTS idx_users_active_email_lower;
-- DROP INDEX IF EXISTS idx_products_description_tsvector;
-- DROP INDEX IF EXISTS idx_products_name_upper_stored;
-- DROP TABLE IF EXISTS users CASCADE;
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS products CASCADE;
-- DROP TABLE IF EXISTS orders CASCADE;

