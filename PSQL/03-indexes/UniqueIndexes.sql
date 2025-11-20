-- Unique Index Examples
-- This file demonstrates unique indexes in PostgreSQL

-- Clean up
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS employees CASCADE;

-- Setup: Create sample tables
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50),
    email VARCHAR(100),
    phone VARCHAR(20)
);

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_code VARCHAR(20),
    sku VARCHAR(50),
    product_name VARCHAR(100)
);

CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    employee_number INTEGER,
    email VARCHAR(100),
    first_name VARCHAR(50),
    last_name VARCHAR(50)
);

-- Example 1: Create unique index on a single column
CREATE UNIQUE INDEX idx_users_username_unique ON users(username);

-- Example 2: Create unique index with custom name
CREATE UNIQUE INDEX uk_users_email ON users(email);

-- Example 3: Create unique index on multiple columns (composite unique)
CREATE UNIQUE INDEX uk_products_code_sku ON products(product_code, sku);

-- Example 4: Create unique index with NULL handling
-- By default, NULL values are considered distinct in unique indexes
CREATE UNIQUE INDEX uk_users_phone ON users(phone);

-- Example 5: Create unique partial index (unique only for non-NULL values)
CREATE UNIQUE INDEX uk_users_email_not_null ON users(email) 
WHERE email IS NOT NULL;

-- Example 6: Create unique index on expression
CREATE UNIQUE INDEX uk_users_email_lower ON users(LOWER(email));

-- Example 7: Unique index vs UNIQUE constraint
-- Both create a unique index, but constraint is preferred for data integrity
-- This is equivalent to: ALTER TABLE users ADD CONSTRAINT uk_email UNIQUE (email);
CREATE UNIQUE INDEX uk_employees_email ON employees(email);

-- Example 8: Unique index with INCLUDE columns
CREATE UNIQUE INDEX uk_employees_number_include ON employees(employee_number)
INCLUDE (first_name, last_name, email);

-- Insert sample data
INSERT INTO users (username, email, phone) VALUES
    ('alice_user', 'alice@example.com', '555-0101'),
    ('bob_user', 'bob@example.com', '555-0102'),
    ('charlie_user', 'charlie@example.com', NULL);

INSERT INTO products (product_code, sku, product_name) VALUES
    ('PROD001', 'SKU-001', 'Laptop'),
    ('PROD002', 'SKU-002', 'Mouse'),
    ('PROD001', 'SKU-003', 'Keyboard');  -- Same product_code, different SKU (allowed)

INSERT INTO employees (employee_number, email, first_name, last_name) VALUES
    (1001, 'emp1@example.com', 'John', 'Doe'),
    (1002, 'emp2@example.com', 'Jane', 'Smith'),
    (1003, 'emp3@example.com', 'Bob', 'Johnson');

-- Example 9: Try to insert duplicate value (will fail)
-- INSERT INTO users (username, email, phone)
-- VALUES ('alice_user', 'newemail@example.com', '555-9999');
-- ERROR: duplicate key value violates unique constraint "idx_users_username_unique"

-- Example 10: Try to insert duplicate email (will fail)
-- INSERT INTO users (username, email, phone)
-- VALUES ('new_user', 'alice@example.com', '555-9999');
-- ERROR: duplicate key value violates unique constraint "uk_users_email"

-- Example 11: Try to insert duplicate composite unique (will fail)
-- INSERT INTO products (product_code, sku, product_name)
-- VALUES ('PROD001', 'SKU-001', 'New Product');
-- ERROR: duplicate key value violates unique constraint "uk_products_code_sku"

-- Example 12: NULL values in unique index
-- Multiple NULLs are allowed in unique indexes
INSERT INTO users (username, email, phone)
VALUES ('test_user', 'test@example.com', NULL);  -- OK: NULL is allowed

INSERT INTO users (username, email, phone)
VALUES ('test_user2', 'test2@example.com', NULL);  -- OK: Another NULL is allowed

-- Example 13: Case-insensitive unique index
-- Username 'AliceUser' and 'aliceuser' would conflict
-- INSERT INTO users (username, email, phone)
-- VALUES ('AliceUser', 'aliceuser@example.com', '555-9999');
-- Then try:
-- INSERT INTO users (username, email, phone)
-- VALUES ('aliceuser', 'new@example.com', '555-9998');
-- ERROR: duplicate key value violates unique constraint "uk_users_email_lower"

-- Example 14: Query using unique index
EXPLAIN ANALYZE
SELECT * FROM users WHERE username = 'alice_user';

EXPLAIN ANALYZE
SELECT * FROM users WHERE email = 'bob@example.com';

-- Example 15: Using unique index for lookups
SELECT * FROM users WHERE username = 'bob_user';
SELECT * FROM products WHERE product_code = 'PROD001' AND sku = 'SKU-001';

-- Example 16: View unique indexes
SELECT
    indexname,
    indexdef
FROM pg_indexes
WHERE tablename = 'users'
    AND indexdef LIKE '%UNIQUE%'
ORDER BY indexname;

-- Example 17: Get unique constraint information
SELECT
    tc.table_name,
    tc.constraint_name,
    kcu.column_name,
    tc.constraint_type
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
    ON tc.constraint_name = kcu.constraint_name
WHERE tc.constraint_type = 'UNIQUE'
    AND tc.table_schema = 'public'
    AND tc.table_name = 'users'
ORDER BY kcu.ordinal_position;

-- Example 18: Unique index vs Primary Key
-- Primary key is automatically unique and NOT NULL
-- Unique index allows NULL values (multiple NULLs are distinct)

-- Example 19: Dropping unique index
-- DROP INDEX idx_users_username_unique;

-- Example 20: Adding unique index to existing table
-- First, ensure no duplicates exist
-- DELETE FROM users WHERE username IN (
--     SELECT username FROM users GROUP BY username HAVING COUNT(*) > 1
-- );
-- Then create unique index
-- CREATE UNIQUE INDEX idx_users_username_unique ON users(username);

-- Example 21: Unique index with WHERE clause (partial unique index)
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    order_number VARCHAR(20),
    status VARCHAR(20),
    customer_id INTEGER
);

-- Unique only for active orders
CREATE UNIQUE INDEX uk_active_order_number ON orders(order_number)
WHERE status = 'active';

INSERT INTO orders (order_number, status, customer_id) VALUES
    ('ORD001', 'active', 1),
    ('ORD002', 'completed', 1),
    ('ORD003', 'active', 2);

-- This would fail:
-- INSERT INTO orders (order_number, status, customer_id)
-- VALUES ('ORD001', 'active', 3);
-- ERROR: duplicate key value violates unique constraint "uk_active_order_number"

-- But this is allowed (different status):
INSERT INTO orders (order_number, status, customer_id)
VALUES ('ORD001', 'completed', 3);  -- OK: status is not 'active'

-- Clean up
-- DROP INDEX IF EXISTS idx_users_username_unique;
-- DROP INDEX IF EXISTS uk_users_email;
-- DROP INDEX IF EXISTS uk_products_code_sku;
-- DROP INDEX IF EXISTS uk_users_phone;
-- DROP INDEX IF EXISTS uk_users_email_not_null;
-- DROP INDEX IF EXISTS uk_users_email_lower;
-- DROP INDEX IF EXISTS uk_employees_email;
-- DROP INDEX IF EXISTS uk_employees_number_include;
-- DROP INDEX IF EXISTS uk_active_order_number;
-- DROP TABLE IF EXISTS users CASCADE;
-- DROP TABLE IF EXISTS products CASCADE;
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS orders CASCADE;

