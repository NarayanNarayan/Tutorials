-- Composite Type Examples
-- This file demonstrates composite types in PostgreSQL

-- Clean up
DROP TABLE IF EXISTS employees CASCADE;
DROP TYPE IF EXISTS address_type CASCADE;

-- Setup: Create composite type
CREATE TYPE address_type AS (
    street VARCHAR(100),
    city VARCHAR(50),
    zip_code VARCHAR(10)
);

CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    address address_type
);

-- Insert data
INSERT INTO employees VALUES
    (1, 'John', ROW('123 Main St', 'New York', '10001')::address_type),
    (2, 'Jane', ROW('456 Oak Ave', 'Los Angeles', '90001')::address_type);

-- Example 1: Query composite type
SELECT employee_id, first_name, address FROM employees;

-- Example 2: Access composite fields
SELECT 
    first_name,
    (address).street,
    (address).city,
    (address).zip_code
FROM employees;

-- Example 3: Composite type in WHERE
SELECT * FROM employees 
WHERE (address).city = 'New York';

-- Clean up
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TYPE IF EXISTS address_type CASCADE;

