-- Query Optimization Examples
-- This file demonstrates query optimization techniques

-- Example 1: Use indexes
CREATE INDEX idx_employees_department ON employees(department_id);
SELECT * FROM employees WHERE department_id = 1;  -- Uses index

-- Example 2: Avoid SELECT *
SELECT employee_id, first_name FROM employees;  -- Better than SELECT *

-- Example 3: Use LIMIT when appropriate
SELECT * FROM employees ORDER BY salary DESC LIMIT 10;

-- Example 4: Use appropriate JOIN types
-- Use INNER JOIN when you only need matches
SELECT * FROM employees e
INNER JOIN departments d ON e.department_id = d.department_id;

-- Example 5: Filter early
SELECT * FROM employees 
WHERE department_id = 1 AND salary > 50000;  -- Filter before joining

