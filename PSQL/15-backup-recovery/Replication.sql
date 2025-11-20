-- Replication Examples
-- This file demonstrates replication strategies

-- Example 1: Streaming replication setup
-- On primary (postgresql.conf):
-- wal_level = replica
-- max_wal_senders = 3
-- max_replication_slots = 3

-- On primary (pg_hba.conf):
-- host replication replica_user 192.168.1.100/32 md5

-- On replica:
-- Create recovery.conf (PostgreSQL 12+):
-- primary_conninfo = 'host=primary_host user=replica_user'
-- primary_slot_name = 'replica_slot'

-- Example 2: Logical replication
-- On primary:
CREATE PUBLICATION my_publication FOR TABLE employees, orders;

-- On replica:
CREATE SUBSCRIPTION my_subscription
CONNECTION 'host=primary_host dbname=mydb user=replica_user'
PUBLICATION my_publication;

-- Example 3: Replication slots
-- Create slot on primary:
SELECT pg_create_physical_replication_slot('replica_slot');

-- Example 4: Monitor replication
SELECT * FROM pg_stat_replication;

-- Example 5: Promote replica to primary
-- On replica:
-- Create trigger file: touch /path/to/trigger_file
-- Or use: pg_ctl promote

-- Replication types:
-- 1. Streaming replication: Physical replication
-- 2. Logical replication: Selective table replication
-- 3. Synchronous replication: Wait for confirmation
-- 4. Asynchronous replication: Don't wait

