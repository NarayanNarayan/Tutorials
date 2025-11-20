-- Event Trigger Examples
-- This file demonstrates event triggers in PostgreSQL

-- Clean up
DROP EVENT TRIGGER IF EXISTS log_ddl_events;
DROP FUNCTION IF EXISTS log_ddl();

-- Create event trigger function
CREATE FUNCTION log_ddl()
RETURNS EVENT_TRIGGER AS $$
BEGIN
    RAISE NOTICE 'DDL event occurred: %', tg_tag;
END;
$$ LANGUAGE plpgsql;

-- Create event trigger
CREATE EVENT TRIGGER log_ddl_events
ON ddl_command_end
EXECUTE FUNCTION log_ddl();

-- Note: Event triggers fire on DDL commands
-- Test by running: CREATE TABLE test_table (id INTEGER);

-- Clean up
-- DROP EVENT TRIGGER IF EXISTS log_ddl_events;
-- DROP FUNCTION IF EXISTS log_ddl();

