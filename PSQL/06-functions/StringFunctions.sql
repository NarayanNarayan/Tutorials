-- String Function Examples
-- This file demonstrates string functions in PostgreSQL

-- Example 1: CONCAT
SELECT CONCAT('Hello', ' ', 'World');

-- Example 2: UPPER and LOWER
SELECT UPPER('hello'), LOWER('WORLD');

-- Example 3: LENGTH
SELECT LENGTH('PostgreSQL');

-- Example 4: SUBSTRING
SELECT SUBSTRING('PostgreSQL' FROM 1 FOR 5);

-- Example 5: REPLACE
SELECT REPLACE('Hello World', 'World', 'PostgreSQL');

-- Example 6: TRIM
SELECT TRIM('  Hello  '), LTRIM('  Hello'), RTRIM('Hello  ');

-- Example 7: SPLIT_PART
SELECT SPLIT_PART('one,two,three', ',', 2);

-- Example 8: POSITION
SELECT POSITION('SQL' IN 'PostgreSQL');

