// Locking and Deadlocks
// What Neo4j locks, when, and how to stop concurrent writers from
// deadlocking each other.
//
// Writes: creates and removes :Lock* nodes.

// ---------------------------------------------------------------------------
// What gets locked
// ---------------------------------------------------------------------------
// Neo4j takes locks automatically. There is no LOCK statement.
//
//   Writing a node property        exclusive lock on that node
//   Adding/removing a label        exclusive lock on that node
//   Creating a relationship        exclusive lock on BOTH endpoint nodes
//   Deleting a relationship        exclusive lock on both endpoints and the
//                                  relationship
//   Deleting a node                exclusive lock on the node
//   MERGE (creating)               lock on the index entry for the merge key
//   Reading                        no lock - reads never block writes and
//                                  writes never block reads
//
// Locks are held until the transaction ends. That last point is why long
// transactions cause contention: it is not the work, it is the hold time.

// Example 1: Set up two nodes to reason about
CREATE (:LockDemo {name: 'A', counter: 0}),
       (:LockDemo {name: 'B', counter: 0});

MATCH (n:LockDemo) RETURN n.name, n.counter ORDER BY n.name;

// ---------------------------------------------------------------------------
// The relationship-creation surprise
// ---------------------------------------------------------------------------
// Creating a relationship locks BOTH endpoints. That makes any node with many
// incoming writes a contention point, even when the writers are otherwise
// unrelated.

// Example 2: A "supernode" that every write touches
CREATE (:LockDemo:Hub {name: 'shared-hub'});

UNWIND range(1, 20) AS i
MATCH (hub:LockDemo:Hub {name: 'shared-hub'})
CREATE (leaf:LockDemo:Leaf {seq: i})
CREATE (leaf)-[:ATTACHED_TO]->(hub);

MATCH (hub:LockDemo:Hub)
RETURN hub.name, COUNT { (hub)<--() } AS attached;

// Twenty concurrent writers doing the above would serialize on the hub, one
// at a time, because each needs an exclusive lock on it. The fix is a
// modelling change - see 16-data-modeling for supernode strategies.

// ---------------------------------------------------------------------------
// Deadlocks
// ---------------------------------------------------------------------------
// A deadlock happens when two transactions each hold a lock the other wants:
//
//   T1: lock A ... wants B
//   T2: lock B ... wants A
//
// Neo4j detects the cycle and aborts one transaction with a
// TransientError: DeadlockDetected. The loser should retry. That is exactly
// what a driver's managed transaction does for you.

// Example 3: The shape that causes it. Run these two in separate sessions,
// interleaved, and one will die:
//
//   Session 1:                        Session 2:
//   :begin                            :begin
//   MATCH (n:LockDemo {name:'A'})     MATCH (n:LockDemo {name:'B'})
//   SET n.counter = n.counter + 1;    SET n.counter = n.counter + 1;
//                                     MATCH (n:LockDemo {name:'A'})
//   MATCH (n:LockDemo {name:'B'})     SET n.counter = n.counter + 1;
//   SET n.counter = n.counter + 1;
//   :commit                           :commit
//
// Session 1 holds A and wants B; session 2 holds B and wants A.

// Example 4: The fix - always acquire locks in a consistent order. Sorting by
// a stable key means no two transactions can hold locks in opposing order.
MATCH (n:LockDemo)
WHERE n.name IN ['A', 'B']
WITH n ORDER BY n.name              // deterministic lock order
SET n.counter = coalesce(n.counter, 0) + 1
RETURN n.name, n.counter;

// Example 5: Or touch a single node instead of two. Not always possible, but
// when it is, it removes the problem entirely.
MATCH (n:LockDemo {name: 'A'})
SET n.counter = n.counter + 1
RETURN n.name, n.counter;

// ---------------------------------------------------------------------------
// Read-then-write races
// ---------------------------------------------------------------------------

// Example 6: WRONG. Reading in one statement and writing in another leaves a
// window in which another transaction can change the value.
MATCH (n:LockDemo {name: 'A'}) RETURN n.counter;      // reads 2
// ... another transaction increments it here ...
MATCH (n:LockDemo {name: 'A'}) SET n.counter = 3;     // clobbers their write

// Example 7: RIGHT. One statement that reads and writes together takes the
// write lock before reading, so concurrent executions serialize.
MATCH (n:LockDemo {name: 'A'})
SET n.counter = n.counter + 1
RETURN n.counter;

// Example 8: When you genuinely must read, decide, then write, force the lock
// early with a dummy write. This is the Neo4j idiom for a pessimistic lock.
MATCH (n:LockDemo {name: 'B'})
SET n._lock = true                   // takes the exclusive lock now
WITH n
WHERE n.counter < 100                // decide with the lock held
SET n.counter = n.counter + 1
REMOVE n._lock
RETURN n.name, n.counter;

// ---------------------------------------------------------------------------
// MERGE and concurrency
// ---------------------------------------------------------------------------

