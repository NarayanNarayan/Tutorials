-- LEFT JOIN Examples
-- This file demonstrates LEFT JOIN (LEFT OUTER JOIN) operations

-- Clean up
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS customers CASCADE;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS departments CASCADE;

-- Setup: Create sample tables
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER,
    order_date DATE NOT NULL,
    total_amount DECIMAL(10, 2),
    status VARCHAR(20)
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
INSERT INTO customers (first_name, last_name, email) VALUES
    ('John', 'Doe', 'john.doe@example.com'),
    ('Jane', 'Smith', 'jane.smith@example.com'),
    ('Bob', 'Johnson', 'bob.johnson@example.com'),
    ('Alice', 'Williams', 'alice.williams@example.com'),
    ('Charlie', 'Brown', 'charlie.brown@example.com');

INSERT INTO orders (customer_id, order_date, total_amount, status) VALUES
    (1, '2024-01-15', 299.99, 'completed'),
    (1, '2024-02-20', 149.99, 'pending'),
    (2, '2024-01-18', 499.99, 'completed'),
    (3, '2024-02-10', 199.99, 'processing');
    -- Note: Customer 4 and 5 have no orders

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

-- Example 1: Basic LEFT JOIN
-- Returns all customers, even if they have no orders
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_date,
    o.total_amount
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id;

-- Example 2: LEFT JOIN with WHERE to find customers without orders
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    c.email
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- Example 3: LEFT JOIN with aggregate functions
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    COUNT(o.order_id) AS order_count,
    COALESCE(SUM(o.total_amount), 0) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_spent DESC;

-- Example 4: LEFT JOIN with COALESCE to handle NULLs
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    COALESCE(o.order_date::TEXT, 'No orders') AS order_date,
    COALESCE(o.total_amount, 0) AS total_amount
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id;

-- Example 5: Multiple LEFT JOINs
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_date,
    o.total_amount,
    CASE 
        WHEN o.status IS NULL THEN 'No orders'
        ELSE o.status
    END AS order_status
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
ORDER BY c.last_name, o.order_date;

-- Example 6: LEFT JOIN employees and departments
-- Shows all employees, even those without departments
SELECT 
    e.first_name || ' ' || e.last_name AS employee_name,
    COALESCE(d.department_name, 'No Department') AS department_name,
    e.salary
FROM employees e
LEFT JOIN departments d ON e.department_id = d.department_id;

-- Example 7: LEFT JOIN with conditions in ON clause
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_date,
    o.total_amount
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id 
    AND o.status = 'completed';

-- Example 8: LEFT JOIN with conditions in WHERE clause
-- This filters out NULLs, effectively making it an INNER JOIN
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_date,
    o.total_amount
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.status = 'completed';

-- Example 9: LEFT JOIN with multiple conditions
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_date,
    o.total_amount,
    o.status
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id 
    AND o.order_date >= '2024-02-01'
    AND o.total_amount > 150;

-- Example 10: LEFT JOIN with subquery
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    recent_orders.order_count,
    recent_orders.latest_order_date
FROM customers c
LEFT JOIN (
    SELECT 
        customer_id,
        COUNT(*) AS order_count,
        MAX(order_date) AS latest_order_date
    FROM orders
    WHERE order_date >= '2024-01-01'
    GROUP BY customer_id
) recent_orders ON c.customer_id = recent_orders.customer_id;

-- Example 11: LEFT JOIN to find missing relationships
-- Find departments with no employees
SELECT 
    d.department_name,
    d.location,
    COUNT(e.employee_id) AS employee_count
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name, d.location
HAVING COUNT(e.employee_id) = 0;

-- Example 12: LEFT JOIN with ORDER BY
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_date,
    o.total_amount
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
ORDER BY 
    CASE WHEN o.order_date IS NULL THEN 1 ELSE 0 END,  -- NULLs last
    o.order_date DESC NULLS LAST;

-- Example 13: LEFT JOIN with CASE expression
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    CASE 
        WHEN o.order_id IS NULL THEN 'No Orders'
        WHEN COUNT(o.order_id) = 1 THEN '1 Order'
        ELSE COUNT(o.order_id)::TEXT || ' Orders'
    END AS order_summary
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name;

-- Example 14: LEFT JOIN vs INNER JOIN comparison
-- LEFT JOIN: Shows all customers
SELECT 
    'LEFT JOIN' AS join_type,
    COUNT(DISTINCT c.customer_id) AS customer_count,
    COUNT(o.order_id) AS order_count
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id;

-- INNER JOIN: Shows only customers with orders
SELECT 
    'INNER JOIN' AS join_type,
    COUNT(DISTINCT c.customer_id) AS customer_count,
    COUNT(o.order_id) AS order_count
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id;

-- Example 15: LEFT JOIN with date calculations
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_date,
    CASE 
        WHEN o.order_date IS NULL THEN NULL
        ELSE CURRENT_DATE - o.order_date
    END AS days_since_order
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
ORDER BY days_since_order DESC NULLS LAST;

-- Clean up
-- DROP TABLE IF EXISTS orders CASCADE;
-- DROP TABLE IF EXISTS customers CASCADE;
-- DROP TABLE IF EXISTS departments CASCADE;
-- DROP TABLE IF EXISTS employees CASCADE;

