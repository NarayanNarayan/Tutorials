# PostgreSQL Subqueries and CTEs Tutorial

This folder covers subqueries, Common Table Expressions (CTEs), and window functions in PostgreSQL.

## Topics Covered

1. **Scalar Subqueries** - Subqueries that return a single value
2. **Correlated Subqueries** - Subqueries that reference outer query
3. **EXISTS Subqueries** - Checking for existence of rows
4. **Common Table Expressions** - Named temporary result sets
5. **Recursive CTEs** - CTEs that reference themselves
6. **Window Functions** - Functions that operate on a window of rows

## Files

- `ScalarSubqueries.sql` - Demonstrates scalar subqueries
- `CorrelatedSubqueries.sql` - Shows correlated subqueries
- `ExistsSubqueries.sql` - Examples of EXISTS and NOT EXISTS
- `CommonTableExpressions.sql` - Basic CTE examples
- `RecursiveCTEs.sql` - Recursive CTE patterns
- `WindowFunctions.sql` - Window function examples

## Key Concepts

### Subqueries

Queries nested inside other queries. Can be used in SELECT, FROM, WHERE, and HAVING clauses.

### Scalar Subquery

Returns a single value (one row, one column). Can be used anywhere a single value is expected.

### Correlated Subquery

A subquery that references columns from the outer query. Executed once for each row of the outer query.

### EXISTS

Returns TRUE if the subquery returns at least one row, FALSE otherwise. More efficient than COUNT(*) > 0.

### Common Table Expressions (CTEs)

Named temporary result sets that exist only for the duration of a single query. Improves readability and can be referenced multiple times.

### Recursive CTEs

CTEs that reference themselves, useful for hierarchical data, sequences, and graph traversal.

### Window Functions

Functions that perform calculations across a set of rows related to the current row, without grouping rows into a single output row.

## Best Practices

1. Use CTEs for complex queries to improve readability
2. Prefer EXISTS over COUNT(*) for existence checks
3. Use window functions instead of self-joins when possible
4. Be careful with correlated subqueries - they can be slow
5. Use recursive CTEs for hierarchical data
6. Consider performance implications of subqueries
7. Use appropriate window frame specifications

