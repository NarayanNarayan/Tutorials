-- Hstore Examples
-- This file demonstrates hstore data type (requires extension)

-- Enable extension
CREATE EXTENSION IF NOT EXISTS hstore;

-- Clean up
DROP TABLE IF EXISTS products CASCADE;

-- Setup
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    attributes HSTORE
);

-- Insert data
INSERT INTO products VALUES
    (1, 'Laptop', 'color => "black", weight => "2.5kg", brand => "Dell"'::HSTORE),
    (2, 'Mouse', 'color => "white", wireless => "true"'::HSTORE);

-- Example 1: Query hstore
SELECT product_name, attributes FROM products;

-- Example 2: Access hstore value (->)
SELECT product_name, attributes->'color' AS color FROM products;

-- Example 3: Check if key exists (?)
SELECT * FROM products WHERE attributes ? 'wireless';

-- Example 4: Contains key-value (@>)
SELECT * FROM products WHERE attributes @> 'color => black'::HSTORE;

-- Clean up
-- DROP TABLE IF EXISTS products CASCADE;

