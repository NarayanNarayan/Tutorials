-- Check Constraint Examples
-- This file demonstrates check constraints for data validation

-- Clean up
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS students CASCADE;

-- Example 1: Simple check constraint on a single column
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    age INTEGER CHECK (age >= 18 AND age <= 65),  -- Age must be between 18 and 65
    salary DECIMAL(10, 2) CHECK (salary > 0),       -- Salary must be positive
    email VARCHAR(100)
);

-- Example 2: Named check constraint
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    discount_percent DECIMAL(5, 2),
    stock_quantity INTEGER NOT NULL,
    CONSTRAINT chk_price_positive CHECK (price > 0),
    CONSTRAINT chk_discount_range CHECK (discount_percent >= 0 AND discount_percent <= 100),
    CONSTRAINT chk_stock_non_negative CHECK (stock_quantity >= 0)
);

-- Example 3: Check constraint with multiple columns
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    order_date DATE NOT NULL,
    ship_date DATE,
    delivery_date DATE,
    CONSTRAINT chk_dates_logical CHECK (
        ship_date IS NULL OR ship_date >= order_date
    ),
    CONSTRAINT chk_delivery_after_ship CHECK (
        delivery_date IS NULL OR ship_date IS NULL OR delivery_date >= ship_date
    )
);

-- Example 4: Check constraint with functions
CREATE TABLE students (
    student_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100),
    gpa DECIMAL(3, 2),
    enrollment_year INTEGER,
    CONSTRAINT chk_email_format CHECK (
        email IS NULL OR email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'
    ),
    CONSTRAINT chk_gpa_range CHECK (gpa IS NULL OR (gpa >= 0 AND gpa <= 4.0)),
    CONSTRAINT chk_enrollment_year CHECK (
        enrollment_year IS NULL OR (enrollment_year >= 2000 AND enrollment_year <= EXTRACT(YEAR FROM CURRENT_DATE) + 1)
    )
);

-- Example 5: Check constraint with subquery (PostgreSQL 9.2+)
CREATE TABLE accounts (
    account_id SERIAL PRIMARY KEY,
    account_type VARCHAR(20) NOT NULL,
    balance DECIMAL(12, 2) NOT NULL DEFAULT 0,
    CONSTRAINT chk_balance_non_negative CHECK (balance >= 0),
    CONSTRAINT chk_account_type CHECK (account_type IN ('checking', 'savings', 'credit'))
);

-- Example 6: Adding check constraint to existing table
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    password_hash VARCHAR(255),
    age INTEGER
);

ALTER TABLE users
ADD CONSTRAINT chk_age_adult CHECK (age IS NULL OR age >= 18);

ALTER TABLE users
ADD CONSTRAINT chk_password_length CHECK (
    password_hash IS NULL OR LENGTH(password_hash) >= 8
);

-- Example 7: Check constraint with CASE expression
CREATE TABLE inventory (
    item_id SERIAL PRIMARY KEY,
    item_name VARCHAR(100) NOT NULL,
    quantity INTEGER NOT NULL,
    status VARCHAR(20) NOT NULL,
    CONSTRAINT chk_quantity_by_status CHECK (
        CASE 
            WHEN status = 'discontinued' THEN quantity = 0
            ELSE quantity >= 0
        END
    )
);

-- Example 8: Check constraint with date ranges
CREATE TABLE events (
    event_id SERIAL PRIMARY KEY,
    event_name VARCHAR(100) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    CONSTRAINT chk_event_dates CHECK (end_date >= start_date)
);

-- Example 9: Check constraint with time validation
CREATE TABLE appointments (
    appointment_id SERIAL PRIMARY KEY,
    appointment_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    CONSTRAINT chk_appointment_time CHECK (end_time > start_time)
);

-- Insert sample data
INSERT INTO employees (first_name, last_name, age, salary, email) VALUES
    ('John', 'Doe', 30, 75000.00, 'john@example.com'),
    ('Jane', 'Smith', 25, 80000.00, 'jane@example.com'),
    ('Bob', 'Johnson', 35, 65000.00, 'bob@example.com');

INSERT INTO products (product_name, price, discount_percent, stock_quantity) VALUES
    ('Laptop', 999.99, 10.00, 50),
    ('Mouse', 29.99, 0.00, 200),
    ('Keyboard', 79.99, 15.00, 150);

