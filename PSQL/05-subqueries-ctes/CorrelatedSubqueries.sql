-- Correlated Subquery Examples
-- This file demonstrates correlated subqueries

-- Clean up
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS orders CASCADE;

-- Setup
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    department_id INTEGER,
    salary DECIMAL(10, 2)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER,
    order_date DATE,
    total_amount DECIMAL(10, 2)
);

-- Insert data
INSERT INTO employees VALUES
    (1, 'John', 1, 75000),
    (2, 'Jane', 1, 80000),
    (3, 'Bob', 2, 65000);

INSERT INTO orders VALUES
    (1, 101, '2024-01-15', 299.99),
    (2, 101, '2024-02-20', 499.99),
    (3, 102, '2024-03-10', 199.99);

-- Example 1: Correlated subquery in SELECT
SELECT 
    e.first_name,
    e.salary,
    (SELECT AVG(salary) FROM employees e2 
     WHERE e2.department_id = e.department_id) AS dept_avg_salary
FROM employees e;

-- Example 2: Correlated subquery in WHERE
SELECT * FROM employees e1
WHERE salary > (
    SELECT AVG(salary) FROM employees e2 
    WHERE e2.department_id = e1.department_id
);

-- Example 3: Correlated subquery for row comparison
SELECT * FROM orders o1
WHERE total_amount = (
    SELECT MAX(total_amount) FROM orders o2 
    WHERE o2.customer_id = o1.customer_id
);

-- Clean up
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS orders CASCADE;

