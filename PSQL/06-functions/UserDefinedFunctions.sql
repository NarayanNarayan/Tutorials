-- User-Defined Function Examples
-- This file demonstrates creating custom functions in PostgreSQL

-- Clean up
DROP FUNCTION IF EXISTS calculate_tax(DECIMAL);
DROP FUNCTION IF EXISTS get_full_name(VARCHAR, VARCHAR);

-- Example 1: Simple SQL function
CREATE FUNCTION get_full_name(first VARCHAR, last VARCHAR)
RETURNS VARCHAR AS $$
    SELECT first || ' ' || last;
$$ LANGUAGE SQL;

-- Usage
SELECT get_full_name('John', 'Doe');

-- Example 2: Function with PL/pgSQL
CREATE FUNCTION calculate_tax(amount DECIMAL)
RETURNS DECIMAL AS $$
BEGIN
    RETURN amount * 0.10;
END;
$$ LANGUAGE plpgsql;

-- Usage
SELECT calculate_tax(100.00);

-- Example 3: Function with parameters and default
CREATE FUNCTION greet(name VARCHAR DEFAULT 'Guest')
RETURNS VARCHAR AS $$
BEGIN
    RETURN 'Hello, ' || name || '!';
END;
$$ LANGUAGE plpgsql;

-- Usage
SELECT greet();
SELECT greet('PostgreSQL');

-- Clean up
-- DROP FUNCTION IF EXISTS calculate_tax(DECIMAL);
-- DROP FUNCTION IF EXISTS get_full_name(VARCHAR, VARCHAR);
-- DROP FUNCTION IF EXISTS greet(VARCHAR);

