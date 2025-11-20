-- Ranking and Relevance Examples
-- This file demonstrates ranking search results

-- Clean up
DROP TABLE IF EXISTS documents CASCADE;

-- Setup
CREATE TABLE documents (
    document_id SERIAL PRIMARY KEY,
    title VARCHAR(200),
    content TEXT,
    content_tsvector tsvector
);

-- Example 1: ts_rank
SELECT 
    title,
    content,
    ts_rank(content_tsvector, to_tsquery('english', 'PostgreSQL')) AS rank
FROM documents
WHERE content_tsvector @@ to_tsquery('english', 'PostgreSQL')
ORDER BY rank DESC;

-- Example 2: ts_rank_cd (coverage density)
SELECT 
    title,
    ts_rank_cd(content_tsvector, to_tsquery('english', 'PostgreSQL')) AS rank
FROM documents
WHERE content_tsvector @@ to_tsquery('english', 'PostgreSQL')
ORDER BY rank DESC;

-- Example 3: Normalized ranking
SELECT 
    title,
    ts_rank(content_tsvector, to_tsquery('english', 'PostgreSQL'), 32) AS rank
FROM documents
WHERE content_tsvector @@ to_tsquery('english', 'PostgreSQL')
ORDER BY rank DESC;

-- Clean up
-- DROP TABLE IF EXISTS documents CASCADE;

