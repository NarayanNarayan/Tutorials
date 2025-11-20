-- RIGHT JOIN Examples
-- This file demonstrates RIGHT JOIN (RIGHT OUTER JOIN) operations

-- Clean up
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS customers CASCADE;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS departments CASCADE;
DROP TABLE IF EXISTS products CASCADE;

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

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category_id INTEGER,
    price DECIMAL(10, 2)
);

CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL
);

-- Insert sample data
INSERT INTO customers (first_name, last_name, email) VALUES
    ('John', 'Doe', 'john.doe@example.com'),
    ('Jane', 'Smith', 'jane.smith@example.com'),
    ('Bob', 'Johnson', 'bob.johnson@example.com');

INSERT INTO orders (customer_id, order_date, total_amount, status) VALUES
    (1, '2024-01-15', 299.99, 'completed'),
    (1, '2024-02-20', 149.99, 'pending'),
    (2, '2024-01-18', 499.99, 'completed'),
    (NULL, '2024-02-10', 199.99, 'processing'),  -- Orphaned order
    (NULL, '2024-03-01', 89.99, 'completed');    -- Orphaned order

INSERT INTO departments (department_name, location) VALUES
    ('Engineering', 'New York'),
    ('Sales', 'Los Angeles'),
    ('Marketing', 'Chicago'),
    ('HR', 'Boston'),
    ('Finance', 'Seattle');  -- Department with no employees

INSERT INTO employees (first_name, last_name, department_id, salary) VALUES
    ('Alice', 'Johnson', 1, 75000.00),
    ('Bob', 'Smith', 1, 80000.00),
    ('Charlie', 'Brown', 2, 65000.00),
    ('Diana', 'Prince', 2, 70000.00);

INSERT INTO categories (category_name) VALUES
    ('Electronics'),
    ('Clothing'),
    ('Books'),
    ('Food'),
    ('Furniture');  -- Category with no products

INSERT INTO products (product_name, category_id, price) VALUES
    ('Laptop', 1, 999.99),
    ('Mouse', 1, 29.99),
    ('T-Shirt', 2, 19.99),
    ('Novel', 3, 14.99);

-- Example 1: Basic RIGHT JOIN
-- Returns all orders, even if customer is NULL
SELECT 
    o.order_id,
    o.order_date,
    o.total_amount,
    c.first_name || ' ' || c.last_name AS customer_name
FROM customers c
RIGHT JOIN orders o ON c.customer_id = o.customer_id;

-- Example 2: RIGHT JOIN to find orphaned records
-- Find orders without customers
SELECT 
    o.order_id,
    o.order_date,
    o.total_amount,
    o.status
FROM customers c
RIGHT JOIN orders o ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL;

-- Example 3: RIGHT JOIN with departments and employees
-- Shows all departments, even those with no employees
SELECT 
    d.department_name,
    d.location,
    e.first_name || ' ' || e.last_name AS employee_name,
    e.salary
FROM employees e
RIGHT JOIN departments d ON e.department_id = d.department_id
ORDER BY d.department_name, e.last_name;

-- Example 4: RIGHT JOIN with aggregate functions
SELECT 
    d.department_name,
    COUNT(e.employee_id) AS employee_count,
    COALESCE(AVG(e.salary), 0) AS avg_salary
FROM employees e
RIGHT JOIN departments d ON e.department_id = d.department_id
GROUP BY d.department_id, d.department_name
ORDER BY employee_count DESC;

-- Example 5: RIGHT JOIN with COALESCE
SELECT 
    o.order_id,
    o.order_date,
    o.total_amount,
    COALESCE(c.first_name || ' ' || c.last_name, 'Unknown Customer') AS customer_name
FROM customers c
RIGHT JOIN orders o ON c.customer_id = o.customer_id;

-- Example 6: RIGHT JOIN with categories and products
-- Shows all categories, even those with no products
SELECT 
    cat.category_name,
    p.product_name,
    p.price
FROM products p
RIGHT JOIN categories cat ON p.category_id = cat.category_id
ORDER BY cat.category_name, p.product_name;

