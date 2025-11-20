-- CROSS JOIN Examples
-- This file demonstrates CROSS JOIN (Cartesian product) operations

-- Clean up
DROP TABLE IF EXISTS colors CASCADE;
DROP TABLE IF EXISTS sizes CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS regions CASCADE;
DROP TABLE IF EXISTS quarters CASCADE;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS projects CASCADE;

-- Setup: Create sample tables
CREATE TABLE colors (
    color_id SERIAL PRIMARY KEY,
    color_name VARCHAR(50) NOT NULL
);

CREATE TABLE sizes (
    size_id SERIAL PRIMARY KEY,
    size_name VARCHAR(20) NOT NULL
);

CREATE TABLE regions (
    region_id SERIAL PRIMARY KEY,
    region_name VARCHAR(50) NOT NULL
);

CREATE TABLE quarters (
    quarter_id SERIAL PRIMARY KEY,
    quarter_name VARCHAR(20) NOT NULL,
    quarter_number INTEGER
);

CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL
);

CREATE TABLE projects (
    project_id SERIAL PRIMARY KEY,
    project_name VARCHAR(100) NOT NULL
);

-- Insert sample data
INSERT INTO colors (color_name) VALUES
    ('Red'),
    ('Blue'),
    ('Green'),
    ('Yellow');

INSERT INTO sizes (size_name) VALUES
    ('Small'),
    ('Medium'),
    ('Large'),
    ('X-Large');

INSERT INTO regions (region_name) VALUES
    ('North'),
    ('South'),
    ('East'),
    ('West');

INSERT INTO quarters (quarter_name, quarter_number) VALUES
    ('Q1', 1),
    ('Q2', 2),
    ('Q3', 3),
    ('Q4', 4);

INSERT INTO employees (first_name, last_name) VALUES
    ('Alice', 'Johnson'),
    ('Bob', 'Smith'),
    ('Charlie', 'Brown');

INSERT INTO projects (project_name) VALUES
    ('Project Alpha'),
    ('Project Beta'),
    ('Project Gamma');

-- Example 1: Basic CROSS JOIN
-- Creates all combinations of colors and sizes
SELECT 
    c.color_name,
    s.size_name
FROM colors c
CROSS JOIN sizes s
ORDER BY c.color_name, s.size_name;

-- Example 2: CROSS JOIN with explicit syntax
SELECT 
    c.color_name,
    s.size_name
FROM colors c, sizes s  -- Old style (implicit CROSS JOIN)
ORDER BY c.color_name, s.size_name;

-- Example 3: CROSS JOIN to generate all combinations
-- Useful for creating product variants
SELECT 
    c.color_name || ' - ' || s.size_name AS product_variant
FROM colors c
CROSS JOIN sizes s
ORDER BY c.color_name, s.size_name;

-- Example 4: CROSS JOIN with WHERE clause
-- Filtering the Cartesian product
SELECT 
    r.region_name,
    q.quarter_name
FROM regions r
CROSS JOIN quarters q
WHERE q.quarter_number <= 2  -- Only first two quarters
ORDER BY r.region_name, q.quarter_number;

-- Example 5: CROSS JOIN for matrix generation
-- Create a matrix of all region-quarter combinations
SELECT 
    r.region_name,
    q.quarter_name,
    0 AS sales_amount  -- Placeholder for actual data
FROM regions r
CROSS JOIN quarters q
ORDER BY r.region_name, q.quarter_number;

-- Example 6: CROSS JOIN with employees and projects
-- Assign all employees to all projects (initial assignment matrix)
SELECT 
    e.first_name || ' ' || e.last_name AS employee_name,
    p.project_name,
    'Not Assigned' AS status
FROM employees e
CROSS JOIN projects p
ORDER BY e.last_name, p.project_name;

-- Example 7: CROSS JOIN with multiple tables
-- Be careful: This creates a very large result set!
SELECT 
    c.color_name,
    s.size_name,
    r.region_name
FROM colors c
CROSS JOIN sizes s
CROSS JOIN regions r
ORDER BY c.color_name, s.size_name, r.region_name;

-- Example 8: CROSS JOIN for data generation
-- Generate all date combinations for a calendar
CREATE TABLE months (
    month_number INTEGER PRIMARY KEY,
    month_name VARCHAR(20)
);

