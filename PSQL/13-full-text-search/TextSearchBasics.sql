-- Text Search Basics Examples
-- This file demonstrates basic full-text search

-- Clean up
DROP TABLE IF EXISTS documents CASCADE;

-- Setup
CREATE TABLE documents (
    document_id SERIAL PRIMARY KEY,
    title VARCHAR(200),
    content TEXT
);

INSERT INTO documents VALUES
    (1, 'PostgreSQL Tutorial', 'PostgreSQL is a powerful database system'),
    (2, 'SQL Basics', 'Learn SQL fundamentals and queries');

-- Example 1: to_tsvector
SELECT to_tsvector('english', 'PostgreSQL is a powerful database');

-- Example 2: to_tsquery
SELECT to_tsquery('english', 'PostgreSQL & database');

-- Example 3: Basic text search
SELECT title, content
FROM documents
WHERE to_tsvector('english', content) @@ to_tsquery('english', 'PostgreSQL');

-- Example 4: Multiple terms
SELECT title, content
FROM documents
WHERE to_tsvector('english', content) @@ to_tsquery('english', 'PostgreSQL | SQL');

-- Example 5: Phrase search
SELECT title, content
FROM documents
WHERE to_tsvector('english', content) @@ phraseto_tsquery('english', 'database system');

-- Clean up
-- DROP TABLE IF EXISTS documents CASCADE;

