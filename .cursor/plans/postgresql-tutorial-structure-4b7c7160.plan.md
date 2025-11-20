<!-- 4b7c7160-7c7e-488f-96bc-37c265e50cbf e9659bd3-daff-4e8d-ade0-3cb946a6f0ec -->
# PostgreSQL Tutorial Structure

## Organization Strategy

Create a well-organized tutorial structure with:

- **Topic-based folders** for each major PostgreSQL concept area
- **SQL source files** (.sql) with working, executable examples
- **Markdown documentation** (.md) explaining concepts, best practices, and usage
- **Main README.md** providing navigation and overview

## File Structure

```
PSQL/
├── README.md (main navigation)
├── 01-basics/
│   ├── README.md
│   ├── DataTypes.sql
│   ├── CreateTable.sql
│   ├── InsertData.sql
│   ├── SelectQueries.sql
│   ├── UpdateDelete.sql
│   └── Operators.sql
├── 02-constraints/
│   ├── README.md
│   ├── PrimaryKey.sql
│   ├── ForeignKey.sql
│   ├── UniqueConstraint.sql
│   ├── CheckConstraint.sql
│   ├── NotNullConstraint.sql
│   └── DefaultValues.sql
├── 03-indexes/
│   ├── README.md
│   ├── BasicIndexes.sql
│   ├── CompositeIndexes.sql
│   ├── UniqueIndexes.sql
│   ├── PartialIndexes.sql
│   ├── ExpressionIndexes.sql
│   └── IndexTypes.sql
├── 04-joins/
│   ├── README.md
│   ├── InnerJoin.sql
│   ├── LeftJoin.sql
│   ├── RightJoin.sql
│   ├── FullOuterJoin.sql
│   ├── CrossJoin.sql
│   └── SelfJoin.sql
├── 05-subqueries-ctes/
│   ├── README.md
│   ├── ScalarSubqueries.sql
│   ├── CorrelatedSubqueries.sql
│   ├── ExistsSubqueries.sql
│   ├── CommonTableExpressions.sql
│   ├── RecursiveCTEs.sql
│   └── WindowFunctions.sql
├── 06-functions/
│   ├── README.md
│   ├── AggregateFunctions.sql
│   ├── StringFunctions.sql
│   ├── DateFunctions.sql
│   ├── MathFunctions.sql
│   ├── UserDefinedFunctions.sql
│   └── StoredProcedures.sql
├── 07-advanced-data-types/
│   ├── README.md
│   ├── Arrays.sql
│   ├── JSONJSONB.sql
│   ├── Hstore.sql
│   ├── UUID.sql
│   ├── RangeTypes.sql
│   └── CompositeTypes.sql
├── 08-triggers/
│   ├── README.md
│   ├── BeforeTriggers.sql
│   ├── AfterTriggers.sql
│   ├── InsteadOfTriggers.sql
│   ├── TriggerFunctions.sql
│   └── EventTriggers.sql
├── 09-views/
│   ├── README.md
│   ├── SimpleViews.sql
│   ├── MaterializedViews.sql
│   ├── UpdatableViews.sql
│   └── ViewSecurity.sql
├── 10-transactions/
│   ├── README.md
│   ├── BasicTransactions.sql
│   ├── IsolationLevels.sql
│   ├── Savepoints.sql
│   ├── Locking.sql
│   └── Deadlocks.sql
├── 11-performance/
│   ├── README.md
│   ├── QueryOptimization.sql
│   ├── ExplainAnalyze.sql
│   ├── VacuumAnalyze.sql
│   ├── Partitioning.sql
│   └── ConnectionPooling.sql
├── 12-security/
│   ├── README.md
│   ├── UsersRoles.sql
│   ├── Permissions.sql
│   ├── RowLevelSecurity.sql
│   ├── Encryption.sql
│   └── AuditLogging.sql
├── 13-full-text-search/
│   ├── README.md
│   ├── TextSearchBasics.sql
│   ├── GINIndexes.sql
│   ├── GiSTIndexes.sql
│   └── RankingRelevance.sql
├── 14-extensions/
│   ├── README.md
│   ├── PostGIS.sql
│   ├── pg_trgm.sql
│   ├── hstore.sql
│   └── PopularExtensions.sql
└── 15-backup-recovery/
    ├── README.md
    ├── BackupMethods.sql
    ├── RestoreMethods.sql
    ├── PointInTimeRecovery.sql
    └── Replication.sql
```

