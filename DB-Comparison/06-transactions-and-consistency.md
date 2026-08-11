# 06 · Transactions & Consistency

## Summary

| | LadybugDB | Neo4j | TerminusDB | PostgreSQL |
|---|---|---|---|---|
| Atomicity | Yes | Yes | Yes, per commit | Yes |
| Consistency (schema enforced) | Yes | *Constraints only* | Yes | Yes |
| Isolation level | **Serializable** | **Read committed** (only) | *Snapshot per commit; optimistic version check* | Read committed → **Serializable** |
| Durability | WAL + checkpoint | Transaction log before commit returns | Layer visible only when complete | WAL + `fsync` |
| Concurrency model | **One writer, many readers** | Lock-based, readers never blocked | Immutable layers, optimistic | MVCC |
| Multi-statement transactions | Yes | Yes | **No** | Yes |
| Savepoints / partial rollback | No | No | No | **Yes** |
| Deadlocks possible | No (single writer) | **Yes**, detected | No (no locks) | **Yes**, detected |
| Distributed transactions | No | *Within a cluster* | No | Two-phase commit |

Read that isolation row carefully, because the ordering is counter-intuitive. The
*embedded, single-writer* database offers the strongest isolation, and the mature
production graph server offers the weakest. Both make sense once you know why.

---

## PostgreSQL: MVCC, the reference implementation

Every statement sees a snapshot. Writers create new tuple versions rather than modifying
rows in place, so **readers never block writers and writers never block readers**. This is
the model everything else is measured against.

| Level | Prevents | Notes |
|---|---|---|
| Read uncommitted | — | **Not actually implemented** — silently behaves as read committed |
| Read committed (default) | Dirty reads | Each *statement* takes a fresh snapshot, so two statements in one transaction can see different data |
| Repeatable read | + non-repeatable reads, phantoms | Snapshot taken once per transaction; conflicting writes raise a serialization error |
| Serializable | + serialization anomalies | Serializable Snapshot Isolation; can abort transactions that would produce a non-serializable schedule |

The practical consequence of read committed being the default is that a transaction doing
`SELECT`, then deciding, then `UPDATE` has a race window. The fixes, in increasing order of
cost: do it in one statement, take a row lock with `SELECT … FOR UPDATE`, or raise the
isolation level and be ready to retry on serialization failures.

**Only PostgreSQL has savepoints.** `SAVEPOINT`/`ROLLBACK TO SAVEPOINT` lets a long
transaction undo part of its work and continue. None of the other three offer partial
rollback: in all of them a failed statement means the whole unit is gone.

**Locking** is explicit and fine-grained when you need it — `FOR UPDATE`, `FOR SHARE`,
`NOWAIT`, `SKIP LOCKED`, plus table-level modes. `SKIP LOCKED` in particular makes
PostgreSQL a perfectly good job queue, which is a use case none of the other three can
serve.

Deadlocks are detected and one transaction is aborted. Prevention is the usual: acquire
locks in a deterministic order, keep transactions short.

---

## Neo4j: ACID with read-committed only

Neo4j is fully ACID, but **read committed is the only isolation level available**. There is
no repeatable read and no serializable. Non-repeatable reads and phantoms are possible
within a transaction, and if you need stronger guarantees you must take explicit locks or
structure the work as a single statement.

For an application database this is a real limitation and it is easy to overlook, because
"ACID" gets used as if it implied serializability. It does not.

**Three transaction styles:**

| Kind | How | When |
|---|---|---|
| Implicit | Each statement auto-commits | Interactive work, single statements |
| Explicit | `:begin` / `:commit` | Multi-statement units |
| Managed | Driver `executeWrite` with automatic retry | **Production application code** |

Managed transactions retry on transient failures, which means the work must be
**idempotent**. That is not optional advice — a retried non-idempotent write duplicates
data.

**Locking is automatic and there is no `LOCK` statement.** Writing a node locks that node.
Creating or deleting a relationship locks **both endpoints**. That last rule is the origin
of the supernode problem: every write touching a high-degree node contends on the same
lock, so writers serialise. Reads never block writes.

