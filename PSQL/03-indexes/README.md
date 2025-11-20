# PostgreSQL Indexes Tutorial

This folder covers various types of indexes in PostgreSQL and how to use them for query optimization.

## Topics Covered

1. **Basic Indexes** - Standard B-tree indexes for common queries
2. **Composite Indexes** - Indexes on multiple columns
3. **Unique Indexes** - Indexes that enforce uniqueness
4. **Partial Indexes** - Indexes on a subset of rows
5. **Expression Indexes** - Indexes on computed expressions
6. **Index Types** - Different index types (B-tree, Hash, GIN, GiST, BRIN)

## Files

- `BasicIndexes.sql` - Demonstrates basic B-tree index creation and usage
- `CompositeIndexes.sql` - Shows indexes on multiple columns
- `UniqueIndexes.sql` - Examples of unique indexes
- `PartialIndexes.sql` - Indexes with WHERE conditions
- `ExpressionIndexes.sql` - Indexes on expressions and functions
- `IndexTypes.sql` - Different index types and their use cases

## Key Concepts

### Indexes

Indexes are database objects that improve query performance by providing fast access to data. They work like an index in a book, allowing the database to quickly locate rows without scanning the entire table.

### B-tree Index

- Default index type in PostgreSQL
- Good for equality and range queries
- Automatically created for PRIMARY KEY and UNIQUE constraints
- Most common index type

### Composite Index

- Index on multiple columns
- Order of columns matters
- Useful for queries filtering on multiple columns

### Unique Index

- Enforces uniqueness constraint
- Can be used instead of UNIQUE constraint
- Automatically created for PRIMARY KEY

### Partial Index

- Index only on rows matching a condition
- Smaller and faster than full index
- Useful for frequently queried subsets

### Expression Index

- Index on computed expression or function
- Useful for case-insensitive searches, calculations, etc.

## Best Practices

1. Index columns frequently used in WHERE clauses
2. Index foreign key columns
3. Consider composite indexes for multi-column queries
4. Use partial indexes for filtered queries
5. Don't over-index (indexes slow down INSERT/UPDATE/DELETE)
6. Monitor index usage with pg_stat_user_indexes
7. Use EXPLAIN ANALYZE to verify index usage
8. Consider index maintenance (REINDEX, VACUUM)

