-- View Security Examples
-- This file demonstrates security aspects of views

-- Clean up
DROP VIEW IF EXISTS employee_public;
DROP TABLE IF EXISTS employees CASCADE;

-- Setup
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    salary DECIMAL(10, 2),
    ssn VARCHAR(20)
);

-- Example 1: View to hide sensitive columns
CREATE VIEW employee_public AS
SELECT employee_id, first_name FROM employees;

-- Example 2: Grant access to view (not table)
-- GRANT SELECT ON employee_public TO public_user;
-- REVOKE SELECT ON employees FROM public_user;

-- Example 3: View with row-level security
CREATE VIEW employee_restricted AS
SELECT * FROM employees WHERE salary < 100000;

-- Clean up
-- DROP VIEW IF EXISTS employee_public;
-- DROP VIEW IF EXISTS employee_restricted;
-- DROP TABLE IF EXISTS employees CASCADE;

