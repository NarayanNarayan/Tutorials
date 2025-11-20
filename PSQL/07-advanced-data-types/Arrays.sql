-- Array Examples
-- This file demonstrates array data types in PostgreSQL

-- Clean up
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- Setup
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    tags TEXT[],
    prices DECIMAL(10, 2)[]
);

CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50),
    favorite_numbers INTEGER[]
);

-- Insert data
INSERT INTO products VALUES
    (1, 'Laptop', ARRAY['electronics', 'computers'], ARRAY[999.99, 899.99]),
    (2, 'Mouse', ARRAY['electronics', 'accessories'], ARRAY[29.99]);

INSERT INTO users VALUES
    (1, 'alice', ARRAY[1, 5, 10]),
    (2, 'bob', ARRAY[2, 4, 6, 8]);

-- Example 1: Query arrays
SELECT product_name, tags FROM products;

-- Example 2: Array contains (@>)
SELECT * FROM products WHERE tags @> ARRAY['electronics'];

-- Example 3: Array overlap (&&)
SELECT * FROM products WHERE tags && ARRAY['computers', 'accessories'];

-- Example 4: Array length
SELECT product_name, array_length(tags, 1) AS tag_count FROM products;

-- Example 5: Unnest arrays
SELECT product_name, unnest(tags) AS tag FROM products;

-- Clean up
-- DROP TABLE IF EXISTS products CASCADE;
-- DROP TABLE IF EXISTS users CASCADE;