INSERT INTO months (month_number, month_name) VALUES
    (1, 'January'), (2, 'February'), (3, 'March'),
    (4, 'April'), (5, 'May'), (6, 'June'),
    (7, 'July'), (8, 'August'), (9, 'September'),
    (10, 'October'), (11, 'November'), (12, 'December');

SELECT 
    r.region_name,
    m.month_name,
    EXTRACT(YEAR FROM CURRENT_DATE) AS year
FROM regions r
CROSS JOIN months m
ORDER BY r.region_name, m.month_number;

-- Example 9: CROSS JOIN with calculations
SELECT 
    c.color_name,
    s.size_name,
    CASE 
        WHEN s.size_name = 'Small' THEN 10.00
        WHEN s.size_name = 'Medium' THEN 15.00
        WHEN s.size_name = 'Large' THEN 20.00
        ELSE 25.00
    END AS base_price
FROM colors c
CROSS JOIN sizes s
ORDER BY c.color_name, s.size_name;

-- Example 10: CROSS JOIN for testing combinations
-- Generate all test case combinations
CREATE TABLE browsers (
    browser_name VARCHAR(50) PRIMARY KEY
);

CREATE TABLE operating_systems (
    os_name VARCHAR(50) PRIMARY KEY
);

INSERT INTO browsers (browser_name) VALUES
    ('Chrome'), ('Firefox'), ('Safari'), ('Edge');

INSERT INTO operating_systems (os_name) VALUES
    ('Windows'), ('macOS'), ('Linux');

SELECT 
    b.browser_name,
    o.os_name,
    'Test Case' AS test_type
FROM browsers b
CROSS JOIN operating_systems o
ORDER BY b.browser_name, o.os_name;

-- Example 11: CROSS JOIN size warning
-- CROSS JOIN of two tables with 1000 rows each = 1,000,000 rows!
-- Always be careful with CROSS JOIN

SELECT 
    COUNT(*) AS total_combinations
FROM colors c
CROSS JOIN sizes s;

-- Example 12: CROSS JOIN with LIMIT
-- Limit the result set
SELECT 
    c.color_name,
    s.size_name
FROM colors c
CROSS JOIN sizes s
ORDER BY c.color_name, s.size_name
LIMIT 10;

-- Example 13: CROSS JOIN for lookup table generation
-- Create all possible status combinations
CREATE TABLE order_statuses (
    status_name VARCHAR(20) PRIMARY KEY
);

CREATE TABLE payment_methods (
    method_name VARCHAR(20) PRIMARY KEY
);

INSERT INTO order_statuses (status_name) VALUES
    ('Pending'), ('Processing'), ('Shipped'), ('Delivered');

INSERT INTO payment_methods (method_name) VALUES
    ('Credit Card'), ('Debit Card'), ('PayPal'), ('Cash');

SELECT 
    os.status_name,
    pm.method_name
FROM order_statuses os
CROSS JOIN payment_methods pm
ORDER BY os.status_name, pm.method_name;

-- Example 14: CROSS JOIN vs INNER JOIN
-- CROSS JOIN: No condition, all combinations
SELECT 
    'CROSS JOIN' AS join_type,
    COUNT(*) AS row_count
FROM colors c
CROSS JOIN sizes s;

-- INNER JOIN: With condition, only matches
-- (This would require a relationship, which doesn't exist here)
-- SELECT COUNT(*) FROM colors c INNER JOIN sizes s ON ...;

-- Example 15: When to use CROSS JOIN
-- Use CROSS JOIN when you need:
-- 1. All combinations of two sets
-- 2. Cartesian product for testing
-- 3. Matrix/grid generation
-- 4. Data generation for reports
-- 5. Combination generation

-- Clean up
DROP TABLE IF EXISTS months CASCADE;
DROP TABLE IF EXISTS browsers CASCADE;
DROP TABLE IF EXISTS operating_systems CASCADE;
DROP TABLE IF EXISTS order_statuses CASCADE;
DROP TABLE IF EXISTS payment_methods CASCADE;
-- DROP TABLE IF EXISTS colors CASCADE;
-- DROP TABLE IF EXISTS sizes CASCADE;
-- DROP TABLE IF EXISTS regions CASCADE;
-- DROP TABLE IF EXISTS quarters CASCADE;
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS projects CASCADE;

