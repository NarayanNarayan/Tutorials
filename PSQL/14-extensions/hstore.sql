-- hstore Examples
-- This file demonstrates hstore extension

-- Enable extension
CREATE EXTENSION IF NOT EXISTS hstore;

-- Example 1: Create table with hstore
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    attributes HSTORE
);

-- Example 2: Insert hstore data
INSERT INTO products (product_name, attributes)
VALUES ('Laptop', 'color => "black", weight => "2.5kg"'::HSTORE);

-- Example 3: Query hstore
SELECT product_name, attributes->'color' AS color FROM products;

-- Example 4: Check key existence
SELECT * FROM products WHERE attributes ? 'weight';

-- Note: Also covered in 07-advanced-data-types/Hstore.sql

