-- Isolation Level Examples
-- This file demonstrates transaction isolation levels

-- Example 1: Set isolation level
BEGIN TRANSACTION ISOLATION LEVEL READ COMMITTED;
    -- Your queries here
COMMIT;

-- Example 2: Different isolation levels
-- READ UNCOMMITTED (not supported, treated as READ COMMITTED)
-- READ COMMITTED (default)
-- REPEATABLE READ
-- SERIALIZABLE

BEGIN TRANSACTION ISOLATION LEVEL REPEATABLE READ;
    SELECT * FROM accounts WHERE account_id = 1;
    -- Other transaction cannot modify this row until commit
COMMIT;

BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;
    -- Highest isolation, prevents all anomalies
COMMIT;

