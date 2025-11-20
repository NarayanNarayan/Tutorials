-- Aggregate Function Examples
-- This file demonstrates aggregate functions in PostgreSQL

-- Clean up
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS orders CASCADE;

-- Setup
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    department_id INTEGER,
    salary DECIMAL(10, 2)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER,
    total_amount DECIMAL(10, 2)
);

-- Insert data
INSERT INTO employees VALUES
    (1, 1, 75000),
    (2, 1, 80000),
    (3, 2, 65000);

INSERT INTO orders VALUES
    (1, 101, 299.99),
    (2, 101, 499.99),
    (3, 102, 199.99);

-- Example 1: COUNT
SELECT COUNT(*) FROM employees;
SELECT COUNT(department_id) FROM employees;

-- Example 2: SUM
SELECT SUM(salary) AS total_payroll FROM employees;
SELECT SUM(total_amount) AS total_sales FROM orders;

-- Example 3: AVG
SELECT AVG(salary) AS avg_salary FROM employees;

-- Example 4: MAX and MIN
SELECT MAX(salary) AS max_salary, MIN(salary) AS min_salary FROM employees;

-- Example 5: GROUP BY with aggregates
SELECT 
    department_id,
    COUNT(*) AS emp_count,
    AVG(salary) AS avg_salary,
    SUM(salary) AS total_salary
FROM employees
GROUP BY department_id;

-- Clean up
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS orders CASCADE;

