-- Simple View Examples
-- This file demonstrates basic views in PostgreSQL

-- Clean up
DROP VIEW IF EXISTS employee_summary;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS departments CASCADE;

-- Setup
CREATE TABLE departments (
    department_id SERIAL PRIMARY KEY,
    department_name VARCHAR(100)
);

CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    department_id INTEGER REFERENCES departments(department_id),
    salary DECIMAL(10, 2)
);

INSERT INTO departments VALUES (1, 'Engineering'), (2, 'Sales');
INSERT INTO employees VALUES (1, 'John', 1, 75000), (2, 'Jane', 1, 80000);

-- Example 1: Create simple view
CREATE VIEW employee_summary AS
SELECT 
    e.first_name,
    d.department_name,
    e.salary
FROM employees e
JOIN departments d ON e.department_id = d.department_id;

-- Example 2: Query view
SELECT * FROM employee_summary;

-- Example 3: Drop view
-- DROP VIEW employee_summary;

-- Clean up
-- DROP VIEW IF EXISTS employee_summary;
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS departments CASCADE;

