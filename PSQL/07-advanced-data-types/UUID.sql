-- UUID Examples
-- This file demonstrates UUID data type

-- Clean up
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS sessions CASCADE;

-- Setup
CREATE TABLE users (
    user_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    username VARCHAR(50),
    email VARCHAR(100)
);

CREATE TABLE sessions (
    session_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(user_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert data
INSERT INTO users (username, email) VALUES
    ('alice', 'alice@example.com'),
    ('bob', 'bob@example.com');

INSERT INTO sessions (user_id) 
SELECT user_id FROM users LIMIT 1;

-- Example 1: Generate UUID
SELECT gen_random_uuid();

-- Example 2: Query UUIDs
SELECT user_id, username FROM users;

-- Example 3: UUID in WHERE clause
SELECT * FROM users WHERE user_id = '550e8400-e29b-41d4-a716-446655440000'::UUID;

-- Clean up
-- DROP TABLE IF EXISTS sessions CASCADE;
-- DROP TABLE IF EXISTS users CASCADE;

