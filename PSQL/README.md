# PostgreSQL Tutorial - Complete Guide

Welcome to the comprehensive PostgreSQL tutorial covering all major features and concepts of the PostgreSQL database management system.

## Table of Contents

1. [Basics](#01-basics) - Data types, CREATE TABLE, INSERT, SELECT, UPDATE, DELETE, operators
2. [Constraints](#02-constraints) - Primary keys, foreign keys, unique, check, not null, default values
3. [Indexes](#03-indexes) - Basic, composite, unique, partial, expression indexes, and index types
4. [Joins](#04-joins) - Inner, left, right, full outer, cross, and self joins
5. [Subqueries & CTEs](#05-subqueries-ctes) - Scalar, correlated, EXISTS subqueries, CTEs, recursive CTEs, window functions
6. [Functions](#06-functions) - Aggregate, string, date, math functions, user-defined functions, stored procedures
7. [Advanced Data Types](#07-advanced-data-types) - Arrays, JSON/JSONB, hstore, UUID, range types, composite types
8. [Triggers](#08-triggers) - Before, after, instead of triggers, trigger functions, event triggers
9. [Views](#09-views) - Simple views, materialized views, updatable views, view security
10. [Transactions](#10-transactions) - Basic transactions, isolation levels, savepoints, locking, deadlocks
11. [Performance](#11-performance) - Query optimization, EXPLAIN ANALYZE, VACUUM, partitioning, connection pooling
12. [Security](#12-security) - Users, roles, permissions, row-level security, encryption, audit logging
13. [Full-Text Search](#13-full-text-search) - Text search basics, GIN indexes, GiST indexes, ranking and relevance
14. [Extensions](#14-extensions) - PostGIS, pg_trgm, hstore, and other popular extensions
15. [Backup & Recovery](#15-backup-recovery) - Backup methods, restore methods, point-in-time recovery, replication

## Prerequisites

- PostgreSQL 14 or higher recommended (examples tested on PostgreSQL 14+)
- Basic understanding of SQL concepts
- PostgreSQL client tools (psql, pgAdmin, or any SQL client)
- A database server running PostgreSQL (local or remote)

## How to Run Examples

1. Navigate to the specific topic folder
2. Connect to your PostgreSQL database using psql or your preferred client
3. Run the SQL file: `\i filename.sql` (in psql) or execute the file in your SQL client

For example:
```bash
psql -U username -d database_name
\i 01-basics/CreateTable.sql
```

Or using psql command line:
```bash
psql -U username -d database_name -f 01-basics/CreateTable.sql
```

## Quick Reference

### Basics
- **Data Types**: INTEGER, VARCHAR, TEXT, DATE, TIMESTAMP, BOOLEAN, NUMERIC, etc.
- **CREATE TABLE**: Define table structure with columns and data types
- **INSERT**: Add new rows to tables
- **SELECT**: Query data from tables
- **UPDATE**: Modify existing rows
- **DELETE**: Remove rows from tables

### Constraints
- **PRIMARY KEY**: Uniquely identifies each row
- **FOREIGN KEY**: Enforces referential integrity
- **UNIQUE**: Ensures column values are unique
- **CHECK**: Validates data based on conditions
- **NOT NULL**: Prevents NULL values
- **DEFAULT**: Provides default values for columns

### Indexes
- **B-tree**: Default index type, good for most queries
- **Hash**: Fast equality lookups
- **GIN**: Generalized Inverted Index, for arrays and full-text search
- **GiST**: Generalized Search Tree, for geometric data and full-text search
- **BRIN**: Block Range Index, for large tables with sorted data

### Joins
- **INNER JOIN**: Returns matching rows from both tables
- **LEFT JOIN**: Returns all rows from left table and matching rows from right
- **RIGHT JOIN**: Returns all rows from right table and matching rows from left
- **FULL OUTER JOIN**: Returns all rows from both tables
- **CROSS JOIN**: Cartesian product of both tables

### Advanced Features
- **JSON/JSONB**: Store and query JSON data efficiently
- **Arrays**: Store multiple values in a single column
- **Full-Text Search**: Powerful text search capabilities
- **Window Functions**: Perform calculations across rows
- **CTEs**: Common Table Expressions for complex queries

## Learning Path

1. Start with **Basics** to understand fundamental SQL operations
2. Learn **Constraints** for data integrity
3. Explore **Indexes** for query performance
4. Master **Joins** for combining data from multiple tables
5. Learn **Subqueries & CTEs** for complex data manipulation
6. Use **Functions** for data processing and calculations
7. Check **Advanced Data Types** for PostgreSQL-specific features
8. Understand **Triggers** for automated actions
9. Study **Views** for data abstraction
10. Learn **Transactions** for data consistency
11. Optimize with **Performance** techniques
12. Secure with **Security** features
13. Explore **Full-Text Search** for text queries
14. Extend with **Extensions** for additional functionality
15. Protect data with **Backup & Recovery** strategies

## Best Practices

- Always use appropriate data types for columns
- Define primary keys for all tables
- Use foreign keys to maintain referential integrity
- Create indexes on frequently queried columns
- Use transactions for multi-step operations
- Normalize database design appropriately
- Use EXPLAIN ANALYZE to optimize queries
- Regularly VACUUM and ANALYZE tables
- Implement proper security and access controls
- Backup databases regularly
- Use parameterized queries to prevent SQL injection
- Document your database schema

## Additional Resources

- [PostgreSQL Official Documentation](https://www.postgresql.org/docs/)
- [PostgreSQL Tutorial](https://www.postgresqltutorial.com/)
- [PostgreSQL Wiki](https://wiki.postgresql.org/)
- [PostgreSQL Exercises](https://pgexercises.com/)

---

Happy Learning! 🚀

