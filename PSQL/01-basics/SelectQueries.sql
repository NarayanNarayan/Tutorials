-- SELECT Query Examples
-- This file demonstrates various SELECT statement patterns and techniques

-- Clean up
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS departments CASCADE;

-- Setup: Create sample tables
CREATE TABLE departments (
    department_id SERIAL PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL,
    location VARCHAR(100),
    budget DECIMAL(12, 2)
);

CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    hire_date DATE NOT NULL,
    salary DECIMAL(10, 2),
    department_id INTEGER REFERENCES departments(department_id),
    manager_id INTEGER REFERENCES employees(employee_id)
);

-- Insert sample data
INSERT INTO departments (department_name, location, budget) VALUES
    ('Engineering', 'New York', 500000.00),
    ('Sales', 'Los Angeles', 300000.00),
    ('Marketing', 'Chicago', 250000.00),
    ('HR', 'Boston', 150000.00);

INSERT INTO employees (first_name, last_name, email, hire_date, salary, department_id) VALUES
    ('John', 'Doe', 'john.doe@example.com', '2020-01-15', 75000.00, 1),
    ('Jane', 'Smith', 'jane.smith@example.com', '2019-03-20', 80000.00, 1),
    ('Bob', 'Johnson', 'bob.johnson@example.com', '2021-06-10', 65000.00, 2),
    ('Alice', 'Williams', 'alice.williams@example.com', '2020-11-05', 70000.00, 2),
    ('Charlie', 'Brown', 'charlie.brown@example.com', '2018-09-12', 90000.00, 1),
    ('Diana', 'Prince', 'diana.prince@example.com', '2022-02-28', 60000.00, 3),
    ('Edward', 'Norton', 'edward.norton@example.com', '2021-08-15', 72000.00, 3),
    ('Frank', 'Miller', 'frank.miller@example.com', '2019-05-20', 85000.00, 1);

-- Update manager relationships
UPDATE employees SET manager_id = 5 WHERE employee_id IN (1, 2);
UPDATE employees SET manager_id = 3 WHERE employee_id = 4;

-- Example 1: Basic SELECT - all columns
SELECT * FROM employees;

-- Example 2: SELECT specific columns
SELECT first_name, last_name, salary FROM employees;

-- Example 3: SELECT with column aliases
SELECT 
    first_name AS "First Name",
    last_name AS "Last Name",
    salary AS "Annual Salary"
FROM employees;

-- Example 4: SELECT with WHERE clause
SELECT first_name, last_name, salary
FROM employees
WHERE salary > 70000;

-- Example 5: SELECT with multiple conditions (AND, OR)
SELECT first_name, last_name, salary, department_id
FROM employees
WHERE salary > 70000 AND department_id = 1;

SELECT first_name, last_name, salary
FROM employees
WHERE salary < 65000 OR salary > 85000;

-- Example 6: SELECT with IN clause
SELECT first_name, last_name, department_id
FROM employees
WHERE department_id IN (1, 3);

-- Example 7: SELECT with BETWEEN
SELECT first_name, last_name, salary
FROM employees
WHERE salary BETWEEN 65000 AND 75000;

-- Example 8: SELECT with LIKE (pattern matching)
SELECT first_name, last_name, email
FROM employees
WHERE email LIKE '%@example.com';

SELECT first_name, last_name
FROM employees
WHERE first_name LIKE 'J%';  -- Starts with J

-- Example 9: SELECT with IS NULL / IS NOT NULL
SELECT first_name, last_name, manager_id
FROM employees
WHERE manager_id IS NULL;

-- Example 10: SELECT with ORDER BY
SELECT first_name, last_name, salary
FROM employees
ORDER BY salary DESC;

SELECT first_name, last_name, hire_date
FROM employees
ORDER BY hire_date ASC, last_name ASC;

-- Example 11: SELECT with LIMIT and OFFSET
SELECT first_name, last_name, salary
FROM employees
ORDER BY salary DESC
LIMIT 3;

SELECT first_name, last_name, salary
FROM employees
ORDER BY salary DESC
LIMIT 3 OFFSET 3;  -- Skip first 3, get next 3

-- Example 12: SELECT with DISTINCT
SELECT DISTINCT department_id
FROM employees
ORDER BY department_id;

-- Example 13: SELECT with aggregate functions
SELECT 
    COUNT(*) AS total_employees,
    AVG(salary) AS average_salary,
    MIN(salary) AS min_salary,
    MAX(salary) AS max_salary,
    SUM(salary) AS total_payroll
FROM employees;

-- Example 14: SELECT with GROUP BY
SELECT 
    department_id,
    COUNT(*) AS employee_count,
    AVG(salary) AS avg_salary
FROM employees
GROUP BY department_id;

-- Example 15: SELECT with GROUP BY and HAVING
SELECT 
    department_id,
    COUNT(*) AS employee_count,
    AVG(salary) AS avg_salary
FROM employees
GROUP BY department_id
HAVING COUNT(*) > 2;

-- Example 16: SELECT with CASE expression
SELECT 
    first_name,
    last_name,
    salary,
    CASE
        WHEN salary > 80000 THEN 'High'
        WHEN salary > 65000 THEN 'Medium'
        ELSE 'Low'
    END AS salary_category
FROM employees;

-- Example 17: SELECT with string functions
SELECT 
    first_name,
    last_name,
    UPPER(first_name) AS first_name_upper,
    LOWER(last_name) AS last_name_lower,
    CONCAT(first_name, ' ', last_name) AS full_name,
    LENGTH(email) AS email_length
FROM employees;

-- Example 18: SELECT with date functions
SELECT 
    first_name,
    last_name,
    hire_date,
    CURRENT_DATE - hire_date AS days_employed,
    EXTRACT(YEAR FROM hire_date) AS hire_year,
    EXTRACT(MONTH FROM hire_date) AS hire_month
FROM employees;

-- Example 19: SELECT with mathematical operations
SELECT 
    first_name,
    last_name,
    salary,
    salary * 0.1 AS bonus_10_percent,
    salary * 12 AS annual_salary,
    ROUND(salary / 12, 2) AS monthly_salary
FROM employees;

-- Example 20: SELECT with subquery (scalar)
SELECT 
    first_name,
    last_name,
    salary,
    (SELECT AVG(salary) FROM employees) AS company_avg_salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);

-- Clean up
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS departments CASCADE;

