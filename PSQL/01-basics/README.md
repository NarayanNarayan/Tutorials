# PostgreSQL Basics Tutorial

This folder covers fundamental PostgreSQL concepts including data types, table creation, and basic SQL operations.

## Topics Covered

1. **Data Types** - Numeric, character, date/time, boolean, and other PostgreSQL data types
2. **Create Table** - Defining table structure and column definitions
3. **Insert Data** - Adding new rows to tables
4. **Select Queries** - Querying and retrieving data
5. **Update Delete** - Modifying and removing data
6. **Operators** - Comparison, logical, arithmetic, and pattern matching operators

## Files

- `DataTypes.sql` - Demonstrates various PostgreSQL data types
- `CreateTable.sql` - Shows how to create tables with different column types
- `InsertData.sql` - Examples of inserting data into tables
- `SelectQueries.sql` - Various SELECT query patterns
- `UpdateDelete.sql` - UPDATE and DELETE statement examples
- `Operators.sql` - Covers different types of operators

## Key Concepts

### Data Types

PostgreSQL supports a rich set of data types:

- **Numeric**: INTEGER, BIGINT, SMALLINT, DECIMAL, NUMERIC, REAL, DOUBLE PRECISION
- **Character**: CHAR, VARCHAR, TEXT
- **Date/Time**: DATE, TIME, TIMESTAMP, TIMESTAMPTZ, INTERVAL
- **Boolean**: BOOLEAN (TRUE, FALSE, NULL)
- **Other**: UUID, JSON, JSONB, ARRAY, etc.

### CREATE TABLE

The CREATE TABLE statement defines the structure of a table:

```sql
CREATE TABLE table_name (
    column1 datatype constraint,
    column2 datatype constraint,
    ...
);
```

### INSERT Statement

Adds new rows to a table:

```sql
INSERT INTO table_name (column1, column2, ...)
VALUES (value1, value2, ...);
```

### SELECT Statement

Retrieves data from tables:

```sql
SELECT column1, column2, ...
FROM table_name
WHERE condition;
```

### UPDATE Statement

Modifies existing rows:

```sql
UPDATE table_name
SET column1 = value1, column2 = value2
WHERE condition;
```

### DELETE Statement

Removes rows from a table:

```sql
DELETE FROM table_name
WHERE condition;
```

## Best Practices

1. Choose appropriate data types for your data
2. Use VARCHAR with length limits when you know the maximum size
3. Use TEXT for variable-length strings without size limits
4. Always specify WHERE clause in UPDATE and DELETE to avoid modifying all rows
5. Use transactions for multiple related operations
6. Follow consistent naming conventions (snake_case is common)
7. Use meaningful table and column names