// Example 9: Without a uniqueness constraint, two concurrent MERGEs can both
// fail to find the node and both create one. You end up with duplicates and
// no error at all.
MERGE (n:LockUnconstrained {key: 'x'}) RETURN n.key;

// Example 10: With a constraint, MERGE locks the index entry when it creates.
// The loser of the race gets a constraint violation, retries, and finds the
// winner's node. This is why the constraint matters even in a single-writer
// system - it is the only thing that makes MERGE actually idempotent.
CREATE CONSTRAINT lock_key_unique IF NOT EXISTS
FOR (n:LockConstrained) REQUIRE n.key IS UNIQUE;

CALL db.awaitIndexes(60);

MERGE (n:LockConstrained {key: 'x'})
  ON CREATE SET n.createdAt = datetime()
RETURN n.key, n.createdAt;

// Example 11: Merging in a consistent order avoids deadlocks between
// transactions that create overlapping sets of nodes
UNWIND ['delta', 'alpha', 'charlie', 'bravo'] AS key
WITH key ORDER BY key               // sort before merging
MERGE (n:LockConstrained {key: key})
RETURN collect(n.key) AS merged_in_order;

// ---------------------------------------------------------------------------
// Batching and locks
// ---------------------------------------------------------------------------

// Example 12: A batched write holds locks only for the duration of each batch,
// not the whole job. That is a second, less-discussed reason to batch: it lets
// other writers interleave.
UNWIND range(1, 200) AS i
CALL (i) {
  MERGE (n:LockBatch {seq: i})
    ON CREATE SET n.createdAt = datetime()
} IN TRANSACTIONS OF 50 ROWS;

MATCH (n:LockBatch) RETURN count(n) AS created;

// Example 13: But batches must write DISJOINT data if they run in parallel.
// Two parallel batches merging the same :Genre node will deadlock. This is the
// single most common cause of failures in apoc.periodic.iterate with
// parallel: true.

// ---------------------------------------------------------------------------
// Diagnosing contention
// ---------------------------------------------------------------------------

// Example 14: Transactions currently blocked
SHOW TRANSACTIONS
YIELD transactionId, currentQuery, status, elapsedTime, waitTime
WHERE status <> 'Running'
RETURN transactionId, status, waitTime, elapsedTime, currentQuery;

// Example 15: Long-held transactions, the usual root cause
SHOW TRANSACTIONS
YIELD transactionId, username, currentQuery, elapsedTime, status
WHERE elapsedTime > duration({seconds: 10})
RETURN transactionId, username, elapsedTime, status, currentQuery
ORDER BY elapsedTime DESC;

// Example 16: Lock acquisition timeout - how long a transaction waits before
// giving up rather than blocking forever
SHOW SETTINGS YIELD name, value
WHERE name IN ['db.lock.acquisition.timeout', 'db.transaction.timeout']
RETURN name, value;

// Example 17: Find the supernodes that concentrate lock contention
MATCH (n)
WITH n, COUNT { (n)--() } AS degree
WHERE degree > 10
RETURN labels(n) AS labels, coalesce(n.name, n.title) AS node, degree
ORDER BY degree DESC
LIMIT 10;

// Example 18: Deadlocks are logged. From the host:
//   docker exec neo4j-tutorial grep -i deadlock /logs/debug.log

// ---------------------------------------------------------------------------
// Retry
// ---------------------------------------------------------------------------
// A deadlock raises a TRANSIENT error, which means retrying is expected and
// usually succeeds - the two transactions no longer collide once one has
// finished.
//
// Drivers do this for you in managed transactions:
//
//   session.execute_write(lambda tx: tx.run(...))      # Python
//   session.executeWrite(tx => tx.run(...))            # JavaScript
//   session.executeWrite(tx -> tx.run(...))            # Java
//
// The function may run several times, so it MUST be idempotent - MERGE rather
// than CREATE, SET to an absolute value rather than incrementing an external
// counter.
//
// In Cypher itself, apoc.periodic.iterate has a retries option:
//
//   CALL apoc.periodic.iterate(
//     'MATCH (n:Thing) RETURN n',
//     'SET n.x = 1',
//     {batchSize: 1000, retries: 3}
//   );

// ---------------------------------------------------------------------------
// Rules of thumb
// ---------------------------------------------------------------------------
//   1. Keep transactions short. Lock hold time, not work done, causes contention.
//   2. Acquire locks in a deterministic order - sort before writing.
//   3. Read and write in ONE statement where possible.
//   4. Put a uniqueness constraint on every MERGE key.
//   5. Batch large writes; use parallel batches only for disjoint data.
//   6. Never do application logic or a network call inside an open transaction.
//   7. Model away supernodes - they are lock magnets.
//   8. Let the driver retry transient errors; make the work idempotent.

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
MATCH (n) WHERE n:LockDemo OR n:LockBatch OR n:LockConstrained OR n:LockUnconstrained
DETACH DELETE n;

DROP CONSTRAINT lock_key_unique IF EXISTS;

MATCH (n:LockDemo) RETURN count(n) AS remaining;
