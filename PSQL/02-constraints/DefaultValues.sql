-- Default Values Examples
-- This file demonstrates default values for columns in PostgreSQL

-- Clean up
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS logs CASCADE;

-- Example 1: Default value with constant
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    status VARCHAR(20) DEFAULT 'active',           -- Default constant
    salary DECIMAL(10, 2) DEFAULT 50000.00,         -- Default numeric
    is_active BOOLEAN DEFAULT TRUE,                 -- Default boolean
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP  -- Default function
);

-- Example 2: Default value with function
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date DATE DEFAULT CURRENT_DATE,                    -- Current date
    order_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,          -- Current timestamp
    status VARCHAR(20) DEFAULT 'pending',
    total_amount DECIMAL(10, 2) DEFAULT 0.00,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Example 3: Default value with expression
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    discount_percent DECIMAL(5, 2) DEFAULT 0.00,
    final_price DECIMAL(10, 2) GENERATED ALWAYS AS (
        price * (1 - discount_percent / 100)
    ) STORED,
    stock_quantity INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Example 4: Default value with array
CREATE TABLE user_preferences (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    favorite_colors TEXT[] DEFAULT ARRAY['blue', 'green'],  -- Default array
    notification_settings JSONB DEFAULT '{"email": true, "sms": false}'::JSONB
);

-- Example 5: Default value with UUID
CREATE TABLE users (
    user_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),  -- Generate UUID
    username VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Example 6: Adding default value to existing column
CREATE TABLE logs (
    log_id SERIAL PRIMARY KEY,
    message TEXT,
    log_level VARCHAR(20),
    created_at TIMESTAMP
);

-- Add default value
ALTER TABLE logs
ALTER COLUMN log_level SET DEFAULT 'INFO';

ALTER TABLE logs
ALTER COLUMN created_at SET DEFAULT CURRENT_TIMESTAMP;

-- Example 7: Default value with sequence
CREATE SEQUENCE order_number_seq START 1000;

CREATE TABLE orders_with_seq (
    order_id SERIAL PRIMARY KEY,
    order_number INTEGER DEFAULT nextval('order_number_seq'),
    customer_id INTEGER NOT NULL,
    order_date DATE DEFAULT CURRENT_DATE
);

-- Example 8: Default value with subquery (not directly supported, but can use trigger)
-- For complex defaults, use triggers (covered in 08-triggers)

