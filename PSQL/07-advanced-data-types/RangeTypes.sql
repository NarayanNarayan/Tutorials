-- Range Type Examples
-- This file demonstrates range types in PostgreSQL

-- Clean up
DROP TABLE IF EXISTS reservations CASCADE;
DROP TABLE IF EXISTS price_ranges CASCADE;

-- Setup
CREATE TABLE reservations (
    reservation_id SERIAL PRIMARY KEY,
    room_id INTEGER,
    reservation_period TSRANGE
);

CREATE TABLE price_ranges (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    price_range INT4RANGE
);

-- Insert data
INSERT INTO reservations VALUES
    (1, 101, '[2024-01-15 10:00:00, 2024-01-15 12:00:00)'),
    (2, 102, '[2024-01-15 14:00:00, 2024-01-15 16:00:00)');

INSERT INTO price_ranges VALUES
    (1, 'Product A', '[10, 50)'),
    (2, 'Product B', '[50, 100)');

-- Example 1: Query ranges
SELECT * FROM reservations;

-- Example 2: Range contains (@>)
SELECT * FROM reservations 
WHERE reservation_period @> '2024-01-15 11:00:00'::TIMESTAMP;

-- Example 3: Range overlap (&&)
SELECT * FROM reservations 
WHERE reservation_period && '[2024-01-15 11:00:00, 2024-01-15 13:00:00)'::TSRANGE;

-- Example 4: Range operators
SELECT 
    product_name,
    LOWER(price_range) AS min_price,
    UPPER(price_range) AS max_price
FROM price_ranges;

-- Clean up
-- DROP TABLE IF EXISTS reservations CASCADE;
-- DROP TABLE IF EXISTS price_ranges CASCADE;

