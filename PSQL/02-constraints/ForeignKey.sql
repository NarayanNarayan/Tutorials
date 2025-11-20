-- Foreign Key Constraint Examples
-- This file demonstrates foreign key constraints and referential integrity

-- Clean up
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS customers CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS departments CASCADE;
DROP TABLE IF EXISTS employees CASCADE;

-- Example 1: Basic foreign key relationship
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date DATE NOT NULL DEFAULT CURRENT_DATE,
    total_amount DECIMAL(10, 2),
    -- Foreign key with default behavior (RESTRICT)
    CONSTRAINT fk_customer FOREIGN KEY (customer_id) 
        REFERENCES customers(customer_id)
);

-- Example 2: Foreign key with ON DELETE CASCADE
CREATE TABLE order_items (
    item_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL,
    product_id INTEGER,
    quantity INTEGER NOT NULL DEFAULT 1,
    price DECIMAL(10, 2),
    -- Foreign key that cascades deletes
    CONSTRAINT fk_order FOREIGN KEY (order_id) 
        REFERENCES orders(order_id) 
        ON DELETE CASCADE
);

-- Example 3: Foreign key with ON DELETE SET NULL
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2),
    category_id INTEGER
);

CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL
);

-- Add foreign key with SET NULL
ALTER TABLE products
ADD CONSTRAINT fk_category FOREIGN KEY (category_id)
    REFERENCES categories(category_id)
    ON DELETE SET NULL;

-- Example 4: Foreign key with ON DELETE SET DEFAULT
CREATE TABLE departments (
    department_id SERIAL PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL
);

CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    department_id INTEGER DEFAULT 1,  -- Default department
    CONSTRAINT fk_department FOREIGN KEY (department_id)
        REFERENCES departments(department_id)
        ON DELETE SET DEFAULT
);

-- Example 5: Foreign key with ON UPDATE CASCADE
CREATE TABLE countries (
    country_code CHAR(2) PRIMARY KEY,
    country_name VARCHAR(100) NOT NULL
);

