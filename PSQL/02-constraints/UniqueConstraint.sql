-- Unique Constraint Examples
-- This file demonstrates unique constraints in PostgreSQL

-- Clean up
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS student_courses CASCADE;

-- Example 1: Unique constraint on a single column (column level)
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,  -- Unique constraint
    email VARCHAR(100) UNIQUE,              -- Unique constraint
    first_name VARCHAR(50),
    last_name VARCHAR(50)
);

-- Example 2: Unique constraint defined at table level
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_code VARCHAR(20),
    product_name VARCHAR(100),
    sku VARCHAR(50),
    CONSTRAINT uk_product_code UNIQUE (product_code),  -- Named unique constraint
    CONSTRAINT uk_sku UNIQUE (sku)
);

-- Example 3: Composite unique constraint (multiple columns)
CREATE TABLE student_courses (
    student_id INTEGER,
    course_id INTEGER,
    enrollment_date DATE,
    CONSTRAINT uk_student_course UNIQUE (student_id, course_id)  -- Combination must be unique
);

-- Example 4: Unique constraint with NULL values
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,  -- NULL values are allowed and considered unique
    phone VARCHAR(20) UNIQUE
);

-- Example 5: Adding unique constraint to existing table
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    email VARCHAR(100),
    phone VARCHAR(20)
);

-- Add unique constraint
ALTER TABLE customers
ADD CONSTRAINT uk_customer_email UNIQUE (email);

-- Example 6: Unique constraint on expression (functional unique index)
CREATE TABLE users_upper (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    email VARCHAR(100)
);

-- Create unique index on expression
CREATE UNIQUE INDEX uk_username_upper ON users_upper (UPPER(username));

-- Example 7: Partial unique constraint (unique only for certain rows)
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    order_number VARCHAR(20),
    status VARCHAR(20),
    customer_id INTEGER
);

-- Unique constraint only for active orders
CREATE UNIQUE INDEX uk_active_order_number 
ON orders (order_number) 
WHERE status = 'active';

-- Insert sample data
INSERT INTO users (username, email, first_name, last_name) VALUES
    ('alice_user', 'alice@example.com', 'Alice', 'Johnson'),
    ('bob_user', 'bob@example.com', 'Bob', 'Smith'),
    ('charlie_user', 'charlie@example.com', 'Charlie', 'Brown');

INSERT INTO products (product_code, product_name, sku) VALUES
    ('PROD001', 'Laptop', 'SKU-LAP-001'),
    ('PROD002', 'Mouse', 'SKU-MOU-001'),
    ('PROD003', 'Keyboard', 'SKU-KEY-001');

INSERT INTO student_courses (student_id, course_id, enrollment_date) VALUES
    (1, 101, '2024-01-15'),
    (1, 102, '2024-01-15'),
    (2, 101, '2024-01-16'),
    (2, 102, '2024-01-16');

INSERT INTO employees (first_name, last_name, email, phone) VALUES
    ('John', 'Doe', 'john.doe@example.com', '555-0101'),
    ('Jane', 'Smith', 'jane.smith@example.com', '555-0102'),
    ('Bob', 'Johnson', NULL, '555-0103'),  -- NULL email is allowed
    ('Alice', 'Williams', NULL, NULL);     -- Multiple NULLs are allowed

INSERT INTO customers (email, phone) VALUES
    ('customer1@example.com', '555-1001'),
    ('customer2@example.com', '555-1002'),
    (NULL, '555-1003');  -- NULL email is allowed

INSERT INTO users_upper (username, email) VALUES
    ('AliceUser', 'alice@example.com'),
    ('BobUser', 'bob@example.com');

INSERT INTO orders (order_number, status, customer_id) VALUES
    ('ORD001', 'active', 1),
    ('ORD002', 'completed', 1),
    ('ORD003', 'active', 2);

-- Example 8: Try to insert duplicate unique value (will fail)
-- INSERT INTO users (username, email, first_name, last_name)
-- VALUES ('alice_user', 'newemail@example.com', 'New', 'User');
-- ERROR: duplicate key value violates unique constraint "users_username_key"

-- Example 9: Try to insert duplicate email (will fail)
-- INSERT INTO users (username, email, first_name, last_name)
-- VALUES ('new_user', 'alice@example.com', 'New', 'User');
-- ERROR: duplicate key value violates unique constraint "users_email_key"

-- Example 10: Try to insert duplicate composite unique (will fail)
-- INSERT INTO student_courses (student_id, course_id, enrollment_date)
-- VALUES (1, 101, '2024-02-01');
-- ERROR: duplicate key value violates unique constraint "uk_student_course"

-- But this is allowed (different combination):
INSERT INTO student_courses (student_id, course_id, enrollment_date)
VALUES (1, 103, '2024-02-01');  -- OK: different course_id

-- Example 11: NULL values in unique columns
-- Multiple NULLs are allowed in unique columns
INSERT INTO employees (first_name, last_name, email, phone)
VALUES ('Test', 'User', NULL, '555-9999');  -- OK: NULL is allowed

-- Example 12: Case-insensitive unique constraint
-- Username 'AliceUser' and 'aliceuser' would conflict with the functional index
-- INSERT INTO users_upper (username, email)
-- VALUES ('aliceuser', 'test@example.com');
-- ERROR: duplicate key value violates unique constraint "uk_username_upper"

-- Example 13: Partial unique constraint
-- Can have duplicate order_number if status is not 'active'
INSERT INTO orders (order_number, status, customer_id)
VALUES ('ORD001', 'completed', 3);  -- OK: different status

-- But cannot have duplicate order_number with 'active' status
-- INSERT INTO orders (order_number, status, customer_id)
-- VALUES ('ORD001', 'active', 3);
-- ERROR: duplicate key value violates unique constraint "uk_active_order_number"

-- Query examples
SELECT * FROM users;
SELECT * FROM products;
SELECT * FROM student_courses;
SELECT * FROM employees;
SELECT * FROM customers;
SELECT * FROM orders;

-- Example 14: Query to see unique constraints
SELECT
    tc.table_name,
    kcu.column_name,
    tc.constraint_name,
    tc.constraint_type
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
    ON tc.constraint_name = kcu.constraint_name
WHERE tc.constraint_type = 'UNIQUE'
    AND tc.table_schema = 'public'
ORDER BY tc.table_name, kcu.ordinal_position;

-- Example 15: Dropping unique constraint
-- ALTER TABLE users DROP CONSTRAINT users_email_key;

-- Example 16: Adding unique constraint
-- ALTER TABLE users ADD CONSTRAINT uk_email UNIQUE (email);

-- Example 17: Unique constraint vs Primary key
-- Primary key: NOT NULL + UNIQUE, only one per table
-- Unique constraint: Allows NULL, multiple per table

-- Clean up
-- DROP TABLE IF EXISTS users CASCADE;
-- DROP TABLE IF EXISTS products CASCADE;
-- DROP TABLE IF EXISTS student_courses CASCADE;
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS customers CASCADE;
-- DROP TABLE IF EXISTS users_upper CASCADE;
-- DROP TABLE IF EXISTS orders CASCADE;

