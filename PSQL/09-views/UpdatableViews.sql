-- Updatable View Examples
-- This file demonstrates updatable views in PostgreSQL

-- Clean up
DROP VIEW IF EXISTS simple_employees;
DROP TABLE IF EXISTS employees CASCADE;

-- Setup
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    salary DECIMAL(10, 2)
);

-- Example 1: Simple updatable view
CREATE VIEW simple_employees AS
SELECT employee_id, first_name, salary FROM employees;

-- Example 2: Insert through view
INSERT INTO simple_employees (first_name, salary) VALUES ('John', 75000);

-- Example 3: Update through view
UPDATE simple_employees SET salary = 80000 WHERE employee_id = 1;

-- Example 4: Delete through view
DELETE FROM simple_employees WHERE employee_id = 1;

-- Note: Complex views require INSTEAD OF triggers (see 08-triggers)

-- Clean up
-- DROP VIEW IF EXISTS simple_employees;
-- DROP TABLE IF EXISTS employees CASCADE;