## Implementation Details

### Each SQL File Will Include:

- Clear comments explaining the concept
- Setup statements (CREATE TABLE, etc.) where needed
- Multiple examples showing different use cases
- Best practices and common patterns
- Error handling examples where applicable

### Each README.md Will Include:

- Overview of the topic
- Key concepts explained
- Links to example files
- Best practices
- Common pitfalls
- PostgreSQL-specific notes

### Main README.md Will Include:

- Table of contents linking to all topics
- Quick reference guide
- Prerequisites (PostgreSQL installation)
- How to run examples
- Learning path recommendations

## Coverage Details

1. **Basics**: Data types, CREATE TABLE, INSERT, SELECT, UPDATE, DELETE, operators
2. **Constraints**: All constraint types with examples
3. **Indexes**: Various index types and when to use them
4. **Joins**: All join types with practical examples
5. **Subqueries & CTEs**: Subquery types, CTEs, recursive CTEs, window functions
6. **Functions**: Built-in and user-defined functions, stored procedures
7. **Advanced Data Types**: Arrays, JSON/JSONB, hstore, UUID, ranges, composite types
8. **Triggers**: Before/after/instead of triggers, trigger functions, event triggers
9. **Views**: Simple, materialized, and updatable views
10. **Transactions**: ACID properties, isolation levels, locking, deadlocks
11. **Performance**: Query optimization, EXPLAIN ANALYZE, VACUUM, partitioning
12. **Security**: Users, roles, permissions, row-level security, encryption
13. **Full-Text Search**: PostgreSQL's powerful text search capabilities
14. **Extensions**: Popular PostgreSQL extensions (PostGIS, pg_trgm, etc.)
15. **Backup & Recovery**: Various backup methods, restore, PITR, replication

## SQL File Format

Each SQL file will follow this pattern:

- Header comments explaining the concept
- Setup statements (if needed)
- Example queries with comments
- Cleanup statements (if needed)
- Multiple examples demonstrating variations

Example structure:

```sql
-- Example: Basic SELECT queries
-- This file demonstrates various SELECT statement patterns

-- Setup: Create sample table
CREATE TABLE IF NOT EXISTS employees (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    department VARCHAR(50),
    salary DECIMAL(10, 2)
);

-- Example 1: Simple SELECT
SELECT * FROM employees;

-- Example 2: SELECT with WHERE clause
SELECT name, salary FROM employees WHERE salary > 50000;

-- ... more examples ...
```

### To-dos

- [x] Create main PSQL/README.md with table of contents, prerequisites, learning path, and quick reference
- [x] Create 01-basics folder with README.md and SQL files for data types, CREATE TABLE, INSERT, SELECT, UPDATE, DELETE, and operators
- [x] Create 02-constraints folder with README.md and SQL files covering all constraint types
- [x] Create 03-indexes folder with README.md and SQL files for various index types
- [x] Create 04-joins folder with README.md and SQL files for all join types
- [x] Create 05-subqueries-ctes folder with README.md and SQL files for subqueries, CTEs, and window functions
- [x] Create 06-functions folder with README.md and SQL files for built-in and user-defined functions
- [x] Create 07-advanced-data-types folder with README.md and SQL files for PostgreSQL-specific data types
- [x] Create 08-triggers folder with README.md and SQL files for trigger types
- [x] Create 09-views folder with README.md and SQL files for view types
- [x] Create 10-transactions folder with README.md and SQL files for transaction management
- [x] Create 11-performance folder with README.md and SQL files for optimization techniques
- [x] Create 12-security folder with README.md and SQL files for security features
- [x] Create 13-full-text-search folder with README.md and SQL files for full-text search
- [x] Create 14-extensions folder with README.md and SQL files for popular extensions
- [x] Create 15-backup-recovery folder with README.md and SQL files for backup and recovery methods