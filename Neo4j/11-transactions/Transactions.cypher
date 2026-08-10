// Transactions
// ACID guarantees, the three transaction kinds, batching with
// CALL IN TRANSACTIONS, and monitoring.
//
// Writes: creates and removes :Tx* nodes.

// ---------------------------------------------------------------------------
// What Neo4j guarantees
// ---------------------------------------------------------------------------
// Neo4j is fully ACID:
//   Atomic       a transaction commits entirely or not at all
//   Consistent   constraints are checked at commit
//   Isolated     read-committed by default; write locks held to commit
//   Durable      committed data is on disk in the transaction log before the
//                commit returns
//
// Isolation level is READ COMMITTED. A transaction sees only committed data
// plus its own uncommitted changes. Non-repeatable reads and phantom reads are
// therefore possible - take explicit locks if you need more.

// ---------------------------------------------------------------------------
// Three kinds of transaction
// ---------------------------------------------------------------------------
//   IMPLICIT (auto-commit)   one statement, its own transaction. What
//                            cypher-shell and Browser do by default.
//   EXPLICIT                 BEGIN / COMMIT / ROLLBACK, several statements
//                            in one unit.
//   MANAGED (driver)         the driver runs your function and retries it on
//                            transient errors. The production default.

// Example 1: Implicit - each statement commits on its own
CREATE (:TxDemo {name: 'implicit', seq: 1});

MATCH (n:TxDemo) RETURN n.name, n.seq;

// ---------------------------------------------------------------------------
// Explicit transactions in cypher-shell
// ---------------------------------------------------------------------------
// :begin, :commit, and :rollback are cypher-shell commands, not Cypher. They
// are shown here as comments because a piped script runs each statement
// separately; type them in an interactive session to follow along.
//
//   docker exec -it neo4j-tutorial cypher-shell -u neo4j -p tutorialpass
//
//   neo4j> :begin
//   neo4j# CREATE (:TxDemo {name: 'explicit', seq: 2});
//   neo4j# CREATE (:TxDemo {name: 'explicit', seq: 3});
//   neo4j# MATCH (n:TxDemo) RETURN count(n);     // sees 3 - its own writes
//   neo4j# :rollback
//   neo4j> MATCH (n:TxDemo) RETURN count(n);     // back to 1
//
// Replace :rollback with :commit to keep them. In Neo4j Browser the same
// commands work in the query prompt.

// Example 2: Everything in one statement is already atomic. This either
// creates all three nodes and both relationships, or none of them.
CREATE (a:TxDemo {name: 'atomic-a'}),
       (b:TxDemo {name: 'atomic-b'}),
       (c:TxDemo {name: 'atomic-c'}),
       (a)-[:LINKS]->(b),
       (b)-[:LINKS]->(c);

MATCH (n:TxDemo) RETURN count(n) AS nodes;

// Example 3: A failure rolls the whole statement back. This one violates the
// constraint halfway through, so NEITHER node survives.
CREATE CONSTRAINT tx_demo_name IF NOT EXISTS
FOR (n:TxUnique) REQUIRE n.name IS UNIQUE;

CALL db.awaitIndexes(60);

CREATE (:TxUnique {name: 'first'});

// Uncomment: the second CREATE fails, and the first is rolled back with it.
// CREATE (:TxUnique {name: 'second'}), (:TxUnique {name: 'first'});

MATCH (n:TxUnique) RETURN n.name ORDER BY n.name;   // only 'first'

// ---------------------------------------------------------------------------
// CALL IN TRANSACTIONS - batching
// ---------------------------------------------------------------------------
// A single transaction holds all its changes in heap until commit. Past a few
// hundred thousand writes that runs out of memory. Batching splits the work
// into many small transactions.
//
// NOTE: this must run in an implicit transaction. cypher-shell does that by
// default; in Neo4j Browser prefix the statement with `:auto`.