Deadlocks are detected and one transaction fails with
`TransientError: DeadlockDetected`. Prevention: order writes deterministically with
`ORDER BY` before the write, combine read and write into one statement, keep transactions
short, and make parallel batches operate on disjoint data.

**`MERGE` needs a uniqueness constraint to be concurrency-safe.** Without one, two
concurrent `MERGE`s of the same pattern can both find nothing and both create — a duplicate
that no error reports. With the constraint, one of them fails and retries into the match
branch. This is the single most common Neo4j data-integrity bug.

**Batched writes** use `CALL { … } IN TRANSACTIONS`, which replaced the removed
`USING PERIODIC COMMIT`:

```cypher
:auto MATCH (n:Legacy)
CALL { WITH n SET n.migrated = true } IN TRANSACTIONS OF 5000 ROWS
```

Typical batch sizes are 1,000–10,000 rows for simple property writes and 100–1,000 when
each row does traversal or `MERGE`. `ON ERROR FAIL|CONTINUE|BREAK` and `REPORT STATUS` are
available. Critically, **this is not atomic across batches**: a failure halfway through
leaves earlier batches committed. That is the point — it is how you avoid the heap
exhaustion a single giant transaction would cause — but it means your migration must be
resumable.

---

## LadybugDB: serializable, because only one writer exists

The strongest isolation of the four, achieved the easy way: **exactly one writer at a
time**. Readers are never blocked, always see the last committed state, and get a
consistent snapshot for the duration of their transaction.

The constraint is enforced at the process level. One read-write opener of a database
directory; a second process attempting to open it read-write simply fails. Within a single
process you create one `Database` object and as many `Connection`s as you like — opening
the same directory as two `Database` objects in one process is explicitly warned against.

```cypher
BEGIN TRANSACTION;
CREATE (p:Person {name: 'Ada', country: 'GB'});
MATCH (p:Person {name: 'Ada'}) SET p.karma = 10;
COMMIT;
```

`BEGIN TRANSACTION READ ONLY` exists for read snapshots. Everything else auto-commits per
statement.

Two behaviours to know. A failed statement inside an explicit transaction **aborts the
transaction**, and a subsequent `ROLLBACK` then reports "No active transaction for
ROLLBACK" — confusing the first time. And auto-commit per statement is the slowest
possible write path, which matters because it is also the default.

This model is the reason LadybugDB is not an application backend. A web service has many
concurrent request handlers; only one of them can write. If you want network access from
multiple services you put an API in front of it, which is exactly what the Explorer and
`api-server` projects do.

---

## TerminusDB: commits, not transactions

TerminusDB does not have transactions in the SQL sense. It has **commits**, and the unit
is the request.

**Every write creates a commit** — a Document API call, a WOQL query that writes, a
GraphQL mutation batch. There is no way to span multiple HTTP requests in one atomic unit.
If you need several changes to land together, they must be one request.

**Atomicity** is real within that unit: a commit is atomic across both the instance and
schema graphs, a WOQL write is all-or-nothing, and a layer becomes visible only when
complete. Half-written state is not observable.

**Isolation** comes free from immutability. Readers walk a layer chain that never mutates,
so **writers never block readers** and there is no read lock anywhere in the system.

**Optimistic concurrency control** is opt-in and it is the mechanism to use for
read-modify-write:

1. Read a document; the response carries `Terminusdb-Data-Version: branch:<commit-id>`.
2. Send the write back with that header.
3. If anyone committed in between, the write **fails** rather than clobbering.

This is compare-and-swap at the branch level, and it is the right tool for concurrent
editing. Without the header, last write wins.

**Write contention** is handled by internal retry. Concurrent writers to the same branch
can collide; the server retries, and the response includes `transaction_retry_count`.
A persistently non-zero count means too much contention on one branch, and the answers are
to batch more aggressively or to give writers separate branches and merge later — which
is a genuinely elegant option no other database here offers.
`TERMINUSDB_SERVER_MAX_TRANSACTION_RETRIES` bounds the retry budget.

