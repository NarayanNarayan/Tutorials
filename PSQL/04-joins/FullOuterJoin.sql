-- FULL OUTER JOIN Examples
-- This file demonstrates FULL OUTER JOIN operations

-- Clean up
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS customers CASCADE;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS departments CASCADE;
DROP TABLE IF EXISTS suppliers CASCADE;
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

CREATE TABLE suppliers (
    supplier_id SERIAL PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL,
    contact_email VARCHAR(100)
);

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    supplier_id INTEGER,
    price DECIMAL(10, 2)
);

-- Insert sample data
INSERT INTO customers (first_name, last_name, email) VALUES
    ('John', 'Doe', 'john.doe@example.com'),
    ('Jane', 'Smith', 'jane.smith@example.com'),
    ('Bob', 'Johnson', 'bob.johnson@example.com'),
    ('Alice', 'Williams', 'alice.williams@example.com');  -- Customer with no orders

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
    ('HR', 'Boston'),        -- Department with no employees
    ('Finance', 'Seattle');  -- Department with no employees

INSERT INTO employees (first_name, last_name, department_id, salary) VALUES
    ('Alice', 'Johnson', 1, 75000.00),
    ('Bob', 'Smith', 1, 80000.00),
    ('Charlie', 'Brown', 2, 65000.00),
    ('Diana', 'Prince', NULL, 70000.00);  -- Employee with no department

INSERT INTO suppliers (supplier_name, contact_email) VALUES
    ('Supplier A', 'suppliera@example.com'),
    ('Supplier B', 'supplierb@example.com'),
    ('Supplier C', 'supplierc@example.com'),
    ('Supplier D', 'supplierd@example.com');  -- Supplier with no products

INSERT INTO products (product_name, supplier_id, price) VALUES
    ('Laptop', 1, 999.99),
    ('Mouse', 1, 29.99),
    ('Keyboard', 2, 79.99),
    ('Monitor', NULL, 249.99);  -- Product with no supplier

-- Example 1: Basic FULL OUTER JOIN
-- Returns all customers and all orders, matching where possible
SELECT 
    COALESCE(c.first_name || ' ' || c.last_name, 'Unknown Customer') AS customer_name,
    o.order_id,
    o.order_date,
    o.total_amount
FROM customers c
FULL OUTER JOIN orders o ON c.customer_id = o.customer_id
ORDER BY 
    CASE WHEN c.customer_id IS NULL THEN 1 ELSE 0 END,
    c.last_name,
    o.order_date;

-- Example 2: FULL OUTER JOIN to find all mismatches
-- Customers without orders AND orders without customers
SELECT 
    CASE 
        WHEN c.customer_id IS NULL THEN 'Orphaned Order'
        WHEN o.order_id IS NULL THEN 'Customer with No Orders'
        ELSE 'Matched'
    END AS record_type,
    COALESCE(c.first_name || ' ' || c.last_name, 'N/A') AS customer_name,
    COALESCE(o.order_id::TEXT, 'N/A') AS order_id,
    o.order_date
FROM customers c
FULL OUTER JOIN orders o ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL OR o.order_id IS NULL;

-- Example 3: FULL OUTER JOIN with departments and employees
-- Shows all departments and all employees
SELECT 
    COALESCE(d.department_name, 'No Department') AS department_name,
    COALESCE(e.first_name || ' ' || e.last_name, 'No Employee') AS employee_name,
    e.salary
FROM departments d
FULL OUTER JOIN employees e ON d.department_id = e.department_id
ORDER BY 
    CASE WHEN d.department_id IS NULL THEN 1 ELSE 0 END,
    d.department_name,
    e.last_name;

-- Example 4: FULL OUTER JOIN with aggregate functions
SELECT 
    COALESCE(d.department_name, 'Unassigned Employees') AS department_name,
    COUNT(e.employee_id) AS employee_count,
    COALESCE(AVG(e.salary), 0) AS avg_salary
FROM departments d
FULL OUTER JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
ORDER BY employee_count DESC;

-- Example 5: FULL OUTER JOIN with COALESCE
SELECT 
    COALESCE(c.first_name || ' ' || c.last_name, 'Orphaned Order') AS customer_or_order,
    COALESCE(o.order_date::TEXT, 'No Orders') AS order_info,
    COALESCE(o.total_amount, 0) AS amount
FROM customers c
FULL OUTER JOIN orders o ON c.customer_id = o.customer_id;

-- Example 6: FULL OUTER JOIN with suppliers and products
SELECT 
    COALESCE(s.supplier_name, 'No Supplier') AS supplier_name,
    COALESCE(p.product_name, 'No Products') AS product_name,
    p.price
FROM suppliers s
FULL OUTER JOIN products p ON s.supplier_id = p.supplier_id
ORDER BY 
    CASE WHEN s.supplier_id IS NULL THEN 1 ELSE 0 END,
    s.supplier_name,
    p.product_name;

