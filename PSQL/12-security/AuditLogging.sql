-- Audit Logging Examples
-- This file demonstrates audit logging

-- Example 1: Enable logging (in postgresql.conf)
-- log_statement = 'all'  -- Log all statements
-- log_statement = 'ddl'  -- Log DDL statements
-- log_statement = 'mod'  -- Log data modification statements

-- Example 2: Log connections
-- log_connections = on
-- log_disconnections = on

-- Example 3: Create audit table
CREATE TABLE audit_log (
    audit_id SERIAL PRIMARY KEY,
    table_name VARCHAR(100),
    operation VARCHAR(10),
    user_name VARCHAR(100),
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    old_data JSONB,
    new_data JSONB
);

-- Example 4: Audit trigger (see 08-triggers for trigger implementation)
-- CREATE TRIGGER audit_trigger
-- AFTER INSERT OR UPDATE OR DELETE ON employees
-- FOR EACH ROW EXECUTE FUNCTION audit_function();

-- Example 5: Query audit log
SELECT * FROM audit_log 
WHERE table_name = 'employees' 
ORDER BY timestamp DESC;

