-- Locking Examples
-- This file demonstrates locking in PostgreSQL

-- Example 1: Row-level lock
BEGIN;
    SELECT * FROM accounts WHERE account_id = 1 FOR UPDATE;
    -- Row is locked until transaction commits
COMMIT;

-- Example 2: Share lock
BEGIN;
    SELECT * FROM accounts WHERE account_id = 1 FOR SHARE;
    -- Allows other transactions to read but not modify
COMMIT;

-- Example 3: Table lock
BEGIN;
    LOCK TABLE accounts IN EXCLUSIVE MODE;
    -- Table is locked
COMMIT;

-- Example 4: NOWAIT
BEGIN;
    SELECT * FROM accounts WHERE account_id = 1 FOR UPDATE NOWAIT;
    -- Fails immediately if row is locked
COMMIT;

