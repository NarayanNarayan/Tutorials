-- CREATE TABLE Examples
-- This file demonstrates various ways to create tables in PostgreSQL

-- Clean up existing tables
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS departments CASCADE;
DROP TABLE IF EXISTS simple_table CASCADE;

-- Example 1: Basic table creation
CREATE TABLE simple_table (
    id INTEGER,
    name VARCHAR(50),
    value NUMERIC(10, 2)
);

-- Example 2: Table with constraints (covered in detail in 02-constraints)
CREATE TABLE departments (
    department_id SERIAL PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL,
    location VARCHAR(100),
    budget DECIMAL(12, 2) DEFAULT 0.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Example 3: Table with multiple columns and various data types
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20),
    hire_date DATE NOT NULL,
    salary DECIMAL(10, 2) CHECK (salary >= 0),
    department_id INTEGER,
    manager_id INTEGER,
    is_active BOOLEAN DEFAULT TRUE,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Example 4: Table with foreign key (will be covered in detail in 02-constraints)
ALTER TABLE employees
ADD CONSTRAINT fk_department
FOREIGN KEY (department_id) REFERENCES departments(department_id);

-- Example 5: Table with computed/derived columns (PostgreSQL 12+)
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    discount_percent DECIMAL(5, 2) DEFAULT 0,
    -- Generated column (computed)
    final_price DECIMAL(10, 2) GENERATED ALWAYS AS (
        price * (1 - discount_percent / 100)
    ) STORED,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Example 6: Table with array column
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_name VARCHAR(100),
    product_ids INTEGER[],  -- Array of integers
    order_date DATE DEFAULT CURRENT_DATE,
    status VARCHAR(20) DEFAULT 'pending'
);

-- Example 7: Table with JSON column
CREATE TABLE user_profiles (
    profile_id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL,
    preferences JSONB,  -- JSONB for better performance
    metadata JSON,      -- JSON for text-based storage
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Example 8: Temporary table (exists only for the session)
CREATE TEMP TABLE temp_analysis (
    id INTEGER,
    data_point NUMERIC(10, 2),
    category VARCHAR(50)
);

-- Example 9: Table with LIKE clause (copy structure from another table)
CREATE TABLE employees_backup (LIKE employees INCLUDING ALL);

-- Example 10: Table with INHERITS (table inheritance)
CREATE TABLE managers (
    bonus DECIMAL(10, 2) DEFAULT 0,
    team_size INTEGER DEFAULT 0
) INHERITS (employees);

-- Insert sample data
INSERT INTO departments (department_name, location, budget) VALUES
    ('Engineering', 'New York', 500000.00),
    ('Sales', 'Los Angeles', 300000.00),
    ('Marketing', 'Chicago', 250000.00);

INSERT INTO employees (first_name, last_name, email, hire_date, salary, department_id) VALUES
    ('John', 'Doe', 'john.doe@example.com', '2020-01-15', 75000.00, 1),
    ('Jane', 'Smith', 'jane.smith@example.com', '2019-03-20', 80000.00, 1),
    ('Bob', 'Johnson', 'bob.johnson@example.com', '2021-06-10', 65000.00, 2);

INSERT INTO products (name, price, discount_percent) VALUES
    ('Laptop', 999.99, 10),
    ('Mouse', 29.99, 0),
    ('Keyboard', 79.99, 15);

-- Query examples
SELECT * FROM departments;
SELECT * FROM employees;
SELECT * FROM products;

-- Show table structure
\d employees

-- Show all tables
\dt

-- Example: Alter table (adding column)
ALTER TABLE employees ADD COLUMN middle_name VARCHAR(50);

-- Example: Alter table (modifying column)
ALTER TABLE employees ALTER COLUMN phone TYPE VARCHAR(30);

-- Example: Alter table (renaming column)
ALTER TABLE employees RENAME COLUMN middle_name TO middle_initial;

-- Example: Alter table (dropping column)
ALTER TABLE employees DROP COLUMN IF EXISTS middle_initial;

-- Clean up
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS departments CASCADE;
-- DROP TABLE IF EXISTS products CASCADE;
-- DROP TABLE IF EXISTS orders CASCADE;
-- DROP TABLE IF EXISTS user_profiles CASCADE;
-- DROP TABLE IF EXISTS managers CASCADE;

