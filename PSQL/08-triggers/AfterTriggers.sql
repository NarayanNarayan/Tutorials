-- After Trigger Examples
-- This file demonstrates AFTER triggers in PostgreSQL

-- Clean up
DROP TRIGGER IF EXISTS after_update_employee ON employees;
DROP FUNCTION IF EXISTS log_employee_changes();
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS employee_audit CASCADE;

-- Setup
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    salary DECIMAL(10, 2)
);

CREATE TABLE employee_audit (
    audit_id SERIAL PRIMARY KEY,
    employee_id INTEGER,
    old_salary DECIMAL(10, 2),
    new_salary DECIMAL(10, 2),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create trigger function
CREATE FUNCTION log_employee_changes()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.salary != NEW.salary THEN
        INSERT INTO employee_audit (employee_id, old_salary, new_salary)
        VALUES (NEW.employee_id, OLD.salary, NEW.salary);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create AFTER trigger
CREATE TRIGGER after_update_employee
AFTER UPDATE ON employees
FOR EACH ROW
EXECUTE FUNCTION log_employee_changes();

-- Test
INSERT INTO employees VALUES (1, 'John', 75000);
UPDATE employees SET salary = 80000 WHERE employee_id = 1;

-- Clean up
-- DROP TRIGGER IF EXISTS after_update_employee ON employees;
-- DROP FUNCTION IF EXISTS log_employee_changes();
-- DROP TABLE IF EXISTS employee_audit CASCADE;
-- DROP TABLE IF EXISTS employees CASCADE;

