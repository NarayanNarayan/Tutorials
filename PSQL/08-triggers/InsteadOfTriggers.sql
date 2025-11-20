-- Instead Of Trigger Examples
-- This file demonstrates INSTEAD OF triggers (for views)

-- Clean up
DROP TRIGGER IF EXISTS instead_of_insert_view ON employee_view;
DROP FUNCTION IF EXISTS insert_employee_view();
DROP VIEW IF EXISTS employee_view;
DROP TABLE IF EXISTS employees CASCADE;

-- Setup
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    department_id INTEGER
);

CREATE VIEW employee_view AS
SELECT employee_id, first_name, department_id FROM employees;

-- Create trigger function
CREATE FUNCTION insert_employee_view()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO employees (first_name, department_id)
    VALUES (NEW.first_name, NEW.department_id);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create INSTEAD OF trigger
CREATE TRIGGER instead_of_insert_view
INSTEAD OF INSERT ON employee_view
FOR EACH ROW
EXECUTE FUNCTION insert_employee_view();

-- Test
INSERT INTO employee_view (first_name, department_id) VALUES ('John', 1);

-- Clean up
-- DROP TRIGGER IF EXISTS instead_of_insert_view ON employee_view;
-- DROP FUNCTION IF EXISTS insert_employee_view();
-- DROP VIEW IF EXISTS employee_view;
-- DROP TABLE IF EXISTS employees CASCADE;

