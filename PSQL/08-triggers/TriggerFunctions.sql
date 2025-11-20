-- Trigger Function Examples
-- This file demonstrates trigger functions in PostgreSQL

-- Clean up
DROP TRIGGER IF EXISTS update_timestamp ON employees;
DROP FUNCTION IF EXISTS update_updated_at();
DROP TABLE IF EXISTS employees CASCADE;

-- Setup
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    updated_at TIMESTAMP
);

-- Trigger function to update timestamp
CREATE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger
CREATE TRIGGER update_timestamp
BEFORE UPDATE ON employees
FOR EACH ROW
EXECUTE FUNCTION update_updated_at();

-- Test
INSERT INTO employees (first_name) VALUES ('John');
UPDATE employees SET first_name = 'Jane' WHERE employee_id = 1;

-- Clean up
-- DROP TRIGGER IF EXISTS update_timestamp ON employees;
-- DROP FUNCTION IF EXISTS update_updated_at();
-- DROP TABLE IF EXISTS employees CASCADE;

