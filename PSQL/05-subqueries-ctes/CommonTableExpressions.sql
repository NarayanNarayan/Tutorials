-- Common Table Expression (CTE) Examples
-- This file demonstrates CTEs in PostgreSQL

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
    (2, 102, '2024-02-20', 499.99),
    (3, 101, '2024-03-10', 199.99);

-- Example 1: Basic CTE
WITH high_salary_employees AS (
    SELECT * FROM employees WHERE salary > 70000
)
SELECT * FROM high_salary_employees;

-- Example 2: Multiple CTEs
WITH 
    dept_avg AS (
        SELECT department_id, AVG(salary) AS avg_salary
        FROM employees
        GROUP BY department_id
    ),
    high_earners AS (
        SELECT e.*, da.avg_salary
        FROM employees e
        JOIN dept_avg da ON e.department_id = da.department_id
        WHERE e.salary > da.avg_salary
    )
SELECT * FROM high_earners;

-- Example 3: CTE in UPDATE
WITH recent_orders AS (
    SELECT order_id FROM orders 
    WHERE order_date > '2024-02-01'
)
UPDATE orders 
SET total_amount = total_amount * 1.1
WHERE order_id IN (SELECT order_id FROM recent_orders);

-- Clean up
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS orders CASCADE;

