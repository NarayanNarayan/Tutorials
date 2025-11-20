# PostgreSQL Functions Tutorial

This folder covers built-in functions and user-defined functions in PostgreSQL.

## Topics Covered

1. **Aggregate Functions** - COUNT, SUM, AVG, MAX, MIN, etc.
2. **String Functions** - Text manipulation functions
3. **Date Functions** - Date and time operations
4. **Math Functions** - Mathematical operations
5. **User-Defined Functions** - Creating custom functions
6. **Stored Procedures** - Procedures with transaction control

## Files

- `AggregateFunctions.sql` - Aggregate function examples
- `StringFunctions.sql` - String manipulation functions
- `DateFunctions.sql` - Date and time functions
- `MathFunctions.sql` - Mathematical functions
- `UserDefinedFunctions.sql` - Creating custom functions
- `StoredProcedures.sql` - Stored procedure examples

## Key Concepts

### Aggregate Functions

Functions that operate on a set of rows and return a single value. Used with GROUP BY.

### String Functions

Functions for manipulating text data: concatenation, substring, case conversion, pattern matching, etc.

### Date Functions

Functions for working with dates and timestamps: extraction, arithmetic, formatting, etc.

### Math Functions

Mathematical operations: rounding, absolute value, trigonometric functions, etc.

### User-Defined Functions

Custom functions created with CREATE FUNCTION. Can be written in SQL, PL/pgSQL, or other languages.

### Stored Procedures

Similar to functions but can control transactions. Created with CREATE PROCEDURE.

## Best Practices

1. Use appropriate aggregate functions for your needs
2. Leverage string functions for data cleaning
3. Use date functions for time-based calculations
4. Create reusable functions for common operations
5. Consider performance when creating user-defined functions
6. Use stored procedures for transaction control
7. Document your custom functions

