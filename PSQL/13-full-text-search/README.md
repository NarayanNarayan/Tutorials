# PostgreSQL Full-Text Search Tutorial

This folder covers full-text search capabilities in PostgreSQL.

## Topics Covered

1. **Text Search Basics** - Basic full-text search operations
2. **GIN Indexes** - Generalized Inverted Index for text search
3. **GiST Indexes** - Generalized Search Tree for text search
4. **Ranking and Relevance** - Ranking search results

## Files

- `TextSearchBasics.sql` - Basic text search examples
- `GINIndexes.sql` - GIN index examples for text search
- `GiSTIndexes.sql` - GiST index examples
- `RankingRelevance.sql` - Ranking and relevance examples

## Key Concepts

### Full-Text Search

Searching through text content efficiently using specialized indexes and operators.

### tsvector

A sorted list of distinct lexemes (words) with positions. Created from text.

### tsquery

Query representation for full-text search. Supports operators like AND, OR, NOT.

### GIN Indexes

Generalized Inverted Index. Excellent for full-text search, very fast for queries.

### GiST Indexes

Generalized Search Tree. Alternative to GIN, can be faster for updates.

### Ranking

Functions to rank search results by relevance (ts_rank, ts_rank_cd).

## Best Practices

1. Use GIN indexes for read-heavy workloads
2. Use GiST indexes for write-heavy workloads
3. Use appropriate text search configurations
4. Consider language-specific configurations
5. Use ranking functions for relevance
6. Index tsvector columns for performance
7. Update text search indexes regularly

