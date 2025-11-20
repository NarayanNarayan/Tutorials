# PostgreSQL Transactions Tutorial

This folder covers transaction management in PostgreSQL.

## Topics Covered

1. **Basic Transactions** - BEGIN, COMMIT, ROLLBACK
2. **Isolation Levels** - Transaction isolation levels
3. **Savepoints** - Nested transactions
4. **Locking** - Row and table locking
5. **Deadlocks** - Understanding and preventing deadlocks

## Files

- `BasicTransactions.sql` - Basic transaction examples
- `IsolationLevels.sql` - Isolation level examples
- `Savepoints.sql` - Savepoint examples
- `Locking.sql` - Locking examples
- `Deadlocks.sql` - Deadlock examples

## Key Concepts

### Transactions

A sequence of database operations that are executed as a single unit. Either all succeed or all fail.

### ACID Properties

- Atomicity: All or nothing
- Consistency: Database remains consistent
- Isolation: Transactions don't interfere
- Durability: Committed changes persist

### Isolation Levels

Control how transactions interact with each other. PostgreSQL supports: READ UNCOMMITTED, READ COMMITTED, REPEATABLE READ, SERIALIZABLE.

### Savepoints

Points within a transaction that can be rolled back to, allowing partial rollbacks.

### Locking

Mechanism to control concurrent access to data. Prevents conflicts between transactions.

### Deadlocks

Situations where two or more transactions are waiting for each other to release locks.

## Best Practices

1. Keep transactions short
2. Use appropriate isolation levels
3. Handle deadlocks gracefully
4. Use savepoints for complex operations
5. Understand locking behavior
6. Test transaction logic thoroughly
7. Monitor for deadlocks

