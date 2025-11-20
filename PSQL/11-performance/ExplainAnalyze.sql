-- EXPLAIN ANALYZE Examples
-- This file demonstrates using EXPLAIN ANALYZE

-- Example 1: Basic EXPLAIN
EXPLAIN SELECT * FROM employees WHERE department_id = 1;

-- Example 2: EXPLAIN ANALYZE
EXPLAIN ANALYZE SELECT * FROM employees WHERE department_id = 1;

-- Example 3: EXPLAIN with format
EXPLAIN (FORMAT JSON) SELECT * FROM employees WHERE department_id = 1;

-- Example 4: EXPLAIN with buffers
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM employees WHERE department_id = 1;

-- Example 5: Understanding output
-- Look for: Seq Scan (bad), Index Scan (good), cost, actual time

