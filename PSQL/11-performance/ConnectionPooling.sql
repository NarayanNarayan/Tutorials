-- Connection Pooling Notes
-- This file provides information about connection pooling

-- PostgreSQL doesn't have built-in connection pooling
-- Use external tools like:
-- 1. pgBouncer (lightweight connection pooler)
-- 2. Pgpool-II (connection pooler and load balancer)
-- 3. Application-level pooling (connection pools in application code)

-- Example: Configure max_connections in postgresql.conf
-- max_connections = 100  -- Default is often too high

-- Best practices:
-- 1. Use connection pooling for web applications
-- 2. Set appropriate pool size
-- 3. Monitor connection usage
-- 4. Use transaction pooling when possible
-- 5. Configure timeouts appropriately

