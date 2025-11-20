-- PostgreSQL Operators Examples
-- This file demonstrates various types of operators available in PostgreSQL

-- Clean up
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS products CASCADE;

-- Setup: Create sample tables
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    age INTEGER,
    salary DECIMAL(10, 2),
    hire_date DATE,
    email VARCHAR(100),
    is_active BOOLEAN
);

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    price DECIMAL(10, 2),
    stock_quantity INTEGER,
    category VARCHAR(50)
);

-- Insert sample data
INSERT INTO employees (first_name, last_name, age, salary, hire_date, email, is_active) VALUES
    ('John', 'Doe', 30, 75000.00, '2020-01-15', 'john.doe@example.com', TRUE),
    ('Jane', 'Smith', 25, 80000.00, '2019-03-20', 'jane.smith@example.com', TRUE),
    ('Bob', 'Johnson', 35, 65000.00, '2021-06-10', 'bob.johnson@example.com', FALSE),
    ('Alice', 'Williams', 28, 70000.00, '2020-11-05', 'alice.williams@example.com', TRUE),
    ('Charlie', 'Brown', 40, 90000.00, '2018-09-12', NULL, TRUE);

INSERT INTO products (product_name, price, stock_quantity, category) VALUES
    ('Laptop', 999.99, 50, 'Electronics'),
    ('Mouse', 29.99, 200, 'Electronics'),
    ('Keyboard', 79.99, 0, 'Electronics'),
    ('Desk Chair', 299.99, 30, 'Furniture'),
    ('Monitor', 249.99, 75, 'Electronics');

-- ============================================
-- COMPARISON OPERATORS
-- ============================================

-- Example 1: Equality (=) and Inequality (!= or <>)
SELECT * FROM employees WHERE salary = 75000.00;
SELECT * FROM employees WHERE salary != 75000.00;
SELECT * FROM employees WHERE salary <> 75000.00;  -- Same as !=

-- Example 2: Greater than (>) and Less than (<)
SELECT * FROM employees WHERE salary > 70000;
SELECT * FROM employees WHERE salary < 80000;
SELECT * FROM employees WHERE age > 30;

-- Example 3: Greater than or equal (>=) and Less than or equal (<=)
SELECT * FROM employees WHERE salary >= 75000;
SELECT * FROM employees WHERE salary <= 80000;
SELECT * FROM products WHERE stock_quantity >= 50;

-- ============================================
-- LOGICAL OPERATORS
-- ============================================

-- Example 4: AND operator
SELECT * FROM employees 
WHERE salary > 70000 AND age < 35;

-- Example 5: OR operator
SELECT * FROM employees 
WHERE salary > 85000 OR age > 35;

-- Example 6: NOT operator
SELECT * FROM employees 
WHERE NOT is_active = TRUE;

SELECT * FROM employees 
WHERE NOT salary < 70000;

-- Example 7: Combining logical operators
SELECT * FROM employees 
WHERE (salary > 70000 AND age < 35) OR (salary > 85000);

-- ============================================
-- ARITHMETIC OPERATORS
-- ============================================

-- Example 8: Addition (+), Subtraction (-), Multiplication (*), Division (/)
SELECT 
    product_name,
    price,
    price * 0.1 AS discount_10_percent,
    price * 1.1 AS price_with_tax,
    price + 10 AS price_plus_10,
    price - 5 AS price_minus_5,
    price / 2 AS half_price
FROM products;

-- Example 9: Modulo operator (%)
SELECT 
    employee_id,
    age,
    age % 5 AS age_mod_5
FROM employees;

-- Example 10: Exponentiation (^)
SELECT 
    product_name,
    price,
    price ^ 2 AS price_squared
FROM products;

-- Example 11: Square root (|/)
SELECT 
    product_name,
    stock_quantity,
    |/ stock_quantity AS sqrt_stock
FROM products;

-- ============================================
-- PATTERN MATCHING OPERATORS
-- ============================================

-- Example 12: LIKE operator (case-sensitive pattern matching)
SELECT * FROM employees WHERE first_name LIKE 'J%';  -- Starts with J
SELECT * FROM employees WHERE email LIKE '%@example.com';
SELECT * FROM employees WHERE last_name LIKE '%son';  -- Ends with son
SELECT * FROM employees WHERE first_name LIKE '_o%';  -- Second character is 'o'

-- Example 13: ILIKE operator (case-insensitive pattern matching)
SELECT * FROM employees WHERE first_name ILIKE 'j%';  -- Case-insensitive

-- Example 14: SIMILAR TO operator (regular expressions)
SELECT * FROM employees WHERE email SIMILAR TO '%[0-9]%@example.com';
SELECT * FROM employees WHERE first_name SIMILAR TO '(J|B)%';

