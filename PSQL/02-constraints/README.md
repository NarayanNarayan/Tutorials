# PostgreSQL Constraints Tutorial

This folder covers database constraints that enforce data integrity and business rules in PostgreSQL.

## Topics Covered

1. **Primary Key** - Uniquely identifies each row in a table
2. **Foreign Key** - Enforces referential integrity between tables
3. **Unique Constraint** - Ensures column values are unique
4. **Check Constraint** - Validates data based on conditions
5. **Not Null Constraint** - Prevents NULL values in columns
6. **Default Values** - Provides default values for columns

## Files

- `PrimaryKey.sql` - Demonstrates primary key constraints
- `ForeignKey.sql` - Shows foreign key relationships and referential integrity
- `UniqueConstraint.sql` - Examples of unique constraints
- `CheckConstraint.sql` - Validates data with check conditions
- `NotNullConstraint.sql` - Prevents NULL values
- `DefaultValues.sql` - Sets default values for columns

## Key Concepts

### Primary Key

- Uniquely identifies each row
- Cannot be NULL
- Only one primary key per table
- Automatically creates an index

### Foreign Key

- Links rows between tables
- Enforces referential integrity
- Prevents orphaned records
- Can have CASCADE, SET NULL, SET DEFAULT, or RESTRICT actions

### Unique Constraint

- Ensures all values in a column (or combination of columns) are unique
- Allows NULL values (multiple NULLs are allowed unless combined with NOT NULL)
- Can be applied to single or multiple columns

### Check Constraint

- Validates data based on a boolean expression
- Can reference multiple columns
- Enforced on INSERT and UPDATE

### Not Null Constraint

- Prevents NULL values in a column
- Can be added or removed with ALTER TABLE
- Often combined with other constraints

### Default Values

- Provides a value when none is specified
- Can be a constant, expression, or function call
- Useful for timestamps, status fields, etc.

## Best Practices

1. Always define a primary key for every table
2. Use foreign keys to maintain referential integrity
3. Add NOT NULL constraints to required fields
4. Use CHECK constraints for domain validation
5. Set appropriate default values for common fields
6. Use meaningful constraint names for easier maintenance
7. Consider the performance impact of constraints
8. Use CASCADE carefully with foreign keys