// Example 4: Create a lot of nodes in batches of 100
UNWIND range(1, 1000) AS i
CALL {
  WITH i
  CREATE (:TxBatch {seq: i, bucket: i % 10})
} IN TRANSACTIONS OF 100 ROWS;

MATCH (n:TxBatch) RETURN count(n) AS created, min(n.seq) AS lo, max(n.seq) AS hi;

// Example 5: The Neo4j 5.23+ variable-scope syntax
UNWIND range(1001, 1500) AS i
CALL (i) {
  CREATE (:TxBatch {seq: i, bucket: i % 10})
} IN TRANSACTIONS OF 100 ROWS;

MATCH (n:TxBatch) RETURN count(n) AS total;

// Example 6: Batched update
MATCH (n:TxBatch)
CALL (n) {
  SET n.updatedAt = datetime(), n.parity = CASE WHEN n.seq % 2 = 0 THEN 'even' ELSE 'odd' END
} IN TRANSACTIONS OF 250 ROWS;

MATCH (n:TxBatch) RETURN n.parity, count(*) AS nodes ORDER BY n.parity;

// Example 7: Batched deletion - the safe way to empty a large label
MATCH (n:TxBatch)
CALL (n) {
  DETACH DELETE n
} IN TRANSACTIONS OF 500 ROWS;

MATCH (n:TxBatch) RETURN count(n) AS remaining;

// ---------------------------------------------------------------------------
// Batching is NOT atomic
// ---------------------------------------------------------------------------
// This is the critical trade-off. Each batch commits independently, so a
// failure in batch 7 leaves batches 1-6 committed. You get memory safety and
// lose all-or-nothing.
//
// Design for it: make the operation idempotent (MERGE rather than CREATE, SET
// to an absolute value rather than incrementing) so a rerun is safe.

// Example 8: ON ERROR controls what happens to a failing batch (Neo4j 5.7+)
UNWIND range(1, 100) AS i
CALL (i) {
  CREATE (:TxBatch {seq: i})
} IN TRANSACTIONS OF 10 ROWS
ON ERROR CONTINUE;

//   FAIL       (default) roll back the failing batch, abort, keep earlier batches
//   CONTINUE   skip the failing batch, keep going
//   BREAK      stop cleanly, keep everything committed so far

// Example 9: REPORT STATUS gives a row per batch describing what happened
UNWIND range(101, 200) AS i
CALL (i) {
  CREATE (:TxBatch {seq: i})
} IN TRANSACTIONS OF 25 ROWS
ON ERROR CONTINUE
REPORT STATUS AS status
RETURN status.started AS started,
       status.committed AS committed,
       status.transactionId AS tx,
       status.errorMessage AS error;

MATCH (n:TxBatch) DETACH DELETE n;

// ---------------------------------------------------------------------------
// Choosing a batch size
// ---------------------------------------------------------------------------
//   too small   transaction overhead dominates; more round trips
//   too large   heap pressure, longer lock hold times, bigger rollback
//
// Typical: 1,000-10,000 for simple property writes, 100-1,000 when each row
// does a traversal or several MERGEs. Measure with your own data - the right
// number depends on how much each row touches, not on the row count.

// Example 10: Compare batch sizes on the same work
UNWIND range(1, 2000) AS i
CALL (i) { CREATE (:TxBatch {seq: i}) } IN TRANSACTIONS OF 10 ROWS;

MATCH (n:TxBatch) DETACH DELETE n;

UNWIND range(1, 2000) AS i
CALL (i) { CREATE (:TxBatch {seq: i}) } IN TRANSACTIONS OF 1000 ROWS;

MATCH (n:TxBatch) DETACH DELETE n;

// ---------------------------------------------------------------------------
// Concurrent transactions
// ---------------------------------------------------------------------------
// Read committed means a long-running read can observe changes committed by
// another transaction partway through. If you need a consistent snapshot
// across several statements, use one explicit transaction.

