-- GIN Index Examples for Text Search
-- This file demonstrates GIN indexes for full-text search

-- Clean up
DROP INDEX IF EXISTS documents_content_gin;
DROP TABLE IF EXISTS documents CASCADE;

-- Setup
CREATE TABLE documents (
    document_id SERIAL PRIMARY KEY,
    title VARCHAR(200),
    content TEXT
);

-- Example 1: Create GIN index on tsvector
ALTER TABLE documents ADD COLUMN content_tsvector tsvector;

UPDATE documents 
SET content_tsvector = to_tsvector('english', content);

CREATE INDEX documents_content_gin ON documents USING GIN(content_tsvector);

-- Example 2: Create GIN index directly
CREATE INDEX documents_content_gin_direct ON documents 
USING GIN(to_tsvector('english', content));

-- Example 3: Query using GIN index
SELECT title, content
FROM documents
WHERE content_tsvector @@ to_tsquery('english', 'PostgreSQL');

-- Example 4: Auto-update tsvector with trigger
CREATE FUNCTION update_tsvector() RETURNS TRIGGER AS $$
BEGIN
    NEW.content_tsvector := to_tsvector('english', NEW.content);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_documents_tsvector
BEFORE INSERT OR UPDATE ON documents
FOR EACH ROW EXECUTE FUNCTION update_tsvector();

-- Clean up
-- DROP INDEX IF EXISTS documents_content_gin;
-- DROP TABLE IF EXISTS documents CASCADE;

