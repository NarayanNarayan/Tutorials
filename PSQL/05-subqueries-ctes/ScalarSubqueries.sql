-- Scalar Subquery Examples
-- This file demonstrates scalar subqueries (returning a single value)

-- Clean up
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;

-- Setup
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    department_id INTEGER,
    salary DECIMAL(10, 2)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER,
    order_date DATE,
    total_amount DECIMAL(10, 2)
);

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    price DECIMAL(10, 2),
    category VARCHAR(50)
);

-- Insert data
INSERT INTO employees VALUES
    (1, 'John', 'Doe', 1, 75000),
    (2, 'Jane', 'Smith', 1, 80000),
    (3, 'Bob', 'Johnson', 2, 65000);

INSERT INTO orders VALUES
    (1, 101, '2024-01-15', 299.99),
    (2, 102, '2024-02-20', 499.99),
    (3, 101, '2024-03-10', 199.99);

INSERT INTO products VALUES
    (1, 'Laptop', 999.99, 'Electronics'),
    (2, 'Mouse', 29.99, 'Electronics'),
    (3, 'Keyboard', 79.99, 'Electronics');

-- Example 1: Scalar subquery in SELECT
SELECT 
    first_name,
    last_name,
    salary,
    (SELECT AVG(salary) FROM employees) AS avg_salary
FROM employees;

-- Example 2: Scalar subquery in WHERE
SELECT * FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);

-- Example 3: Scalar subquery with comparison
SELECT * FROM products
WHERE price > (SELECT AVG(price) FROM products);

-- Example 4: Scalar subquery in HAVING
SELECT department_id, AVG(salary) AS dept_avg
FROM employees
GROUP BY department_id
HAVING AVG(salary) > (SELECT AVG(salary) FROM employees);

-- Example 5: Scalar subquery in ORDER BY
SELECT * FROM employees
ORDER BY salary - (SELECT AVG(salary) FROM employees) DESC;

-- Clean up
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS orders CASCADE;
-- DROP TABLE IF EXISTS products CASCADE;