-- Example 7: FULL OUTER JOIN to find all gaps
-- Suppliers with no products AND products with no suppliers
SELECT 
    CASE 
        WHEN s.supplier_id IS NULL THEN 'Product without Supplier'
        WHEN p.product_id IS NULL THEN 'Supplier without Products'
        ELSE 'Matched'
    END AS relationship_status,
    COALESCE(s.supplier_name, 'N/A') AS supplier_name,
    COALESCE(p.product_name, 'N/A') AS product_name
FROM suppliers s
FULL OUTER JOIN products p ON s.supplier_id = p.supplier_id
WHERE s.supplier_id IS NULL OR p.product_id IS NULL;

-- Example 8: FULL OUTER JOIN with WHERE clause
-- Filtering after the join
SELECT 
    c.first_name || ' ' || c.last_name AS customer_name,
    o.order_date,
    o.total_amount
FROM customers c
FULL OUTER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_date >= '2024-02-01' OR o.order_date IS NULL;

-- Example 9: FULL OUTER JOIN with multiple conditions
SELECT 
    COALESCE(d.department_name, 'No Department') AS department_name,
    COALESCE(e.first_name || ' ' || e.last_name, 'No Employee') AS employee_name,
    e.salary
FROM departments d
FULL OUTER JOIN employees e ON d.department_id = e.department_id 
    AND e.salary > 70000;

-- Example 10: FULL OUTER JOIN comparison with other joins
-- FULL OUTER JOIN: All records from both tables
SELECT 
    'FULL OUTER JOIN' AS join_type,
    COUNT(DISTINCT c.customer_id) AS customer_count,
    COUNT(DISTINCT o.order_id) AS order_count
FROM customers c
FULL OUTER JOIN orders o ON c.customer_id = o.customer_id;

-- LEFT JOIN: All customers, matching orders
SELECT 
    'LEFT JOIN' AS join_type,
    COUNT(DISTINCT c.customer_id) AS customer_count,
    COUNT(DISTINCT o.order_id) AS order_count
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id;

-- RIGHT JOIN: All orders, matching customers
SELECT 
    'RIGHT JOIN' AS join_type,
    COUNT(DISTINCT c.customer_id) AS customer_count,
    COUNT(DISTINCT o.order_id) AS order_count
FROM customers c
RIGHT JOIN orders o ON c.customer_id = o.customer_id;

-- INNER JOIN: Only matching records
SELECT 
    'INNER JOIN' AS join_type,
    COUNT(DISTINCT c.customer_id) AS customer_count,
    COUNT(DISTINCT o.order_id) AS order_count
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id;

-- Example 11: FULL OUTER JOIN with CASE expression
SELECT 
    CASE 
        WHEN c.customer_id IS NOT NULL AND o.order_id IS NOT NULL THEN 'Customer with Orders'
        WHEN c.customer_id IS NOT NULL THEN 'Customer without Orders'
        WHEN o.order_id IS NOT NULL THEN 'Orphaned Order'
        ELSE 'No Match'
    END AS record_category,
    COALESCE(c.first_name || ' ' || c.last_name, 'N/A') AS customer_name,
    COALESCE(o.order_id::TEXT, 'N/A') AS order_id
FROM customers c
FULL OUTER JOIN orders o ON c.customer_id = o.customer_id;

-- Example 12: FULL OUTER JOIN with subquery
SELECT 
    COALESCE(d.department_name, 'Unassigned') AS department_name,
    emp_stats.employee_count,
    emp_stats.avg_salary
FROM departments d
FULL OUTER JOIN (
    SELECT 
        department_id,
        COUNT(*) AS employee_count,
        AVG(salary) AS avg_salary
    FROM employees
    GROUP BY department_id
) emp_stats ON d.department_id = emp_stats.department_id;

-- Example 13: FULL OUTER JOIN with ORDER BY and NULL handling
SELECT 
    COALESCE(c.first_name || ' ' || c.last_name, 'Orphaned Order') AS name_or_order,
    o.order_date,
    o.total_amount
FROM customers c
FULL OUTER JOIN orders o ON c.customer_id = o.customer_id
ORDER BY 
    CASE WHEN c.customer_id IS NULL THEN 1 ELSE 0 END,  -- Orphaned orders first
    c.last_name NULLS LAST,
    o.order_date NULLS LAST;

-- Example 14: Use case for FULL OUTER JOIN
-- Useful when you need to see:
-- 1. All records from both tables
-- 2. Identify missing relationships in both directions
-- 3. Data reconciliation between two tables

-- Example 15: FULL OUTER JOIN for data reconciliation
SELECT 
    'Customers without Orders' AS issue_type,
    COUNT(*) AS count
FROM customers c
FULL OUTER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL

UNION ALL

SELECT 
    'Orders without Customers' AS issue_type,
    COUNT(*) AS count
FROM customers c
FULL OUTER JOIN orders o ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL;

-- Clean up
-- DROP TABLE IF EXISTS orders CASCADE;
-- DROP TABLE IF EXISTS customers CASCADE;
-- DROP TABLE IF EXISTS departments CASCADE;
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS suppliers CASCADE;
-- DROP TABLE IF EXISTS products CASCADE;