INSERT INTO orders (order_date, ship_date, delivery_date) VALUES
    ('2024-01-15', '2024-01-16', '2024-01-18'),
    ('2024-01-20', '2024-01-21', '2024-01-23'),
    ('2024-02-01', NULL, NULL);

INSERT INTO students (first_name, last_name, email, gpa, enrollment_year) VALUES
    ('Alice', 'Johnson', 'alice@university.edu', 3.75, 2024),
    ('Bob', 'Smith', 'bob@university.edu', 3.50, 2023),
    ('Charlie', 'Brown', 'charlie@university.edu', 2.80, 2024);

INSERT INTO accounts (account_type, balance) VALUES
    ('checking', 1500.00),
    ('savings', 5000.00),
    ('credit', -250.00);

INSERT INTO inventory (item_name, quantity, status) VALUES
    ('Product A', 100, 'active'),
    ('Product B', 0, 'discontinued'),
    ('Product C', 50, 'active');

INSERT INTO events (event_name, start_date, end_date) VALUES
    ('Conference', '2024-06-01', '2024-06-03'),
    ('Workshop', '2024-07-15', '2024-07-15');

INSERT INTO appointments (appointment_date, start_time, end_time) VALUES
    ('2024-03-15', '09:00:00', '10:00:00'),
    ('2024-03-15', '14:00:00', '15:30:00');

-- Example 10: Try to insert invalid data (will fail)
-- INSERT INTO employees (first_name, last_name, age, salary)
-- VALUES ('Test', 'User', 16, 50000.00);
-- ERROR: new row for relation "employees" violates check constraint "employees_age_check"

-- INSERT INTO employees (first_name, last_name, age, salary)
-- VALUES ('Test', 'User', 30, -1000.00);
-- ERROR: new row for relation "employees" violates check constraint "employees_salary_check"

-- INSERT INTO products (product_name, price, discount_percent, stock_quantity)
-- VALUES ('Test Product', 100.00, 150.00, 10);
-- ERROR: new row for relation "products" violates check constraint "chk_discount_range"

-- INSERT INTO orders (order_date, ship_date, delivery_date)
-- VALUES ('2024-01-20', '2024-01-15', '2024-01-18');
-- ERROR: new row for relation "orders" violates check constraint "chk_dates_logical"

-- INSERT INTO students (first_name, last_name, email, gpa)
-- VALUES ('Test', 'Student', 'invalid-email', 3.5);
-- ERROR: new row for relation "students" violates check constraint "chk_email_format"

-- INSERT INTO accounts (account_type, balance)
-- VALUES ('invalid_type', 1000.00);
-- ERROR: new row for relation "accounts" violates check constraint "chk_account_type"

-- INSERT INTO inventory (item_name, quantity, status)
-- VALUES ('Test Item', 10, 'discontinued');
-- ERROR: new row for relation "inventory" violates check constraint "chk_quantity_by_status"

-- Query examples
SELECT * FROM employees;
SELECT * FROM products;
SELECT * FROM orders;
SELECT * FROM students;
SELECT * FROM accounts;
SELECT * FROM inventory;
SELECT * FROM events;
SELECT * FROM appointments;

-- Example 11: Query to see check constraints
SELECT
    tc.table_name,
    tc.constraint_name,
    cc.check_clause
FROM information_schema.table_constraints AS tc
JOIN information_schema.check_constraints AS cc
    ON tc.constraint_name = cc.constraint_name
WHERE tc.constraint_type = 'CHECK'
    AND tc.table_schema = 'public'
ORDER BY tc.table_name, tc.constraint_name;

-- Example 12: Dropping check constraint
-- ALTER TABLE employees DROP CONSTRAINT employees_age_check;

-- Example 13: Adding check constraint
-- ALTER TABLE employees ADD CONSTRAINT chk_age CHECK (age >= 18 AND age <= 65);

-- Example 14: Modifying check constraint (drop and recreate)
-- ALTER TABLE employees DROP CONSTRAINT employees_age_check;
-- ALTER TABLE employees ADD CONSTRAINT chk_age CHECK (age >= 18 AND age <= 70);

-- Clean up
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS products CASCADE;
-- DROP TABLE IF EXISTS orders CASCADE;
-- DROP TABLE IF EXISTS students CASCADE;
-- DROP TABLE IF EXISTS accounts CASCADE;
-- DROP TABLE IF EXISTS users CASCADE;
-- DROP TABLE IF EXISTS inventory CASCADE;
-- DROP TABLE IF EXISTS events CASCADE;
-- DROP TABLE IF EXISTS appointments CASCADE;

