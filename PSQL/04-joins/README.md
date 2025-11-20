# PostgreSQL Joins Tutorial

This folder covers different types of JOIN operations in PostgreSQL for combining data from multiple tables.

## Topics Covered

1. **Inner Join** - Returns matching rows from both tables
2. **Left Join** - Returns all rows from left table and matching rows from right
3. **Right Join** - Returns all rows from right table and matching rows from left
4. **Full Outer Join** - Returns all rows from both tables
5. **Cross Join** - Cartesian product of both tables
6. **Self Join** - Joining a table to itself

## Files

- `InnerJoin.sql` - Demonstrates INNER JOIN operations
- `LeftJoin.sql` - Shows LEFT JOIN (LEFT OUTER JOIN) operations
- `RightJoin.sql` - Examples of RIGHT JOIN (RIGHT OUTER JOIN)
- `FullOuterJoin.sql` - FULL OUTER JOIN examples
- `CrossJoin.sql` - CROSS JOIN (Cartesian product) examples
- `SelfJoin.sql` - Self-join patterns for hierarchical data

## Key Concepts

### INNER JOIN

Returns only rows where there is a match in both tables. Rows without matches are excluded.

### LEFT JOIN

Returns all rows from the left table and matching rows from the right table. If no match, NULL values are returned for right table columns.

### RIGHT JOIN

Returns all rows from the right table and matching rows from the left table. If no match, NULL values are returned for left table columns.

### FULL OUTER JOIN

Returns all rows from both tables. If no match, NULL values are returned for the non-matching side.

### CROSS JOIN

Returns the Cartesian product - every row from the first table combined with every row from the second table.

### Self Join

Joining a table to itself, useful for hierarchical data, comparing rows within the same table, etc.

## Best Practices

1. Always use explicit JOIN syntax instead of comma-separated tables
2. Use appropriate JOIN type for your data requirements
3. Always specify join conditions to avoid accidental CROSS JOINs
4. Use table aliases for readability
5. Consider NULL handling in OUTER JOINs
6. Use INNER JOIN when you only need matching rows
7. Use LEFT JOIN when you need all rows from the left table
8. Be careful with CROSS JOINs - they can produce very large result sets

