-- pg_trgm Examples
-- This file demonstrates pg_trgm extension

-- Enable extension
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- Example 1: Similarity
SELECT similarity('PostgreSQL', 'Postgres');

-- Example 2: Similarity operator (%)
SELECT * FROM employees
WHERE first_name % 'John';

-- Example 3: Distance operator (<->)
SELECT 
    first_name,
    first_name <-> 'John' AS distance
FROM employees
ORDER BY distance;

-- Example 4: Create trigram index
CREATE INDEX employees_name_trgm ON employees 
USING GIN(first_name gin_trgm_ops);

-- Example 5: Fuzzy search
SELECT * FROM employees
WHERE first_name % 'John'
ORDER BY first_name <-> 'John';

