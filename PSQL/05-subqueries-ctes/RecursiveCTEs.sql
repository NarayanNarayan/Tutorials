-- Recursive CTE Examples
-- This file demonstrates recursive Common Table Expressions

-- Clean up
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS categories CASCADE;

-- Setup
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    manager_id INTEGER REFERENCES employees(employee_id)
);

CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100),
    parent_category_id INTEGER REFERENCES categories(category_id)
);

-- Insert data
INSERT INTO employees VALUES
    (1, 'CEO', NULL),
    (2, 'VP', 1),
    (3, 'Manager', 2),
    (4, 'Employee', 3);

INSERT INTO categories VALUES
    (1, 'Electronics', NULL),
    (2, 'Computers', 1),
    (3, 'Laptops', 2);

-- Example 1: Recursive CTE for hierarchy
WITH RECURSIVE employee_hierarchy AS (
    -- Base case
    SELECT employee_id, first_name, manager_id, 1 AS level
    FROM employees
    WHERE manager_id IS NULL
    
    UNION ALL
    
    -- Recursive case
    SELECT e.employee_id, e.first_name, e.manager_id, eh.level + 1
    FROM employees e
    JOIN employee_hierarchy eh ON e.manager_id = eh.employee_id
)
SELECT * FROM employee_hierarchy;

-- Example 2: Recursive CTE for category tree
WITH RECURSIVE category_tree AS (
    SELECT category_id, category_name, parent_category_id, 1 AS depth
    FROM categories
    WHERE parent_category_id IS NULL
    
    UNION ALL
    
    SELECT c.category_id, c.category_name, c.parent_category_id, ct.depth + 1
    FROM categories c
    JOIN category_tree ct ON c.parent_category_id = ct.category_id
)
SELECT * FROM category_tree ORDER BY depth, category_name;

-- Clean up
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS categories CASCADE;

