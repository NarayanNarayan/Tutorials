-- INNER JOIN Examples
-- This file demonstrates INNER JOIN operations in PostgreSQL

-- Clean up
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS customers CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS departments CASCADE;
DROP TABLE IF EXISTS employees CASCADE;

-- Setup: Create sample tables
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100),
    city VARCHAR(50)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date DATE NOT NULL,
    total_amount DECIMAL(10, 2),
    status VARCHAR(20)
);

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2),
    category VARCHAR(50)
);

CREATE TABLE order_items (
    item_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    unit_price DECIMAL(10, 2)
);

CREATE TABLE departments (
    department_id SERIAL PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL,
    location VARCHAR(100)
);

CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    department_id INTEGER,
    salary DECIMAL(10, 2)
);

-- Insert sample data
INSERT INTO customers (first_name, last_name, email, city) VALUES
    ('John', 'Doe', 'john.doe@example.com', 'New York'),
    ('Jane', 'Smith', 'jane.smith@example.com', 'Los Angeles'),
    ('Bob', 'Johnson', 'bob.johnson@example.com', 'Chicago'),
    ('Alice', 'Williams', 'alice.williams@example.com', 'New York'),
    ('Charlie', 'Brown', 'charlie.brown@example.com', 'Boston');

INSERT INTO orders (customer_id, order_date, total_amount, status) VALUES
    (1, '2024-01-15', 299.99, 'completed'),
    (1, '2024-02-20', 149.99, 'pending'),
    (2, '2024-01-18', 499.99, 'completed'),
    (3, '2024-02-10', 199.99, 'processing'),
    (5, '2024-03-01', 89.99, 'completed');

INSERT INTO products (product_name, price, category) VALUES
    ('Laptop', 999.99, 'Electronics'),
    ('Mouse', 29.99, 'Electronics'),
    ('Keyboard', 79.99, 'Electronics'),
    ('Desk Chair', 299.99, 'Furniture'),
    ('Monitor', 249.99, 'Electronics');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    (1, 1, 1, 999.99),
    (1, 2, 2, 29.99),
    (2, 3, 1, 79.99),
    (3, 1, 1, 999.99),
    (3, 5, 2, 249.99),
    (4, 4, 1, 299.99),
    (5, 2, 3, 29.99);

INSERT INTO departments (department_name, location) VALUES
    ('Engineering', 'New York'),
    ('Sales', 'Los Angeles'),
    ('Marketing', 'Chicago'),
    ('HR', 'Boston');

INSERT INTO employees (first_name, last_name, department_id, salary) VALUES
    ('Alice', 'Johnson', 1, 75000.00),
    ('Bob', 'Smith', 1, 80000.00),
    ('Charlie', 'Brown', 2, 65000.00),
    ('Diana', 'Prince', 2, 70000.00),
    ('Edward', 'Norton', 3, 72000.00),
    ('Frank', 'Miller', NULL, 85000.00);  -- No department

-- Example 1: Basic INNER JOIN (two tables)
SELECT 
    c.first_name,
    c.last_name,
    o.order_date,
    o.total_amount
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id;

-- Example 2: INNER JOIN with table aliases
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_id,
    o.order_date,
    o.total_amount
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id;  -- JOIN is same as INNER JOIN

-- Example 3: INNER JOIN with WHERE clause
SELECT 
    c.first_name,
    c.last_name,
    o.order_date,
    o.total_amount
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.status = 'completed';

-- Example 4: INNER JOIN with multiple conditions
SELECT 
    c.first_name,
    c.last_name,
    o.order_date,
    o.total_amount
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id 
    AND o.order_date > '2024-02-01';

-- Example 5: Multiple INNER JOINs (three tables)
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_date,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    (oi.quantity * oi.unit_price) AS line_total
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id;

-- Example 6: INNER JOIN with aggregate functions
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    COUNT(o.order_id) AS order_count,
    SUM(o.total_amount) AS total_spent,
    AVG(o.total_amount) AS avg_order_amount
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name;

-- Example 7: INNER JOIN with ORDER BY
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_date,
    o.total_amount
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
ORDER BY o.order_date DESC, o.total_amount DESC;

-- Example 8: INNER JOIN with HAVING
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    COUNT(o.order_id) AS order_count,
    SUM(o.total_amount) AS total_spent
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(o.order_id) > 1;

-- Example 9: INNER JOIN with subquery
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_date,
    o.total_amount
FROM customers c
INNER JOIN (
    SELECT * FROM orders WHERE status = 'completed'
) o ON c.customer_id = o.customer_id;

-- Example 10: INNER JOIN employees and departments
SELECT 
    e.first_name || ' ' || e.last_name AS employee_name,
    d.department_name,
    d.location,
    e.salary
FROM employees e
INNER JOIN departments d ON e.department_id = d.department_id;

-- Example 11: INNER JOIN with USING clause (when column names match)
-- Note: This requires the join column to have the same name in both tables
CREATE TABLE customers_backup (
    customer_id INTEGER PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50)
);

INSERT INTO customers_backup VALUES
    (1, 'John', 'Doe'),
    (2, 'Jane', 'Smith');

-- Using USING clause
SELECT 
    c.first_name,
    c.last_name,
    cb.first_name AS backup_first_name
FROM customers c
INNER JOIN customers_backup cb USING (customer_id);

-- Example 12: INNER JOIN vs WHERE clause (old syntax)
-- Old style (not recommended):
SELECT 
    c.first_name,
    c.last_name,
    o.order_date
FROM customers c, orders o
WHERE c.customer_id = o.customer_id;

-- Modern style (recommended):
SELECT 
    c.first_name,
    c.last_name,
    o.order_date
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id;

-- Example 13: INNER JOIN with complex conditions
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_date,
    o.total_amount,
    CASE 
        WHEN o.total_amount > 300 THEN 'High Value'
        WHEN o.total_amount > 150 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS order_category
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_date >= '2024-01-01'
ORDER BY o.total_amount DESC;

-- Example 14: INNER JOIN to find customers who ordered specific products
SELECT DISTINCT
    c.first_name || ' ' || c.last_name AS customer_name,
    p.product_name
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
WHERE p.category = 'Electronics';

-- Example 15: INNER JOIN with date functions
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_date,
    CURRENT_DATE - o.order_date AS days_ago
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_date >= CURRENT_DATE - INTERVAL '30 days';

-- Note: INNER JOIN excludes rows without matches
-- Customer with ID 4 has no orders, so they won't appear in the results

-- Clean up
DROP TABLE IF EXISTS customers_backup CASCADE;
-- DROP TABLE IF EXISTS order_items CASCADE;
-- DROP TABLE IF EXISTS orders CASCADE;
-- DROP TABLE IF EXISTS customers CASCADE;
-- DROP TABLE IF EXISTS products CASCADE;
-- DROP TABLE IF EXISTS departments CASCADE;
-- DROP TABLE IF EXISTS employees CASCADE;

