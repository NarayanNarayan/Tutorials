-- Before Trigger Examples
-- This file demonstrates BEFORE triggers in PostgreSQL

-- Clean up
DROP TRIGGER IF EXISTS before_insert_employee ON employees;
DROP FUNCTION IF EXISTS validate_employee();
DROP TABLE IF EXISTS employees CASCADE;

-- Setup
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    email VARCHAR(100),
    salary DECIMAL(10, 2),
    created_at TIMESTAMP
);

-- Create trigger function
CREATE FUNCTION validate_employee()
RETURNS TRIGGER AS $$
BEGIN
    -- Set created_at if not provided
    IF NEW.created_at IS NULL THEN
        NEW.created_at := CURRENT_TIMESTAMP;
    END IF;
    
    -- Validate salary
    IF NEW.salary < 0 THEN
        RAISE EXCEPTION 'Salary cannot be negative';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create BEFORE trigger
CREATE TRIGGER before_insert_employee
BEFORE INSERT ON employees
FOR EACH ROW
EXECUTE FUNCTION validate_employee();

-- Test
INSERT INTO employees (first_name, email, salary) VALUES
    ('John', 'john@example.com', 75000);

-- Clean up
-- DROP TRIGGER IF EXISTS before_insert_employee ON employees;
-- DROP FUNCTION IF EXISTS validate_employee();
-- DROP TABLE IF EXISTS employees CASCADE;

