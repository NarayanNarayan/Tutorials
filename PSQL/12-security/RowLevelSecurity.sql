-- Row-Level Security Examples
-- This file demonstrates row-level security

-- Clean up
DROP POLICY IF EXISTS employee_policy ON employees;
DROP TABLE IF EXISTS employees CASCADE;

-- Setup
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    department_id INTEGER,
    user_id INTEGER
);

-- Example 1: Enable RLS
ALTER TABLE employees ENABLE ROW LEVEL SECURITY;

-- Example 2: Create policy
CREATE POLICY employee_policy ON employees
    FOR SELECT
    USING (user_id = current_setting('app.user_id')::INTEGER);

-- Example 3: Policy for INSERT
CREATE POLICY employee_insert_policy ON employees
    FOR INSERT
    WITH CHECK (user_id = current_setting('app.user_id')::INTEGER);

-- Example 4: Policy for UPDATE
CREATE POLICY employee_update_policy ON employees
    FOR UPDATE
    USING (user_id = current_setting('app.user_id')::INTEGER);

-- Example 5: Drop policy
-- DROP POLICY employee_policy ON employees;

-- Clean up
-- DROP POLICY IF EXISTS employee_policy ON employees;
-- DROP TABLE IF EXISTS employees CASCADE;

