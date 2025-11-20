-- Encryption Examples
-- This file demonstrates encryption in PostgreSQL

-- Example 1: Enable SSL (in postgresql.conf)
-- ssl = on
-- ssl_cert_file = 'server.crt'
-- ssl_key_file = 'server.key'

-- Example 2: Require SSL connections (in pg_hba.conf)
-- hostssl all all 0.0.0.0/0 md5

-- Example 3: Encrypt specific columns (using pgcrypto extension)
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50),
    password_hash TEXT
);

-- Encrypt password
INSERT INTO users (username, password_hash)
VALUES ('alice', crypt('password123', gen_salt('bf')));

-- Verify password
SELECT * FROM users 
WHERE username = 'alice' 
AND password_hash = crypt('password123', password_hash);

-- Example 4: Encrypt data at rest
-- Use filesystem encryption or database-level encryption tools