-- Example 15: ~ operator (POSIX regular expression, case-sensitive)
SELECT * FROM employees WHERE email ~ '@example\.com$';
SELECT * FROM employees WHERE first_name ~ '^[A-J]';

-- Example 16: ~* operator (POSIX regular expression, case-insensitive)
SELECT * FROM employees WHERE email ~* 'EXAMPLE';
SELECT * FROM employees WHERE first_name ~* '^[a-j]';

-- Example 17: !~ operator (does not match regex, case-sensitive)
SELECT * FROM employees WHERE email !~ '@example\.com$';

-- Example 18: !~* operator (does not match regex, case-insensitive)
SELECT * FROM employees WHERE email !~* 'EXAMPLE';

-- ============================================
-- NULL OPERATORS
-- ============================================

-- Example 19: IS NULL
SELECT * FROM employees WHERE email IS NULL;

-- Example 20: IS NOT NULL
SELECT * FROM employees WHERE email IS NOT NULL;

-- Example 21: IS DISTINCT FROM (treats NULL as a value)
SELECT * FROM employees WHERE email IS DISTINCT FROM 'john.doe@example.com';

-- Example 22: IS NOT DISTINCT FROM
SELECT * FROM employees WHERE email IS NOT DISTINCT FROM 'john.doe@example.com';

-- ============================================
-- ARRAY OPERATORS
-- ============================================

-- Example 23: Array operators (if we had array columns)
CREATE TABLE tags_example (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50),
    tags TEXT[]
);

INSERT INTO tags_example (name, tags) VALUES
    ('Post 1', ARRAY['tech', 'programming', 'sql']),
    ('Post 2', ARRAY['design', 'ui']),
    ('Post 3', ARRAY['tech', 'database']);

-- Contains operator (@>)
SELECT * FROM tags_example WHERE tags @> ARRAY['tech'];

-- Contained by operator (<@)
SELECT * FROM tags_example WHERE ARRAY['tech', 'sql'] <@ tags;

-- Overlap operator (&&)
SELECT * FROM tags_example WHERE tags && ARRAY['tech', 'design'];

-- ============================================
-- RANGE OPERATORS
-- ============================================

-- Example 24: Range operators
CREATE TABLE events (
    event_id SERIAL PRIMARY KEY,
    event_name VARCHAR(100),
    event_date DATE,
    duration DATERANGE
);

INSERT INTO events (event_name, event_date, duration) VALUES
    ('Conference', '2024-06-01', '[2024-06-01, 2024-06-03]'),
    ('Workshop', '2024-07-15', '[2024-07-15, 2024-07-16]');

-- Contains operator (@>)
SELECT * FROM events WHERE duration @> '2024-06-02'::DATE;

-- Overlaps operator (&&)
SELECT * FROM events WHERE duration && '[2024-06-02, 2024-06-04]'::DATERANGE;

-- ============================================
-- STRING OPERATORS
-- ============================================

-- Example 25: String concatenation (||)
SELECT 
    first_name || ' ' || last_name AS full_name,
    'Employee: ' || first_name AS employee_label
FROM employees;

-- Example 26: String functions as operators
SELECT 
    first_name,
    LENGTH(first_name) AS name_length,
    UPPER(first_name) AS upper_name,
    LOWER(last_name) AS lower_name
FROM employees;

-- ============================================
-- MEMBERSHIP OPERATORS
-- ============================================

-- Example 27: IN operator
SELECT * FROM employees WHERE department_id IN (1, 2, 3);
SELECT * FROM employees WHERE age IN (25, 30, 35);

-- Example 28: NOT IN operator
SELECT * FROM employees WHERE age NOT IN (25, 30);

-- Example 29: ANY operator
SELECT * FROM employees WHERE salary > ANY(ARRAY[70000, 80000, 90000]);

-- Example 30: ALL operator
SELECT * FROM employees WHERE salary > ALL(ARRAY[60000, 65000, 70000]);

-- ============================================
-- COMPARISON OPERATORS WITH SUBQUERIES
-- ============================================

-- Example 31: EXISTS operator
SELECT * FROM employees e
WHERE EXISTS (
    SELECT 1 FROM products p WHERE p.category = 'Electronics'
);

-- Example 32: Comparison with subquery
SELECT * FROM employees 
WHERE salary > (SELECT AVG(salary) FROM employees);

-- Clean up
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS products CASCADE;
-- DROP TABLE IF EXISTS tags_example CASCADE;
-- DROP TABLE IF EXISTS events CASCADE;

