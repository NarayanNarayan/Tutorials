-- Savepoint Examples
-- This file demonstrates savepoints in transactions

-- Clean up
DROP TABLE IF EXISTS accounts CASCADE;

-- Setup
CREATE TABLE accounts (
    account_id SERIAL PRIMARY KEY,
    balance DECIMAL(10, 2)
);

INSERT INTO accounts VALUES (1, 1000.00);

-- Example 1: Savepoint usage
BEGIN;
    UPDATE accounts SET balance = balance - 100 WHERE account_id = 1;
    SAVEPOINT sp1;
    
    UPDATE accounts SET balance = balance - 200 WHERE account_id = 1;
    -- If error, rollback to savepoint
    ROLLBACK TO SAVEPOINT sp1;
    
    -- Continue from savepoint
    UPDATE accounts SET balance = balance - 50 WHERE account_id = 1;
COMMIT;

-- Clean up
-- DROP TABLE IF EXISTS accounts CASCADE;

