-- PostgreSQL Data Types Examples
-- This file demonstrates various data types available in PostgreSQL

-- Clean up if exists
DROP TABLE IF EXISTS data_types_example CASCADE;

-- Create a table demonstrating various data types
CREATE TABLE data_types_example (
    -- Numeric Types
    id SERIAL PRIMARY KEY,                    -- Auto-incrementing integer
    small_int SMALLINT,                       -- 2 bytes, -32768 to 32767
    integer_col INTEGER,                      -- 4 bytes, -2147483648 to 2147483647
    big_int BIGINT,                           -- 8 bytes, large range
    decimal_col DECIMAL(10, 2),               -- Exact numeric, 10 digits, 2 decimal places
    numeric_col NUMERIC(8, 4),                -- Same as DECIMAL
    real_col REAL,                            -- Single precision floating point
    double_col DOUBLE PRECISION,              -- Double precision floating point
    
    -- Character Types
    char_col CHAR(10),                        -- Fixed-length, blank-padded
    varchar_col VARCHAR(50),                  -- Variable-length with limit
    text_col TEXT,                            -- Variable-length, unlimited
    
    -- Boolean Type
    is_active BOOLEAN,                        -- TRUE, FALSE, or NULL
    
    -- Date and Time Types
    date_col DATE,                            -- Date only (YYYY-MM-DD)
    time_col TIME,                            -- Time only (HH:MM:SS)
    time_tz_col TIME WITH TIME ZONE,          -- Time with timezone
    timestamp_col TIMESTAMP,                  -- Date and time without timezone
    timestamp_tz_col TIMESTAMPTZ,            -- Date and time with timezone
    interval_col INTERVAL,                    -- Time interval
    
    -- Binary Data
    bytea_col BYTEA,                          -- Binary data (byte array)
    
    -- UUID
    uuid_col UUID,                            -- Universally unique identifier
    
    -- Network Address Types
    inet_col INET,                            -- IPv4 or IPv6 address
    cidr_col CIDR,                            -- Network address
    macaddr_col MACADDR                       -- MAC address
);

-- Insert sample data demonstrating different data types
INSERT INTO data_types_example (
    small_int, integer_col, big_int, decimal_col, numeric_col,
    real_col, double_col, char_col, varchar_col, text_col,
    is_active, date_col, time_col, time_tz_col, timestamp_col,
    timestamp_tz_col, interval_col, bytea_col, uuid_col,
    inet_col, cidr_col, macaddr_col
) VALUES (
    32767,                                    -- small_int
    2147483647,                               -- integer_col
    9223372036854775807,                      -- big_int
    12345678.90,                              -- decimal_col
    1234.5678,                                -- numeric_col
    3.14159,                                  -- real_col
    3.141592653589793,                        -- double_col
    'Fixed',                                  -- char_col (padded to 10 chars)
    'Variable length string',                 -- varchar_col
    'This is a text field that can hold very long strings without any length limit', -- text_col
    TRUE,                                     -- is_active
    '2024-01-15',                            -- date_col
    '14:30:00',                              -- time_col
    '14:30:00+05:30',                        -- time_tz_col
    '2024-01-15 14:30:00',                   -- timestamp_col
    '2024-01-15 14:30:00+05:30',            -- timestamp_tz_col
    '5 days 3 hours',                        -- interval_col
    E'\\xDEADBEEF',                          -- bytea_col (hex format)
    '550e8400-e29b-41d4-a716-446655440000',  -- uuid_col
    '192.168.1.1',                           -- inet_col
    '192.168.1.0/24',                        -- cidr_col
    '08:00:2b:01:02:03'                      -- macaddr_col
);

-- Example 2: Insert with NULL values (allowed for most columns)
INSERT INTO data_types_example (
    small_int, varchar_col, is_active, date_col
) VALUES (
    100,
    'Partial data',
    NULL,  -- Boolean can be NULL
    CURRENT_DATE
);

-- Example 3: Using functions to generate values
INSERT INTO data_types_example (
    integer_col, uuid_col, timestamp_col, timestamp_tz_col, date_col
) VALUES (
    RANDOM() * 1000::INTEGER,                -- Random integer
    gen_random_uuid(),                        -- Generate UUID
    NOW(),                                    -- Current timestamp
    CURRENT_TIMESTAMP,                        -- Current timestamp with timezone
    CURRENT_DATE                              -- Current date
);

-- Query examples
SELECT 
    id,
    small_int,
    integer_col,
    decimal_col,
    varchar_col,
    is_active,
    date_col,
    timestamp_col,
    uuid_col
FROM data_types_example;

-- Example: Type casting
SELECT 
    integer_col::TEXT as integer_as_text,
    decimal_col::INTEGER as decimal_as_integer,
    timestamp_col::DATE as timestamp_as_date
FROM data_types_example
WHERE id = 1;

-- Example: Working with intervals
SELECT 
    timestamp_col,
    timestamp_col + interval_col as future_date,
    timestamp_col - interval_col as past_date
FROM data_types_example
WHERE interval_col IS NOT NULL;

-- Example: String operations
SELECT 
    char_col,
    LENGTH(char_col) as char_length,
    varchar_col,
    LENGTH(varchar_col) as varchar_length,
    UPPER(varchar_col) as uppercase,
    LOWER(varchar_col) as lowercase
FROM data_types_example;

-- Clean up
-- DROP TABLE IF EXISTS data_types_example CASCADE;

