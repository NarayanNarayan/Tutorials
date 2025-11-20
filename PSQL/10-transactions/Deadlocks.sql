-- Deadlock Examples
-- This file demonstrates deadlock scenarios

-- Example: Deadlock scenario
-- Transaction 1:
BEGIN;
    UPDATE accounts SET balance = balance - 100 WHERE account_id = 1;
    -- Waits for Transaction 2 to release lock on account_id = 2
    
-- Transaction 2 (in another session):
BEGIN;
    UPDATE accounts SET balance = balance - 100 WHERE account_id = 2;
    UPDATE accounts SET balance = balance + 100 WHERE account_id = 1;
    -- Waits for Transaction 1 to release lock on account_id = 1
    -- DEADLOCK! PostgreSQL will abort one transaction

-- Prevention: Always lock resources in the same order
-- Good: Lock account_id 1, then 2 (in both transactions)
-- Bad: Lock 1 then 2 in transaction 1, but 2 then 1 in transaction 2

