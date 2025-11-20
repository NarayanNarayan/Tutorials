-- Window Function Examples
-- This file demonstrates window functions in PostgreSQL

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
    (3, 'Bob', 2, 65000),
    (4, 'Alice', 2, 70000);

INSERT INTO orders VALUES
    (1, 101, '2024-01-15', 299.99),
    (2, 101, '2024-02-20', 499.99),
    (3, 102, '2024-03-10', 199.99),
    (4, 102, '2024-04-05', 399.99);

-- Example 1: ROW_NUMBER()
SELECT 
    first_name,
    salary,
    ROW_NUMBER() OVER (ORDER BY salary DESC) AS salary_rank
FROM employees;

-- Example 2: RANK() and DENSE_RANK()
SELECT 
    first_name,
    salary,
    RANK() OVER (ORDER BY salary DESC) AS rank,
    DENSE_RANK() OVER (ORDER BY salary DESC) AS dense_rank
FROM employees;

-- Example 3: SUM() OVER() - running total
SELECT 
    customer_id,
    order_date,
    total_amount,
    SUM(total_amount) OVER (PARTITION BY customer_id ORDER BY order_date) AS running_total
FROM orders;

-- Example 4: AVG() OVER() - window average
SELECT 
    first_name,
    department_id,
    salary,
    AVG(salary) OVER (PARTITION BY department_id) AS dept_avg_salary
FROM employees;

-- Example 5: LAG() and LEAD()
SELECT 
    customer_id,
    order_date,
    total_amount,
    LAG(total_amount) OVER (PARTITION BY customer_id ORDER BY order_date) AS previous_amount,
    LEAD(total_amount) OVER (PARTITION BY customer_id ORDER BY order_date) AS next_amount
FROM orders;

-- Clean up
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS orders CASCADE;

