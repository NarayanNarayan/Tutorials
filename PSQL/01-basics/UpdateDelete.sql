-- UPDATE and DELETE Statement Examples
-- This file demonstrates how to modify and remove data from PostgreSQL tables

-- Clean up
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS departments CASCADE;
DROP TABLE IF EXISTS products CASCADE;

-- Setup: Create sample tables
CREATE TABLE departments (
    department_id SERIAL PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL,
    location VARCHAR(100),
    budget DECIMAL(12, 2)
);

CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    hire_date DATE NOT NULL,
    salary DECIMAL(10, 2),
    department_id INTEGER REFERENCES departments(department_id),
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2),
    stock_quantity INTEGER DEFAULT 0,
    category VARCHAR(50),
    is_available BOOLEAN DEFAULT TRUE
);

-- Insert sample data
INSERT INTO departments (department_name, location, budget) VALUES
    ('Engineering', 'New York', 500000.00),
    ('Sales', 'Los Angeles', 300000.00),
    ('Marketing', 'Chicago', 250000.00);

INSERT INTO employees (first_name, last_name, email, hire_date, salary, department_id) VALUES
    ('John', 'Doe', 'john.doe@example.com', '2020-01-15', 75000.00, 1),
    ('Jane', 'Smith', 'jane.smith@example.com', '2019-03-20', 80000.00, 1),
    ('Bob', 'Johnson', 'bob.johnson@example.com', '2021-06-10', 65000.00, 2),
    ('Alice', 'Williams', 'alice.williams@example.com', '2020-11-05', 70000.00, 2),
    ('Charlie', 'Brown', 'charlie.brown@example.com', '2018-09-12', 90000.00, 1);

INSERT INTO products (product_name, price, stock_quantity, category) VALUES
    ('Laptop', 999.99, 50, 'Electronics'),
    ('Mouse', 29.99, 200, 'Electronics'),
    ('Keyboard', 79.99, 150, 'Electronics'),
    ('Desk Chair', 299.99, 30, 'Furniture'),
    ('Monitor', 249.99, 75, 'Electronics');

-- ============================================
-- UPDATE STATEMENT EXAMPLES
-- ============================================

-- Example 1: Basic UPDATE - single column
UPDATE employees
SET salary = 80000.00
WHERE employee_id = 1;

-- Example 2: UPDATE multiple columns
UPDATE employees
SET 
    salary = 85000.00,
    department_id = 1
WHERE employee_id = 2;

-- Example 3: UPDATE with calculation
UPDATE employees
SET salary = salary * 1.10  -- 10% raise
WHERE department_id = 1;

-- Example 4: UPDATE with subquery
UPDATE employees
SET salary = (
    SELECT AVG(salary) FROM employees WHERE department_id = 1
)
WHERE employee_id = 3 AND department_id = 1;

-- Example 5: UPDATE with CASE expression
UPDATE employees
SET salary = CASE
    WHEN salary < 70000 THEN salary * 1.15
    WHEN salary < 85000 THEN salary * 1.10
    ELSE salary * 1.05
END
WHERE is_active = TRUE;

-- Example 6: UPDATE with JOIN (using FROM clause)
UPDATE employees e
SET salary = e.salary * 1.05
FROM departments d
WHERE e.department_id = d.department_id
  AND d.location = 'New York';

-- Example 7: UPDATE with RETURNING clause
UPDATE employees
SET salary = salary + 5000
WHERE employee_id = 1
RETURNING employee_id, first_name, last_name, salary;

-- Example 8: UPDATE all rows (use with caution!)
-- UPDATE products SET is_available = TRUE;

-- Example 9: UPDATE with NULL
UPDATE employees
SET department_id = NULL
WHERE employee_id = 5;

-- Example 10: UPDATE with current timestamp
ALTER TABLE employees ADD COLUMN updated_at TIMESTAMP;
UPDATE employees
SET updated_at = CURRENT_TIMESTAMP
WHERE employee_id = 1;

-- ============================================
-- DELETE STATEMENT EXAMPLES
-- ============================================

-- Example 11: Basic DELETE with WHERE clause
DELETE FROM products
WHERE product_id = 5;

-- Example 12: DELETE multiple rows
DELETE FROM products
WHERE category = 'Furniture';

-- Example 13: DELETE with subquery
DELETE FROM employees
WHERE department_id IN (
    SELECT department_id FROM departments WHERE location = 'Chicago'
);

-- Example 14: DELETE with JOIN (using USING clause)
DELETE FROM employees
USING departments
WHERE employees.department_id = departments.department_id
  AND departments.location = 'Los Angeles';

-- Example 15: DELETE with RETURNING clause
DELETE FROM products
WHERE stock_quantity < 50
RETURNING product_id, product_name, stock_quantity;

-- Example 16: DELETE all rows (use with extreme caution!)
-- DELETE FROM products;

-- Example 17: Soft delete (marking as inactive instead of deleting)
UPDATE employees
SET is_active = FALSE
WHERE employee_id = 4;

-- Then query only active employees:
SELECT * FROM employees WHERE is_active = TRUE;

-- Example 18: DELETE with CASCADE (if foreign key has ON DELETE CASCADE)
-- This would automatically delete related records
-- DELETE FROM departments WHERE department_id = 1;

-- ============================================
-- BEST PRACTICES AND SAFETY
-- ============================================

-- Always use WHERE clause (unless you really want to update/delete all rows)
-- Always test with SELECT first:

-- Before UPDATE, check what will be affected:
SELECT employee_id, first_name, salary
FROM employees
WHERE department_id = 1;

-- Then perform the UPDATE:
UPDATE employees
SET salary = salary * 1.10
WHERE department_id = 1;

-- Before DELETE, check what will be deleted:
SELECT * FROM products
WHERE stock_quantity = 0;

-- Then perform the DELETE:
DELETE FROM products
WHERE stock_quantity = 0;

-- Use transactions for multiple related operations
BEGIN;
    UPDATE employees SET salary = salary * 1.05 WHERE department_id = 1;
    UPDATE departments SET budget = budget * 1.05 WHERE department_id = 1;
COMMIT;
-- Or ROLLBACK; if something goes wrong

-- Query to verify changes
SELECT 
    e.employee_id,
    e.first_name,
    e.last_name,
    e.salary,
    d.department_name,
    e.is_active
FROM employees e
LEFT JOIN departments d ON e.department_id = d.department_id
ORDER BY e.employee_id;

SELECT * FROM products ORDER BY product_id;

-- Clean up
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS departments CASCADE;
-- DROP TABLE IF EXISTS products CASCADE;

