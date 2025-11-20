-- Backup Methods Examples
-- This file demonstrates backup methods

-- Example 1: pg_dump (single database)
-- Command line: pg_dump -U username -d database_name > backup.sql

-- Example 2: pg_dumpall (all databases)
-- Command line: pg_dumpall -U username > all_databases.sql

-- Example 3: pg_dump with custom format
-- Command line: pg_dump -U username -d database_name -F c -f backup.dump

-- Example 4: pg_dump with compression
-- Command line: pg_dump -U username -d database_name | gzip > backup.sql.gz

-- Example 5: Physical backup (file system copy)
-- 1. Stop PostgreSQL
-- 2. Copy data directory
-- 3. Start PostgreSQL

-- Example 6: Continuous archiving (WAL archiving)
-- Configure in postgresql.conf:
-- wal_level = replica
-- archive_mode = on
-- archive_command = 'cp %p /path/to/archive/%f'

-- Example 7: Base backup for PITR
-- Command line: pg_basebackup -D /backup/location -Ft -z -P

