-- Users and Roles Examples
-- This file demonstrates user and role management

-- Example 1: Create role
CREATE ROLE app_user;

-- Example 2: Create user (role with login)
CREATE USER app_user WITH PASSWORD 'secure_password';

-- Example 3: Create role with privileges
CREATE ROLE admin_user WITH LOGIN SUPERUSER;

-- Example 4: Alter role
ALTER ROLE app_user WITH PASSWORD 'new_password';

-- Example 5: Drop role
-- DROP ROLE app_user;

-- Example 6: Grant role to role
GRANT app_user TO admin_user;

-- Example 7: List roles
SELECT rolname FROM pg_roles;

