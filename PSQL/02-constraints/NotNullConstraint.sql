-- NOT NULL Constraint Examples
-- This file demonstrates NOT NULL constraints in PostgreSQL

-- Clean up
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- Example 1: NOT NULL constraint on column definition
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,      -- Required field
    last_name VARCHAR(50) NOT NULL,       -- Required field
    email VARCHAR(100),                    -- Optional (can be NULL)
    hire_date DATE NOT NULL,               -- Required field
    salary DECIMAL(10, 2) NOT NULL,        -- Required field
    department_id INTEGER                  -- Optional (can be NULL)
);

-- Example 2: NOT NULL with other constraints
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL CHECK (price > 0),
    description TEXT,                      -- Optional
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Example 3: NOT NULL with DEFAULT values
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date DATE NOT NULL DEFAULT CURRENT_DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'pending',
    total_amount DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    notes TEXT                             -- Optional
);

-- Example 4: Adding NOT NULL to existing table
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50),
    email VARCHAR(100),
    password_hash VARCHAR(255)
);

-- Add NOT NULL constraint (requires existing rows to have values)
-- First, update any NULL values
UPDATE users SET username = 'unknown' WHERE username IS NULL;
UPDATE users SET email = 'noemail@example.com' WHERE email IS NULL;

-- Then add NOT NULL constraint
ALTER TABLE users
ALTER COLUMN username SET NOT NULL;

ALTER TABLE users
ALTER COLUMN email SET NOT NULL;

-- Example 5: Removing NOT NULL constraint
-- ALTER TABLE users
-- ALTER COLUMN password_hash DROP NOT NULL;

-- Example 6: NOT NULL with foreign keys
CREATE TABLE departments (
    department_id SERIAL PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL,
    location VARCHAR(100) NOT NULL
);

CREATE TABLE employees_dept (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    department_id INTEGER NOT NULL,  -- Required foreign key
    CONSTRAINT fk_department FOREIGN KEY (department_id)
        REFERENCES departments(department_id)
);

-- Example 7: NOT NULL with CHECK constraint
CREATE TABLE students (
    student_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL,
    gpa DECIMAL(3, 2) NOT NULL CHECK (gpa >= 0 AND gpa <= 4.0),
    enrollment_date DATE NOT NULL
);

-- Insert sample data
INSERT INTO employees (first_name, last_name, email, hire_date, salary, department_id) VALUES
    ('John', 'Doe', 'john.doe@example.com', '2020-01-15', 75000.00, 1),
    ('Jane', 'Smith', 'jane.smith@example.com', '2019-03-20', 80000.00, 1),
    ('Bob', 'Johnson', NULL, '2021-06-10', 65000.00, NULL);  -- email and department_id can be NULL

INSERT INTO products (product_name, price, description) VALUES
    ('Laptop', 999.99, 'High-performance laptop'),
    ('Mouse', 29.99, NULL),  -- description can be NULL
    ('Keyboard', 79.99, 'Mechanical keyboard');

INSERT INTO orders (customer_id, order_date, status, total_amount) VALUES
    (1, '2024-01-15', 'pending', 299.99),
    (2, DEFAULT, 'processing', 149.99),  -- Uses default for order_date
    (3, '2024-01-20', DEFAULT, 499.99);  -- Uses default for status

INSERT INTO departments (department_name, location) VALUES
    ('Engineering', 'New York'),
    ('Sales', 'Los Angeles'),
    ('Marketing', 'Chicago');

INSERT INTO employees_dept (first_name, last_name, department_id) VALUES
    ('Alice', 'Williams', 1),
    ('Charlie', 'Brown', 2),
    ('Diana', 'Prince', 1);

INSERT INTO students (first_name, last_name, email, gpa, enrollment_date) VALUES
    ('Alice', 'Johnson', 'alice@university.edu', 3.75, '2024-01-15'),
    ('Bob', 'Smith', 'bob@university.edu', 3.50, '2023-09-01'),
    ('Charlie', 'Brown', 'charlie@university.edu', 2.80, '2024-01-15');

-- Example 8: Try to insert NULL into NOT NULL column (will fail)
-- INSERT INTO employees (first_name, last_name, email, hire_date, salary)
-- VALUES (NULL, 'Test', 'test@example.com', '2024-01-15', 50000.00);
-- ERROR: null value in column "first_name" violates not-null constraint

-- INSERT INTO employees (first_name, last_name, email, hire_date, salary)
-- VALUES ('Test', 'User', 'test@example.com', NULL, 50000.00);
-- ERROR: null value in column "hire_date" violates not-null constraint

-- Example 9: UPDATE with NULL on NOT NULL column (will fail)
-- UPDATE employees SET first_name = NULL WHERE employee_id = 1;
-- ERROR: null value in column "first_name" violates not-null constraint

-- Example 10: Query to find NOT NULL columns
SELECT
    table_name,
    column_name,
    is_nullable,
    data_type
FROM information_schema.columns
WHERE table_schema = 'public'
    AND is_nullable = 'NO'
    AND table_name IN ('employees', 'products', 'orders', 'students')
ORDER BY table_name, ordinal_position;

-- Example 11: Working with NULL and NOT NULL
-- Columns with NOT NULL cannot be NULL
-- Columns without NOT NULL can be NULL

SELECT 
    employee_id,
    first_name,
    last_name,
    email,  -- Can be NULL
    CASE 
        WHEN email IS NULL THEN 'No email'
        ELSE email
    END AS email_display
FROM employees;

-- Example 12: COALESCE to handle NULL values
SELECT 
    employee_id,
    first_name || ' ' || last_name AS full_name,
    COALESCE(email, 'No email provided') AS email,
    COALESCE(department_id::TEXT, 'No department') AS department
FROM employees;

-- Example 13: Adding NOT NULL with default for existing NULL values
CREATE TABLE test_table (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50),
    status VARCHAR(20)
);

-- Insert some data with NULLs
INSERT INTO test_table (name, status) VALUES
    ('Item 1', 'active'),
    ('Item 2', NULL),
    ('Item 3', 'inactive');

-- Set default for NULL values
UPDATE test_table SET status = 'unknown' WHERE status IS NULL;

-- Now add NOT NULL constraint
ALTER TABLE test_table
ALTER COLUMN status SET NOT NULL;

-- Or add NOT NULL with default in one step (PostgreSQL 11+)
-- ALTER TABLE test_table
-- ALTER COLUMN status SET NOT NULL,
-- ALTER COLUMN status SET DEFAULT 'unknown';

-- Query examples
SELECT * FROM employees;
SELECT * FROM products;
SELECT * FROM orders;
SELECT * FROM employees_dept;
SELECT * FROM students;

-- Example 14: Dropping NOT NULL constraint
-- ALTER TABLE employees
-- ALTER COLUMN email DROP NOT NULL;

-- Example 15: Adding NOT NULL constraint
-- ALTER TABLE employees
-- ALTER COLUMN email SET NOT NULL;
-- Note: This will fail if there are existing NULL values

-- Clean up
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS products CASCADE;
-- DROP TABLE IF EXISTS orders CASCADE;
-- DROP TABLE IF EXISTS users CASCADE;
-- DROP TABLE IF EXISTS departments CASCADE;
-- DROP TABLE IF EXISTS employees_dept CASCADE;
-- DROP TABLE IF EXISTS students CASCADE;
-- DROP TABLE IF EXISTS test_table CASCADE;

