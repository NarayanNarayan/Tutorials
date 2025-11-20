-- JSON/JSONB Examples
-- This file demonstrates JSON and JSONB data types

-- Clean up
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- Setup
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    metadata JSONB
);

CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50),
    preferences JSONB
);

-- Insert data
INSERT INTO products VALUES
    (1, 'Laptop', '{"brand": "Dell", "specs": {"ram": "16GB", "storage": "512GB"}}'::JSONB),
    (2, 'Mouse', '{"brand": "Logitech", "wireless": true}'::JSONB);

INSERT INTO users VALUES
    (1, 'alice', '{"theme": "dark", "notifications": true}'::JSONB);

-- Example 1: Query JSONB
SELECT product_name, metadata FROM products;

-- Example 2: Access JSON fields (->)
SELECT product_name, metadata->'brand' AS brand FROM products;

-- Example 3: Access JSON fields as text (->>)
SELECT product_name, metadata->>'brand' AS brand FROM products;

-- Example 4: JSON path (->>)
SELECT product_name, metadata->'specs'->>'ram' AS ram FROM products;

-- Example 5: JSON contains (@>)
SELECT * FROM products WHERE metadata @> '{"brand": "Dell"}'::JSONB;

-- Example 6: JSON key exists (?)
SELECT * FROM products WHERE metadata ? 'wireless';

-- Clean up
-- DROP TABLE IF EXISTS products CASCADE;
-- DROP TABLE IF EXISTS users CASCADE;

