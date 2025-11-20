-- Index Types Examples
-- This file demonstrates different index types in PostgreSQL

-- Clean up
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS documents CASCADE;
DROP TABLE IF EXISTS locations CASCADE;
DROP TABLE IF EXISTS large_table CASCADE;

-- Setup: Create sample tables
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    salary DECIMAL(10, 2),
    skills TEXT[]
);

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    tags TEXT[],
    description TEXT
);

CREATE TABLE documents (
    document_id SERIAL PRIMARY KEY,
    title TEXT,
    content TEXT,
    metadata JSONB
);

CREATE TABLE locations (
    location_id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    coordinates POINT,
    area POLYGON
);

CREATE TABLE large_table (
    id BIGSERIAL PRIMARY KEY,
    value INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert sample data
INSERT INTO employees (first_name, last_name, email, salary, skills)
SELECT 
    'First' || i,
    'Last' || i,
    'email' || i || '@example.com',
    50000 + (RANDOM() * 50000)::INTEGER,
    ARRAY['skill' || (RANDOM() * 10)::INTEGER, 'skill' || (RANDOM() * 10)::INTEGER]
FROM generate_series(1, 10000) i;

INSERT INTO products (product_name, tags, description)
SELECT 
    'Product ' || i,
    ARRAY['tag' || (RANDOM() * 5)::INTEGER, 'tag' || (RANDOM() * 5)::INTEGER],
    'Description for product ' || i || ' with various features and specifications'
FROM generate_series(1, 5000) i;

INSERT INTO documents (title, content, metadata)
SELECT 
    'Document ' || i,
    'This is the content of document ' || i || ' with various text and information',
    jsonb_build_object('author', 'Author ' || i, 'category', 'Category ' || (i % 5))
FROM generate_series(1, 3000) i;

INSERT INTO locations (name, coordinates, area)
SELECT 
    'Location ' || i,
    point((RANDOM() * 100), (RANDOM() * 100)),
    polygon(box(point((RANDOM() * 100), (RANDOM() * 100)), 
                point((RANDOM() * 100 + 10), (RANDOM() * 100 + 10))))
FROM generate_series(1, 1000) i;

INSERT INTO large_table (value, created_at)
SELECT 
    (RANDOM() * 1000)::INTEGER,
    CURRENT_TIMESTAMP - (RANDOM() * 365 * 24 * 60 * 60)::INTEGER * INTERVAL '1 second'
FROM generate_series(1, 100000) i;

-- ============================================
-- B-TREE INDEX (Default)
-- ============================================
-- Most common index type, good for equality and range queries

-- Example 1: Default B-tree index
CREATE INDEX idx_employees_email_btree ON employees(email);

-- Example 2: B-tree with sort order
CREATE INDEX idx_employees_salary_btree ON employees(salary DESC);

-- Example 3: B-tree on array (not very efficient)
-- CREATE INDEX idx_employees_skills_btree ON employees USING BTREE(skills);

-- ============================================
-- HASH INDEX
-- ============================================
-- Fast for equality lookups only, no range queries

-- Example 4: Hash index (PostgreSQL 10+)
CREATE INDEX idx_employees_email_hash ON employees USING HASH(email);

-- Note: Hash indexes only support equality operations
-- They are generally smaller than B-tree but have limitations

-- ============================================
-- GIN INDEX (Generalized Inverted Index)
-- ============================================
-- Good for arrays, full-text search, JSONB

-- Example 5: GIN index on array column
CREATE INDEX idx_employees_skills_gin ON employees USING GIN(skills);

-- Example 6: GIN index on array with specific operator class
CREATE INDEX idx_products_tags_gin ON products USING GIN(tags);

-- Example 7: GIN index on JSONB
CREATE INDEX idx_documents_metadata_gin ON documents USING GIN(metadata);

-- Example 8: GIN index for full-text search
CREATE INDEX idx_documents_content_gin ON documents 
USING GIN(to_tsvector('english', content));

-- ============================================
-- GiST INDEX (Generalized Search Tree)
-- ============================================
-- Good for geometric data, full-text search, ranges

-- Example 9: GiST index on geometric data
CREATE INDEX idx_locations_coordinates_gist ON locations USING GiST(coordinates);

-- Example 10: GiST index on polygon
CREATE INDEX idx_locations_area_gist ON locations USING GiST(area);

-- Example 11: GiST index for full-text search (alternative to GIN)
CREATE INDEX idx_documents_content_gist ON documents 
USING GiST(to_tsvector('english', content));

-- Example 12: GiST index on range types
CREATE TABLE reservations (
    reservation_id SERIAL PRIMARY KEY,
    room_id INTEGER,
    reservation_period TSRANGE
);

CREATE INDEX idx_reservations_period_gist ON reservations 
USING GiST(reservation_period);

-- ============================================
-- BRIN INDEX (Block Range Index)
-- ============================================
-- Good for large tables with sorted data, very compact

-- Example 13: BRIN index on timestamp (good for time-series data)
CREATE INDEX idx_large_table_created_brin ON large_table 
USING BRIN(created_at);

-- Example 14: BRIN index on sorted integer
CREATE INDEX idx_large_table_value_brin ON large_table 
USING BRIN(value);

-- Example 15: BRIN index with custom pages_per_range
CREATE INDEX idx_large_table_created_brin_custom ON large_table 
USING BRIN(created_at) WITH (pages_per_range = 16);

-- Query examples demonstrating different index types

-- Example 16: B-tree index usage (equality)
EXPLAIN ANALYZE
SELECT * FROM employees WHERE email = 'email5000@example.com';

-- Example 17: B-tree index usage (range)
EXPLAIN ANALYZE
SELECT * FROM employees WHERE salary BETWEEN 60000 AND 80000;

-- Example 18: Hash index usage (equality only)
EXPLAIN ANALYZE
SELECT * FROM employees WHERE email = 'email5000@example.com';

-- Example 19: GIN index usage (array contains)
EXPLAIN ANALYZE
SELECT * FROM employees WHERE skills @> ARRAY['skill5'];

-- Example 20: GIN index usage (array overlap)
EXPLAIN ANALYZE
SELECT * FROM products WHERE tags && ARRAY['tag3'];

-- Example 21: GIN index usage (JSONB)
EXPLAIN ANALYZE
SELECT * FROM documents WHERE metadata @> '{"category": "Category 1"}'::JSONB;

-- Example 22: GIN index usage (full-text search)
EXPLAIN ANALYZE
SELECT * FROM documents 
WHERE to_tsvector('english', content) @@ to_tsquery('english', 'document & content');

-- Example 23: GiST index usage (geometric)
EXPLAIN ANALYZE
SELECT * FROM locations 
WHERE coordinates <-> point(50, 50) < 10;

-- Example 24: GiST index usage (full-text search)
EXPLAIN ANALYZE
SELECT * FROM documents 
WHERE to_tsvector('english', content) @@ to_tsquery('english', 'information');

-- Example 25: BRIN index usage (range query on sorted data)
EXPLAIN ANALYZE
SELECT * FROM large_table 
WHERE created_at BETWEEN '2024-01-01' AND '2024-12-31';

-- Example 26: Compare index sizes
SELECT
    schemaname,
    tablename,
    indexname,
    pg_size_pretty(pg_relation_size(indexrelid)) AS index_size,
    idx_scan AS index_scans
FROM pg_stat_user_indexes
WHERE tablename IN ('employees', 'products', 'documents', 'locations', 'large_table')
ORDER BY pg_relation_size(indexrelid) DESC;

-- Example 27: View index types
SELECT
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE tablename IN ('employees', 'products', 'documents', 'locations', 'large_table')
ORDER BY tablename, indexname;

-- Example 28: Index type selection guide
-- B-tree: Default choice, equality and range queries, most common
-- Hash: Equality only, smaller than B-tree, PostgreSQL 10+
-- GIN: Arrays, JSONB, full-text search, larger but very fast for containment
-- GiST: Geometric data, full-text search, ranges, flexible but can be slower
-- BRIN: Large sorted tables, very compact, good for time-series

-- Example 29: When to use each index type
-- B-tree: Most queries, primary keys, foreign keys, general purpose
-- Hash: Simple equality lookups on large tables
-- GIN: Array operations, JSONB queries, full-text search
-- GiST: Geometric/spatial data, custom data types, full-text search alternative
-- BRIN: Large tables with naturally sorted data (timestamps, sequences)

-- Clean up
-- DROP INDEX IF EXISTS idx_employees_email_btree;
-- DROP INDEX IF EXISTS idx_employees_salary_btree;
-- DROP INDEX IF EXISTS idx_employees_email_hash;
-- DROP INDEX IF EXISTS idx_employees_skills_gin;
-- DROP INDEX IF EXISTS idx_products_tags_gin;
-- DROP INDEX IF EXISTS idx_documents_metadata_gin;
-- DROP INDEX IF EXISTS idx_documents_content_gin;
-- DROP INDEX IF EXISTS idx_locations_coordinates_gist;
-- DROP INDEX IF EXISTS idx_locations_area_gist;
-- DROP INDEX IF EXISTS idx_documents_content_gist;
-- DROP INDEX IF EXISTS idx_reservations_period_gist;
-- DROP INDEX IF EXISTS idx_large_table_created_brin;
-- DROP INDEX IF EXISTS idx_large_table_value_brin;
-- DROP INDEX IF EXISTS idx_large_table_created_brin_custom;
-- DROP TABLE IF EXISTS employees CASCADE;
-- DROP TABLE IF EXISTS products CASCADE;
-- DROP TABLE IF EXISTS documents CASCADE;
-- DROP TABLE IF EXISTS locations CASCADE;
-- DROP TABLE IF EXISTS large_table CASCADE;
-- DROP TABLE IF EXISTS reservations CASCADE;

