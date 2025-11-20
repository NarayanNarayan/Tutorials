-- Basic Transaction Examples
-- This file demonstrates basic transaction management

-- Clean up
DROP TABLE IF EXISTS accounts CASCADE;

-- Setup
CREATE TABLE accounts (
    account_id SERIAL PRIMARY KEY,
    balance DECIMAL(10, 2)
);

INSERT INTO accounts VALUES (1, 1000.00), (2, 500.00);

-- Example 1: Basic transaction
BEGIN;
    UPDATE accounts SET balance = balance - 100 WHERE account_id = 1;
    UPDATE accounts SET balance = balance + 100 WHERE account_id = 2;
COMMIT;

-- Example 2: Transaction with rollback
BEGIN;
    UPDATE accounts SET balance = balance - 200 WHERE account_id = 1;
    -- If error occurs:
    ROLLBACK;

-- Example 3: Transaction block
BEGIN;
    INSERT INTO accounts (balance) VALUES (300.00);
    UPDATE accounts SET balance = balance * 1.1 WHERE account_id = 1;
COMMIT;

-- Clean up
-- DROP TABLE IF EXISTS accounts CASCADE;

