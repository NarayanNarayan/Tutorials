-- Permission Examples
-- This file demonstrates permission management

-- Example 1: Grant SELECT
GRANT SELECT ON employees TO app_user;

-- Example 2: Grant multiple privileges
GRANT SELECT, INSERT, UPDATE ON employees TO app_user;

-- Example 3: Grant on all tables
GRANT SELECT ON ALL TABLES IN SCHEMA public TO app_user;

-- Example 4: Grant with GRANT OPTION
GRANT SELECT ON employees TO app_user WITH GRANT OPTION;

-- Example 5: Revoke privilege
REVOKE SELECT ON employees FROM app_user;

-- Example 6: Grant schema usage
GRANT USAGE ON SCHEMA public TO app_user;

-- Example 7: View permissions
SELECT * FROM information_schema.role_table_grants 
WHERE table_name = 'employees';