CREATE TABLE cities (
    city_id SERIAL PRIMARY KEY,
    city_name VARCHAR(100) NOT NULL,
    country_code CHAR(2),
    CONSTRAINT fk_country FOREIGN KEY (country_code)
        REFERENCES countries(country_code)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- Example 6: Self-referencing foreign key (hierarchical data)
CREATE TABLE employees_manager (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    manager_id INTEGER,
    CONSTRAINT fk_manager FOREIGN KEY (manager_id)
        REFERENCES employees_manager(employee_id)
        ON DELETE SET NULL
);

-- Example 7: Composite foreign key
CREATE TABLE course_enrollments (
    student_id INTEGER,
    course_id INTEGER,
    enrollment_date DATE,
    PRIMARY KEY (student_id, course_id)
);

CREATE TABLE grades (
    grade_id SERIAL PRIMARY KEY,
    student_id INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    grade VARCHAR(2),
    CONSTRAINT fk_enrollment FOREIGN KEY (student_id, course_id)
        REFERENCES course_enrollments(student_id, course_id)
        ON DELETE CASCADE
);

-- Insert sample data
INSERT INTO customers (first_name, last_name, email) VALUES
    ('John', 'Doe', 'john.doe@example.com'),
    ('Jane', 'Smith', 'jane.smith@example.com'),
    ('Bob', 'Johnson', 'bob.johnson@example.com');

INSERT INTO orders (customer_id, order_date, total_amount) VALUES
    (1, '2024-01-15', 299.99),
    (1, '2024-01-20', 149.99),
    (2, '2024-01-18', 499.99);

INSERT INTO order_items (order_id, product_id, quantity, price) VALUES
    (1, 101, 2, 149.99),
    (1, 102, 1, 29.99),
    (2, 103, 1, 149.99),
    (3, 101, 3, 149.99);

INSERT INTO categories (category_name) VALUES
    ('Electronics'),
    ('Clothing'),
    ('Books');

INSERT INTO products (product_name, price, category_id) VALUES
    ('Laptop', 999.99, 1),
    ('Mouse', 29.99, 1),
    ('T-Shirt', 19.99, 2),
    ('Novel', 14.99, 3);

INSERT INTO departments (department_name) VALUES
    ('Engineering'),
    ('Sales'),
    ('Marketing');

INSERT INTO employees (first_name, last_name, department_id) VALUES
    ('Alice', 'Williams', 1),
    ('Charlie', 'Brown', 1),
    ('Diana', 'Prince', 2);

INSERT INTO countries (country_code, country_name) VALUES
    ('US', 'United States'),
    ('CA', 'Canada'),
    ('UK', 'United Kingdom');

INSERT INTO cities (city_name, country_code) VALUES
    ('New York', 'US'),
    ('Toronto', 'CA'),
    ('London', 'UK');

INSERT INTO employees_manager (first_name, last_name, manager_id) VALUES
    ('CEO', 'Boss', NULL),  -- Top level, no manager
    ('Manager', 'One', 1),
    ('Employee', 'One', 2),
    ('Employee', 'Two', 2);

-- Example 8: Try to insert invalid foreign key (will fail)
-- INSERT INTO orders (customer_id, order_date, total_amount)
-- VALUES (999, '2024-01-25', 100.00);
-- ERROR: insert or update on table "orders" violates foreign key constraint "fk_customer"

-- Example 9: Try to delete referenced row (will fail with RESTRICT)
-- DELETE FROM customers WHERE customer_id = 1;
-- ERROR: update or delete on table "customers" violates foreign key constraint

-- Example 10: Delete with CASCADE (deletes related records)
DELETE FROM orders WHERE order_id = 1;
-- This will also delete all order_items with order_id = 1

-- Example 11: Delete with SET NULL
DELETE FROM categories WHERE category_id = 1;
-- Products with category_id = 1 will have category_id set to NULL

-- Example 12: Delete with SET DEFAULT
DELETE FROM departments WHERE department_id = 1;
-- Employees with department_id = 1 will have department_id set to DEFAULT (1)
-- But this will fail if default value doesn't exist!

-- Example 13: Update with CASCADE
UPDATE countries SET country_code = 'USA' WHERE country_code = 'US';
-- Cities with country_code = 'US' will be updated to 'USA'

-- Query examples
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_date,
    o.total_amount
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id;

SELECT 
    p.product_name,
    cat.category_name
FROM products p
LEFT JOIN categories cat ON p.category_id = cat.category_id;

-- Example 14: Query to see foreign key relationships
SELECT
    tc.table_name,
    kcu.column_name,
    ccu.table_name AS foreign_table_name,
    ccu.column_name AS foreign_column_name,
    rc.update_rule,
    rc.delete_rule
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
    ON tc.constraint_name = kcu.constraint_name
JOIN information_schema.constraint_column_usage AS ccu
    ON ccu.constraint_name = tc.constraint_name
JOIN information_schema.referential_constraints AS rc
    ON rc.constraint_name = tc.constraint_name
WHERE tc.constraint_type = 'FOREIGN KEY'
    AND tc.table_schema = 'public'
ORDER BY tc.table_name;

-- Example 15: Dropping foreign key constraint
-- ALTER TABLE orders DROP CONSTRAINT fk_customer;

-- Example 16: Adding foreign key constraint
-- ALTER TABLE orders
-- ADD CONSTRAINT fk_customer FOREIGN KEY (customer_id)
--     REFERENCES customers(customer_id);

-- Clean up
-- DROP TABLE IF EXISTS grades CASCADE;
-- DROP TABLE IF EXISTS course_enrollments CASCADE;
-- DROP TABLE IF EXISTS employees_manager CASCADE;
-- DROP TABLE IF EXISTS cities CASCADE;
-- DROP TABLE IF EXISTS countries CASCADE;
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS departments CASCADE;
-- DROP TABLE IF EXISTS products CASCADE;
-- DROP TABLE IF EXISTS categories CASCADE;
-- DROP TABLE IF EXISTS order_items CASCADE;
-- DROP TABLE IF EXISTS orders CASCADE;
-- DROP TABLE IF EXISTS customers CASCADE;

