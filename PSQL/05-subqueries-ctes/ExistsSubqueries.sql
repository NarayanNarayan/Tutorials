-- EXISTS Subquery Examples
-- This file demonstrates EXISTS and NOT EXISTS subqueries

-- Clean up
DROP TABLE IF EXISTS customers CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;

-- Setup
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    email VARCHAR(100)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER,
    order_date DATE
);

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    is_active BOOLEAN
);

-- Insert data
INSERT INTO customers VALUES
    (1, 'John', 'john@example.com'),
    (2, 'Jane', 'jane@example.com'),
    (3, 'Bob', 'bob@example.com');

INSERT INTO orders VALUES
    (1, 1, '2024-01-15'),
    (2, 1, '2024-02-20'),
    (3, 2, '2024-03-10');

INSERT INTO products VALUES
    (1, 'Laptop', TRUE),
    (2, 'Mouse', TRUE),
    (3, 'Keyboard', FALSE);

-- Example 1: EXISTS - customers with orders
SELECT * FROM customers c
WHERE EXISTS (
    SELECT 1 FROM orders o 
    WHERE o.customer_id = c.customer_id
);

-- Example 2: NOT EXISTS - customers without orders
SELECT * FROM customers c
WHERE NOT EXISTS (
    SELECT 1 FROM orders o 
    WHERE o.customer_id = c.customer_id
);

-- Example 3: EXISTS with conditions
SELECT * FROM customers c
WHERE EXISTS (
    SELECT 1 FROM orders o 
    WHERE o.customer_id = c.customer_id 
    AND o.order_date > '2024-02-01'
);

-- Clean up
-- DROP TABLE IF EXISTS customers CASCADE;
-- DROP TABLE IF EXISTS orders CASCADE;
-- DROP TABLE IF EXISTS products CASCADE;