// Example 11: The lost-update problem. Two transactions both read a counter,
// both increment it, and one increment vanishes.
//
//   T1: MATCH (c:Counter) RETURN c.value      // 10
//   T2: MATCH (c:Counter) RETURN c.value      // 10
//   T1: MATCH (c:Counter) SET c.value = 11
//   T2: MATCH (c:Counter) SET c.value = 11    // should have been 12
//
// The fix is to make the write itself atomic rather than read-then-write:
CREATE (:TxCounter {name: 'hits', value: 0});

MATCH (c:TxCounter {name: 'hits'})
SET c.value = c.value + 1
RETURN c.value;

// SET c.value = c.value + 1 takes a write lock on the node before reading it,
// so concurrent executions serialize correctly. A read in one statement
// followed by a write in another does not.

// ---------------------------------------------------------------------------
// Monitoring
// ---------------------------------------------------------------------------

// Example 12: What is running now
SHOW TRANSACTIONS
YIELD transactionId, username, currentQuery, elapsedTime, status,
      outerTransactionId, database
RETURN transactionId, username, currentQuery, elapsedTime, status, database;

// Example 13: Long-running transactions
SHOW TRANSACTIONS
YIELD transactionId, currentQuery, elapsedTime, status
WHERE elapsedTime > duration({seconds: 5})
RETURN transactionId, currentQuery, elapsedTime, status;

// Example 14: Terminate one
//   TERMINATE TRANSACTION 'neo4j-transaction-42';
//
// Or several:
//   TERMINATE TRANSACTIONS 'neo4j-transaction-42', 'neo4j-transaction-43';

// Example 15: Terminate everything a user is running (Enterprise RBAC applies)
//   SHOW TRANSACTIONS
//   YIELD transactionId, username
//   WHERE username = 'batchjob'
//   TERMINATE TRANSACTIONS transactionId;

// Example 16: Timeouts
SHOW SETTINGS YIELD name, value
WHERE name IN ['db.transaction.timeout', 'db.lock.acquisition.timeout',
               'db.transaction.concurrent.maximum']
RETURN name, value;

// db.transaction.timeout kills a transaction that runs too long. Set it in
// docker-compose.yml as NEO4J_db_transaction_timeout. A per-query timeout is
// set by the driver, not in Cypher.

// ---------------------------------------------------------------------------
// Transaction memory
// ---------------------------------------------------------------------------

// Example 17: The limits that stop one query from taking the server down
SHOW SETTINGS YIELD name, value
WHERE name CONTAINS 'memory.transaction'
RETURN name, value ORDER BY name;

// db.memory.transaction.max          per-transaction cap
// db.memory.transaction.total.max    cap across all transactions on a database
// dbms.memory.transaction.total.max  cap across the whole DBMS
//
// A transaction exceeding its cap fails with a clear error instead of
// triggering a JVM OutOfMemoryError that takes the process with it. Set these.

// ---------------------------------------------------------------------------
// Driver-side transactions
// ---------------------------------------------------------------------------
// In application code, prefer MANAGED transactions. The driver retries the
// whole function on transient errors - deadlocks, leader switches - which is
// the behaviour you want and is tedious to write by hand.
//
//   Python:
//     with driver.session(database='neo4j') as session:
//         result = session.execute_write(
//             lambda tx: tx.run('MERGE (p:Person {name: $n})', n=name).consume()
//         )
//
//   JavaScript:
//     const session = driver.session({database: 'neo4j'})
//     await session.executeWrite(tx =>
//       tx.run('MERGE (p:Person {name: $n})', {n: name}))
//
// The function may run more than once, so it must be idempotent. See
// 15-drivers for full examples.

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
MATCH (n) WHERE n:TxDemo OR n:TxBatch OR n:TxCounter OR n:TxUnique DETACH DELETE n;

DROP CONSTRAINT tx_demo_name IF EXISTS;

MATCH (n:TxDemo) RETURN count(n) AS remaining;
