-- Self Join Examples
-- This file demonstrates self-join patterns (joining a table to itself)

-- Clean up
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS organizational_units CASCADE;

-- Setup: Create sample tables
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    manager_id INTEGER REFERENCES employees(employee_id),
    department VARCHAR(50),
    salary DECIMAL(10, 2)
);

CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL,
    parent_category_id INTEGER REFERENCES categories(category_id)
);

CREATE TABLE organizational_units (
    unit_id SERIAL PRIMARY KEY,
    unit_name VARCHAR(100) NOT NULL,
    parent_unit_id INTEGER REFERENCES organizational_units(unit_id),
    level INTEGER
);

-- Insert sample data
INSERT INTO employees (first_name, last_name, manager_id, department, salary) VALUES
    (1, 'CEO', 'Boss', NULL, 'Executive', 200000.00),           -- Top level
    (2, 'VP', 'Engineering', 1, 'Engineering', 150000.00),     -- Reports to CEO
    (3, 'VP', 'Sales', 1, 'Sales', 140000.00),                  -- Reports to CEO
    (4, 'Manager', 'One', 2, 'Engineering', 100000.00),       -- Reports to VP Eng
    (5, 'Manager', 'Two', 2, 'Engineering', 95000.00),          -- Reports to VP Eng
    (6, 'Manager', 'Three', 3, 'Sales', 90000.00),              -- Reports to VP Sales
    (7, 'Developer', 'One', 4, 'Engineering', 75000.00),       -- Reports to Manager One
    (8, 'Developer', 'Two', 4, 'Engineering', 80000.00),       -- Reports to Manager One
    (9, 'Sales', 'Rep', 6, 'Sales', 60000.00);                  -- Reports to Manager Three

-- Fix the employee IDs (they were inserted incorrectly)
DELETE FROM employees;
INSERT INTO employees (first_name, last_name, manager_id, department, salary) VALUES
    ('CEO', 'Boss', NULL, 'Executive', 200000.00),
    ('VP', 'Engineering', 1, 'Engineering', 150000.00),
    ('VP', 'Sales', 1, 'Sales', 140000.00),
    ('Manager', 'One', 2, 'Engineering', 100000.00),
    ('Manager', 'Two', 2, 'Engineering', 95000.00),
    ('Manager', 'Three', 3, 'Sales', 90000.00),
    ('Developer', 'One', 4, 'Engineering', 75000.00),
    ('Developer', 'Two', 4, 'Engineering', 80000.00),
    ('Sales', 'Rep', 6, 'Sales', 60000.00);

INSERT INTO categories (category_name, parent_category_id) VALUES
    ('Electronics', NULL),                    -- Top level
    ('Computers', 1),                         -- Child of Electronics
    ('Laptops', 2),                           -- Child of Computers
    ('Desktops', 2),                          -- Child of Computers
    ('Phones', 1),                            -- Child of Electronics
    ('Clothing', NULL),                       -- Top level
    ('Men''s Clothing', 6),                    -- Child of Clothing
    ('Women''s Clothing', 6);                 -- Child of Clothing

INSERT INTO organizational_units (unit_name, parent_unit_id, level) VALUES
    ('Company', NULL, 1),
    ('Division A', 1, 2),
    ('Division B', 1, 2),
    ('Department A1', 2, 3),
    ('Department A2', 2, 3),
    ('Department B1', 3, 3),
    ('Team A1-1', 4, 4),
    ('Team A1-2', 4, 4);

-- Example 1: Basic self-join to find managers
SELECT 
    e.first_name || ' ' || e.last_name AS employee_name,
    e.department,
    m.first_name || ' ' || m.last_name AS manager_name
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.employee_id
ORDER BY e.employee_id;

-- Example 2: Self-join to find employees and their managers
SELECT 
    e.employee_id,
    e.first_name || ' ' || e.last_name AS employee_name,
    e.salary AS employee_salary,
    m.employee_id AS manager_id,
    m.first_name || ' ' || m.last_name AS manager_name,
    m.salary AS manager_salary
FROM employees e
INNER JOIN employees m ON e.manager_id = m.employee_id;

-- Example 3: Self-join to find employees without managers (top level)
SELECT 
    e.first_name || ' ' || e.last_name AS employee_name,
    e.department,
    e.salary
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.employee_id
WHERE m.employee_id IS NULL;

-- Example 4: Self-join to find direct reports
SELECT 
    m.first_name || ' ' || m.last_name AS manager_name,
    COUNT(e.employee_id) AS direct_reports_count
FROM employees m
LEFT JOIN employees e ON m.employee_id = e.manager_id
GROUP BY m.employee_id, m.first_name, m.last_name
ORDER BY direct_reports_count DESC;

