# Transactions

ACID guarantees, batching large writes, and keeping concurrent writers from deadlocking.

## Prerequisites

The container is running. Files here create nodes under `:Tx*` / `:Lock*` labels and delete them
at the end.

## Topics Covered

1. **Transactions** - the three transaction kinds, `CALL IN TRANSACTIONS`, monitoring, memory
2. **Locking and Deadlocks** - what gets locked, why deadlocks happen, and how to avoid them

## Files

- `Transactions.cypher` - implicit/explicit/managed transactions, batching, timeouts
- `LockingAndDeadlocks.cypher` - lock semantics, races, contention diagnosis

## Key Concepts

### Guarantees

Neo4j is fully ACID. Isolation is **READ COMMITTED**: a transaction sees committed data plus its
own uncommitted changes. Non-repeatable reads and phantoms are possible - if you need more, hold
one explicit transaction or take an explicit lock.

### Three Kinds of Transaction

| Kind | How | Use |
| --- | --- | --- |
| Implicit (auto-commit) | one statement | ad-hoc queries, `CALL IN TRANSACTIONS` |
| Explicit | `:begin` / `:commit` / `:rollback` | several statements as one unit |
| Managed | `session.executeWrite(...)` | **production default** - the driver retries |

Managed transactions retry the whole function on transient errors, which means the function may
run more than once and **must be idempotent**.

### Batching

```cypher
MATCH (n:Thing)
CALL (n) { DETACH DELETE n } IN TRANSACTIONS OF 1000 ROWS
ON ERROR CONTINUE
REPORT STATUS AS status
```

- `USING PERIODIC COMMIT` was removed in Neo4j 5; this replaces it
- Must run in an implicit transaction - `cypher-shell` does that; **Browser needs `:auto`**
- `ON ERROR`: `FAIL` (default), `CONTINUE`, `BREAK`
- `REPORT STATUS AS x` yields a row per batch with `started`, `committed`, `errorMessage`

**Batching trades atomicity for memory safety.** Each batch commits independently, so a failure
in batch 7 leaves batches 1-6 committed. Design the operation to be idempotent so a rerun is
safe: `MERGE` not `CREATE`, `SET x = <absolute>` not `SET x = x + 1`.

### Batch Size

| Size | Problem |
| --- | --- |
| Too small | transaction overhead dominates |
| Too large | heap pressure, long lock holds, expensive rollback |

Typical: 1,000-10,000 for simple property writes, 100-1,000 when each row does traversals or
several `MERGE`s. It depends on how much each row *touches*, not on the row count.

### What Gets Locked

| Operation | Locks |
| --- | --- |
| Write a property / label | that node, exclusively |
| Create or delete a relationship | **both** endpoint nodes |
| Delete a node | that node |
| `MERGE` that creates | the index entry for the merge key |
| Any read | nothing - reads never block writes |

Locks are held until the transaction ends. Contention is caused by **hold time**, not by the
amount of work.

The endpoint-locking rule is why supernodes hurt: every writer attaching to a hub serializes on
it.

### Deadlocks

Two transactions each holding a lock the other wants. Neo4j detects the cycle and aborts one with
a `TransientError: DeadlockDetected`. The loser should retry - and a managed transaction does.

Prevention:

1. **Deterministic lock order** - `WITH n ORDER BY n.key` before writing
2. **Read and write in one statement** - `SET n.c = n.c + 1` takes the lock before reading
3. **Short transactions**
4. **Disjoint parallel batches** - two parallel batches `MERGE`-ing the same node will deadlock

### The Lost-Update Race

```cypher
-- WRONG: a window between the read and the write
MATCH (c:Counter) RETURN c.value;      -- 10
MATCH (c:Counter) SET c.value = 11;    -- another writer's increment is lost

-- RIGHT: one statement takes the write lock before reading
MATCH (c:Counter) SET c.value = c.value + 1 RETURN c.value;
```

When you genuinely must read, decide, then write, force the lock early with a dummy write:

```cypher
MATCH (n:Account {id: $id})
SET n._lock = true          -- exclusive lock acquired here
WITH n WHERE n.balance >= $amount
SET n.balance = n.balance - $amount
REMOVE n._lock
```

### MERGE Needs a Constraint

Without a uniqueness constraint, two concurrent `MERGE`s can both fail to find the node and both
create one - duplicates, no error. With the constraint, `MERGE` locks the index entry, the loser
gets a violation, retries, and finds the winner's node. **The constraint is what makes `MERGE`
idempotent.**

### Monitoring

```cypher
SHOW TRANSACTIONS YIELD transactionId, currentQuery, elapsedTime, status, waitTime;
TERMINATE TRANSACTION 'neo4j-transaction-42';
```

### Memory Limits

| Setting | Caps |
| --- | --- |
| `db.memory.transaction.max` | one transaction |
| `db.memory.transaction.total.max` | all transactions on a database |
| `dbms.memory.transaction.total.max` | the whole DBMS |

Set these. A transaction exceeding a cap fails with a clear error instead of triggering a JVM
`OutOfMemoryError` that takes the process down with it.

## Best Practices

1. Keep transactions short - hold time is what causes contention
2. Use managed transactions in application code and make the work idempotent
3. Batch anything above ~100k writes with `CALL { } IN TRANSACTIONS`
4. Remember batched writes are not atomic - design for partial completion
5. Sort before writing so lock acquisition order is deterministic
6. Read and write in a single statement wherever possible
7. Put a uniqueness constraint on every `MERGE` key
8. Never do application logic or a network call inside an open transaction
9. Set the transaction memory caps rather than relying on the JVM
10. Model away supernodes - they concentrate lock contention

## Next

[`../12-procedures-apoc/`](../12-procedures-apoc/) - built-in procedures and the APOC library.