-- Example 9: Default value that depends on other columns (using generated column)
CREATE TABLE invoices (
    invoice_id SERIAL PRIMARY KEY,
    subtotal DECIMAL(10, 2) NOT NULL,
    tax_rate DECIMAL(5, 2) DEFAULT 0.10,  -- 10% default tax
    tax_amount DECIMAL(10, 2) GENERATED ALWAYS AS (
        subtotal * tax_rate
    ) STORED,
    total_amount DECIMAL(10, 2) GENERATED ALWAYS AS (
        subtotal + (subtotal * tax_rate)
    ) STORED,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Example 10: Default value with conditional logic (using CASE in generated column)
CREATE TABLE employees_with_bonus (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    salary DECIMAL(10, 2) NOT NULL,
    department VARCHAR(50) DEFAULT 'General',
    bonus_percent DECIMAL(5, 2) GENERATED ALWAYS AS (
        CASE 
            WHEN department = 'Sales' THEN 0.15
            WHEN department = 'Engineering' THEN 0.10
            ELSE 0.05
        END
    ) STORED,
    bonus_amount DECIMAL(10, 2) GENERATED ALWAYS AS (
        salary * CASE 
            WHEN department = 'Sales' THEN 0.15
            WHEN department = 'Engineering' THEN 0.10
            ELSE 0.05
        END
    ) STORED
);

-- Insert sample data
-- Example 11: Insert without specifying default columns
INSERT INTO employees (first_name, last_name) VALUES
    ('John', 'Doe'),      -- Uses defaults for status, salary, is_active, created_at
    ('Jane', 'Smith'),
    ('Bob', 'Johnson');

-- Example 12: Insert with some defaults, override others
INSERT INTO employees (first_name, last_name, status, salary) VALUES
    ('Alice', 'Williams', 'inactive', 60000.00);  -- Overrides status and salary defaults

-- Example 13: Insert using DEFAULT keyword explicitly
INSERT INTO employees (first_name, last_name, status, salary) VALUES
    ('Charlie', 'Brown', DEFAULT, DEFAULT);  -- Explicitly use defaults

INSERT INTO orders (customer_id, status) VALUES
    (1, 'pending'),
    (2, DEFAULT),  -- Uses default 'pending'
    (3, 'processing');

INSERT INTO products (product_name, price, discount_percent) VALUES
    ('Laptop', 999.99, 10.00),
    ('Mouse', 29.99, DEFAULT),  -- Uses default 0.00
    ('Keyboard', 79.99, 15.00);

INSERT INTO user_preferences (username) VALUES
    ('alice_user'),  -- Uses default array and JSONB
    ('bob_user');

INSERT INTO users (username, email) VALUES
    ('alice_user', 'alice@example.com'),  -- UUID and timestamp generated automatically
    ('bob_user', 'bob@example.com');

INSERT INTO logs (message) VALUES
    ('System started'),  -- log_level and created_at use defaults
    ('User logged in'),
    ('Error occurred');

INSERT INTO orders_with_seq (customer_id) VALUES
    (1),  -- order_number and order_date use defaults
    (2),
    (3);

INSERT INTO invoices (subtotal, tax_rate) VALUES
    (1000.00, DEFAULT),  -- Uses default 0.10 tax rate
    (500.00, 0.08),      -- Overrides default tax rate
    (750.00, DEFAULT);

INSERT INTO employees_with_bonus (first_name, salary, department) VALUES
    ('Sales Person', 60000.00, 'Sales'),
    ('Engineer', 80000.00, 'Engineering'),
    ('Manager', 70000.00, DEFAULT);  -- Uses default 'General'

-- Query examples
SELECT * FROM employees;
SELECT * FROM orders;
SELECT * FROM products;
SELECT * FROM user_preferences;
SELECT * FROM users;
SELECT * FROM logs;
SELECT * FROM orders_with_seq;
SELECT * FROM invoices;
SELECT * FROM employees_with_bonus;

-- Example 14: Query to see default values
SELECT
    table_name,
    column_name,
    column_default,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
    AND column_default IS NOT NULL
ORDER BY table_name, ordinal_position;

-- Example 15: Modifying default values
-- Change default value
ALTER TABLE employees
ALTER COLUMN status SET DEFAULT 'inactive';

-- Remove default value
-- ALTER TABLE employees
-- ALTER COLUMN status DROP DEFAULT;

-- Example 16: Default values in expressions
SELECT 
    first_name,
    status,
    COALESCE(status, 'unknown') AS status_display  -- Handle NULL if default not applied
FROM employees;

-- Example 17: Using defaults in UPDATE
-- You cannot use DEFAULT in UPDATE directly, but you can:
UPDATE employees
SET status = DEFAULT
WHERE employee_id = 1;

-- Or explicitly set the default value:
UPDATE employees
SET status = 'active'  -- The default value
WHERE employee_id = 1;

-- Clean up
-- DROP SEQUENCE IF EXISTS order_number_seq CASCADE;
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS orders CASCADE;
-- DROP TABLE IF EXISTS products CASCADE;
-- DROP TABLE IF EXISTS user_preferences CASCADE;
-- DROP TABLE IF EXISTS users CASCADE;
-- DROP TABLE IF EXISTS logs CASCADE;
-- DROP TABLE IF EXISTS orders_with_seq CASCADE;
-- DROP TABLE IF EXISTS invoices CASCADE;
-- DROP TABLE IF EXISTS employees_with_bonus CASCADE;