-- Example 5: Self-join for hierarchical categories
SELECT 
    parent.category_name AS parent_category,
    child.category_name AS child_category
FROM categories parent
INNER JOIN categories child ON parent.category_id = child.parent_category_id
ORDER BY parent.category_name, child.category_name;

-- Example 6: Self-join to find top-level categories
SELECT 
    c.category_name,
    c.category_id
FROM categories c
LEFT JOIN categories parent ON c.parent_category_id = parent.category_id
WHERE parent.category_id IS NULL;

-- Example 7: Self-join to find all subcategories
SELECT 
    parent.category_name AS parent_category,
    child.category_name AS subcategory
FROM categories parent
LEFT JOIN categories child ON parent.category_id = child.parent_category_id
WHERE child.category_id IS NOT NULL;

-- Example 8: Self-join for organizational hierarchy
SELECT 
    parent.unit_name AS parent_unit,
    child.unit_name AS child_unit,
    child.level
FROM organizational_units parent
INNER JOIN organizational_units child ON parent.unit_id = child.parent_unit_id
ORDER BY parent.unit_name, child.level, child.unit_name;

-- Example 9: Self-join to compare employees with their managers
SELECT 
    e.first_name || ' ' || e.last_name AS employee_name,
    e.salary AS employee_salary,
    m.first_name || ' ' || m.last_name AS manager_name,
    m.salary AS manager_salary,
    (m.salary - e.salary) AS salary_difference
FROM employees e
INNER JOIN employees m ON e.manager_id = m.employee_id
WHERE m.salary > e.salary
ORDER BY salary_difference DESC;

-- Example 10: Self-join to find employees at same level (same manager)
SELECT 
    e1.first_name || ' ' || e1.last_name AS employee1,
    e2.first_name || ' ' || e2.last_name AS employee2,
    m.first_name || ' ' || m.last_name AS common_manager
FROM employees e1
INNER JOIN employees e2 ON e1.manager_id = e2.manager_id
INNER JOIN employees m ON e1.manager_id = m.employee_id
WHERE e1.employee_id < e2.employee_id  -- Avoid duplicates and self-comparison
ORDER BY m.last_name, e1.last_name;

-- Example 11: Self-join for multi-level hierarchy (grandparent)
SELECT 
    gp.first_name || ' ' || gp.last_name AS grandparent_manager,
    p.first_name || ' ' || p.last_name AS parent_manager,
    e.first_name || ' ' || e.last_name AS employee
FROM employees e
INNER JOIN employees p ON e.manager_id = p.employee_id
INNER JOIN employees gp ON p.manager_id = gp.employee_id
ORDER BY gp.last_name, p.last_name, e.last_name;

-- Example 12: Self-join with recursive CTE alternative (for deeper hierarchies)
-- This would be better done with recursive CTEs (covered in 05-subqueries-ctes)
WITH RECURSIVE employee_hierarchy AS (
    -- Base case: top-level employees
    SELECT 
        employee_id,
        first_name || ' ' || last_name AS employee_name,
        manager_id,
        1 AS level
    FROM employees
    WHERE manager_id IS NULL
    
    UNION ALL
    
    -- Recursive case: employees reporting to managers in the hierarchy
    SELECT 
        e.employee_id,
        e.first_name || ' ' || e.last_name,
        e.manager_id,
        eh.level + 1
    FROM employees e
    INNER JOIN employee_hierarchy eh ON e.manager_id = eh.employee_id
)
SELECT 
    employee_name,
    level
FROM employee_hierarchy
ORDER BY level, employee_name;

-- Example 13: Self-join to find category depth
SELECT 
    c.category_name,
    COUNT(parent.category_id) AS depth_level
FROM categories c
LEFT JOIN categories parent ON c.parent_category_id = parent.category_id
GROUP BY c.category_id, c.category_name
ORDER BY depth_level DESC, c.category_name;

-- Example 14: Self-join for organizational chart
SELECT 
    LPAD('', (ou.level - 1) * 2, ' ') || ou.unit_name AS organizational_chart
FROM organizational_units ou
ORDER BY ou.level, ou.unit_name;

-- Example 15: Self-join use cases
-- Self-joins are useful for:
-- 1. Hierarchical data (employees, categories, organizational structures)
-- 2. Comparing rows within the same table
-- 3. Finding relationships between rows
-- 4. Building organizational charts
-- 5. Category trees
-- 6. Bill of materials
-- 7. Social networks (friends, followers)

-- Clean up
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS categories CASCADE;
-- DROP TABLE IF EXISTS organizational_units CASCADE;

