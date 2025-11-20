-- VACUUM and ANALYZE Examples
-- This file demonstrates VACUUM and ANALYZE

-- Example 1: VACUUM
VACUUM;

-- Example 2: VACUUM specific table
VACUUM employees;

-- Example 3: VACUUM ANALYZE
VACUUM ANALYZE;

-- Example 4: VACUUM FULL (locks table)
VACUUM FULL employees;

-- Example 5: ANALYZE
ANALYZE employees;

-- Example 6: Auto-vacuum (configured in postgresql.conf)
-- autovacuum = on (default)

