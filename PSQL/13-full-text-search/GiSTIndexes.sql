-- GiST Index Examples for Text Search
-- This file demonstrates GiST indexes for full-text search

-- Clean up
DROP INDEX IF EXISTS documents_content_gist;
DROP TABLE IF EXISTS documents CASCADE;

-- Setup
CREATE TABLE documents (
    document_id SERIAL PRIMARY KEY,
    content TEXT,
    content_tsvector tsvector
);

-- Example 1: Create GiST index
CREATE INDEX documents_content_gist ON documents 
USING GiST(content_tsvector);

-- Example 2: Query using GiST index
SELECT * FROM documents
WHERE content_tsvector @@ to_tsquery('english', 'PostgreSQL');

-- Note: GiST indexes are typically slower for queries but faster for updates
-- Use GiST when you have many updates, GIN when you have many queries

-- Clean up
-- DROP INDEX IF EXISTS documents_content_gist;
-- DROP TABLE IF EXISTS documents CASCADE;