-- Example 7: RIGHT JOIN to find empty categories
SELECT 
    cat.category_name
FROM products p
RIGHT JOIN categories cat ON p.category_id = cat.category_id
WHERE p.product_id IS NULL;

-- Example 8: RIGHT JOIN with conditions in ON clause
SELECT 
    o.order_id,
    o.order_date,
    o.total_amount,
    c.first_name || ' ' || c.last_name AS customer_name
FROM customers c
RIGHT JOIN orders o ON c.customer_id = o.customer_id 
    AND o.status = 'completed';

-- Example 9: RIGHT JOIN with WHERE clause
-- This filters out NULLs, effectively making it an INNER JOIN
SELECT 
    o.order_id,
    o.order_date,
    c.first_name || ' ' || c.last_name AS customer_name
FROM customers c
RIGHT JOIN orders o ON c.customer_id = o.customer_id
WHERE c.customer_id IS NOT NULL;

-- Example 10: Multiple RIGHT JOINs
SELECT 
    d.department_name,
    e.first_name || ' ' || e.last_name AS employee_name,
    e.salary
FROM employees e
RIGHT JOIN departments d ON e.department_id = d.department_id
ORDER BY d.department_name;

-- Example 11: RIGHT JOIN vs LEFT JOIN
-- RIGHT JOIN: All orders, matching customers
SELECT 
    'RIGHT JOIN' AS join_type,
    COUNT(o.order_id) AS order_count,
    COUNT(c.customer_id) AS customer_count
FROM customers c
RIGHT JOIN orders o ON c.customer_id = o.customer_id;

-- LEFT JOIN: All customers, matching orders (equivalent if reversed)
SELECT 
    'LEFT JOIN (reversed)' AS join_type,
    COUNT(o.order_id) AS order_count,
    COUNT(c.customer_id) AS customer_count
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id;

-- Example 12: RIGHT JOIN with subquery
SELECT 
    d.department_name,
    emp_stats.employee_count,
    emp_stats.avg_salary
FROM (
    SELECT 
        department_id,
        COUNT(*) AS employee_count,
        AVG(salary) AS avg_salary
    FROM employees
    GROUP BY department_id
) emp_stats
RIGHT JOIN departments d ON emp_stats.department_id = d.department_id;

-- Example 13: RIGHT JOIN with CASE expression
SELECT 
    d.department_name,
    CASE 
        WHEN COUNT(e.employee_id) = 0 THEN 'No Employees'
        WHEN COUNT(e.employee_id) = 1 THEN '1 Employee'
        ELSE COUNT(e.employee_id)::TEXT || ' Employees'
    END AS employee_summary
FROM employees e
RIGHT JOIN departments d ON e.department_id = d.department_id
GROUP BY d.department_id, d.department_name;

-- Example 14: RIGHT JOIN with ORDER BY
SELECT 
    cat.category_name,
    p.product_name,
    p.price
FROM products p
RIGHT JOIN categories cat ON p.category_id = cat.category_id
ORDER BY 
    cat.category_name,
    CASE WHEN p.product_name IS NULL THEN 1 ELSE 0 END,
    p.product_name;

-- Example 15: Note on RIGHT JOIN usage
-- RIGHT JOIN is less commonly used than LEFT JOIN
-- You can achieve the same result by reversing table order and using LEFT JOIN
-- Most developers prefer LEFT JOIN for readability

-- Equivalent queries:
-- RIGHT JOIN:
SELECT 
    o.order_id,
    c.first_name
FROM customers c
RIGHT JOIN orders o ON c.customer_id = o.customer_id;

-- LEFT JOIN (equivalent):
SELECT 
    o.order_id,
    c.first_name
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id;

-- Clean up
-- DROP TABLE IF EXISTS orders CASCADE;
-- DROP TABLE IF EXISTS customers CASCADE;
-- DROP TABLE IF EXISTS departments CASCADE;
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS products CASCADE;
-- DROP TABLE IF EXISTS categories CASCADE;

