-- Popular Extensions Examples
-- This file lists other popular PostgreSQL extensions

-- Example 1: uuid-ossp (UUID generation)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
SELECT uuid_generate_v4();

-- Example 2: pgcrypto (encryption)
CREATE EXTENSION IF NOT EXISTS pgcrypto;
SELECT crypt('password', gen_salt('bf'));

-- Example 3: citext (case-insensitive text)
CREATE EXTENSION IF NOT EXISTS citext;
CREATE TABLE users (
    username CITEXT,
    email CITEXT
);

-- Example 4: btree_gin (B-tree operators for GIN)
CREATE EXTENSION IF NOT EXISTS btree_gin;
CREATE INDEX idx_employees_gin ON employees 
USING GIN(employee_id, department_id);

-- Example 5: List installed extensions
SELECT * FROM pg_extension;

-- Example 6: List available extensions
SELECT * FROM pg_available_extensions;

-- Popular extensions:
-- - PostGIS: Spatial data
-- - pg_trgm: Text similarity
-- - hstore: Key-value store
-- - uuid-ossp: UUID generation
-- - pgcrypto: Encryption
-- - citext: Case-insensitive text
-- - btree_gin: B-tree operators for GIN
-- - tablefunc: Table functions
-- - pg_stat_statements: Query statistics

