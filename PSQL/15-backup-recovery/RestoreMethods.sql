-- Restore Methods Examples
-- This file demonstrates restore methods

-- Example 1: Restore from SQL dump
-- Command line: psql -U username -d database_name < backup.sql

-- Example 2: Restore from custom format
-- Command line: pg_restore -U username -d database_name backup.dump

-- Example 3: Restore specific schema
-- Command line: pg_restore -U username -d database_name -n schema_name backup.dump

-- Example 4: Restore with clean
-- Command line: pg_restore -U username -d database_name -c backup.dump

-- Example 5: Restore to different database
-- Command line: pg_restore -U username -d new_database backup.dump

-- Example 6: Physical restore
-- 1. Stop PostgreSQL
-- 2. Replace data directory with backup
-- 3. Start PostgreSQL

-- Example 7: Restore from base backup
-- 1. Stop PostgreSQL
-- 2. Restore base backup
-- 3. Configure recovery
-- 4. Start PostgreSQL

