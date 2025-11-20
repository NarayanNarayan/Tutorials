-- Stored Procedure Examples
-- This file demonstrates stored procedures in PostgreSQL

-- Clean up
DROP PROCEDURE IF EXISTS update_salary(INTEGER, DECIMAL);
DROP TABLE IF EXISTS employees CASCADE;

-- Setup
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    salary DECIMAL(10, 2)
);

INSERT INTO employees VALUES
    (1, 'John', 75000),
    (2, 'Jane', 80000);

-- Example 1: Basic stored procedure
CREATE PROCEDURE update_salary(emp_id INTEGER, new_salary DECIMAL)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE employees 
    SET salary = new_salary 
    WHERE employee_id = emp_id;
    
    COMMIT;
END;
$$;

-- Usage
CALL update_salary(1, 80000);

-- Example 2: Procedure with transaction control
CREATE PROCEDURE transfer_salary(
    from_emp INTEGER,
    to_emp INTEGER,
    amount DECIMAL
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE employees SET salary = salary - amount WHERE employee_id = from_emp;
    UPDATE employees SET salary = salary + amount WHERE employee_id = to_emp;
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
$$;

-- Clean up
-- DROP PROCEDURE IF EXISTS update_salary(INTEGER, DECIMAL);
-- DROP PROCEDURE IF EXISTS transfer_salary(INTEGER, INTEGER, DECIMAL);
-- DROP TABLE IF EXISTS employees CASCADE;