Note what the tutorial does *not* claim: it says "atomic" deliberately and does not use the
term ACID or name an isolation level. Treat TerminusDB as offering atomic commits with
snapshot reads and optimistic concurrency, not as offering serializability.

---

## Write patterns: the fastest way to load data into each

The ranking is different in each system, and getting it wrong costs orders of magnitude.

### PostgreSQL

1. `COPY` from a file or stream — by far the fastest
2. Multi-row `INSERT` inside one transaction
3. `INSERT … ON CONFLICT` for upserts
4. One `INSERT` per transaction — the slow path

Drop indexes before a very large load and rebuild after; run `ANALYZE` when done.

### Neo4j

1. `neo4j-admin database import` — offline, fastest, initial load only
2. `LOAD CSV` with `CALL { … } IN TRANSACTIONS`
3. `UNWIND $batch AS row CREATE …` with parameters from the driver
4. One `MERGE` per row over the network — the slow path

Create constraints **before** loading so `MERGE` has an index, then
`CALL db.resampleOutdatedIndexes()` afterwards so the planner's statistics are not stale.

### LadybugDB

1. `COPY Table FROM 'file.parquet'` — the fast path by a wide margin
2. `COPY Table FROM (LOAD FROM ext.table …)` from an attached database
3. `UNWIND $rows CREATE …` inside one explicit transaction
4. Auto-commit `CREATE` per row — pathological

Load node tables before relationship tables. Build FTS and vector indexes **after** the
load, not before. And watch `skipped_duplicate_pk_count` on `COPY`: duplicate primary keys
are **silently skipped**, not reported as errors, so a partially-loaded table can look
successful.

### TerminusDB

1. One batched Document API insert of many documents — one commit
2. `full_replace=true` for a wholesale reload
3. WOQL bulk update in a single query
4. One document per request — catastrophic

The tutorial measures 10,000 single-document requests against one batched request as
"orders of magnitude" apart, and this is not merely per-request overhead: each commit
appends a layer, so a per-document loop degrades *read* performance afterwards too. Run
`optimize` when the load finishes.

---

## Failure and recovery

| | Crash recovery | Partial rollback | Retry story |
|---|---|---|---|
| PostgreSQL | WAL replay | **Savepoints** | Application retries on serialization failure |
| Neo4j | Transaction log replay | No | Driver-managed transactions retry automatically — writes must be idempotent |
| LadybugDB | WAL replay on open; `lbug -w` ignores replay errors | No | None — single writer, so no contention to retry |
| TerminusDB | Layers are immutable, so there is nothing to repair | No | Server retries internally; reports `transaction_retry_count` |

TerminusDB has the simplest recovery story in the group, and it is a direct consequence of
append-only storage: a torn write leaves an incomplete layer that was never visible, so
there is no undo to perform.

---

## Choosing on consistency requirements alone

| Requirement | Fit |
|---|---|
| Serializable isolation for financial correctness | **PostgreSQL** (SSI). LadybugDB is serializable but single-writer |
| Many concurrent writers | **PostgreSQL**, then Neo4j |
| Multi-statement transactions across requests | **PostgreSQL**, Neo4j. Not TerminusDB |
| Partial rollback within a unit of work | **PostgreSQL** only |
| Optimistic concurrency for collaborative editing | **TerminusDB** — data-version header is purpose-built |
| Full audit trail of every change | **TerminusDB** — it is the storage model |
| Point-in-time recovery of the whole system | **PostgreSQL** (PITR) or **TerminusDB** (any commit) |
| Job queue semantics (`SKIP LOCKED`) | **PostgreSQL** only |
| Write throughput above a few thousand per second | **PostgreSQL**, then Neo4j |
| Bulk analytical loads, single writer acceptable | **LadybugDB** |

---

Next: [07 · Performance](07-performance.md)
