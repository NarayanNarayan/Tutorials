# 13 — Transactions & concurrency

LadybugDB provides **serializable ACID transactions** with a single-writer model.

---

## 1. Auto-commit

Every statement runs in its own transaction unless you open one. This is why loading
thousands of rows with individual `CREATE`s is slow — it is thousands of transactions.

## 2. Explicit transactions

```cypher
BEGIN TRANSACTION;
CREATE (:Package {name: 'keep-pkg', language: 'Zig', downloads: 2,
                  released: date('2026-01-02'), stars: 1,
                  description: 'kept', embedding: [0.0,0.0,0.0,0.0]});
COMMIT;

MATCH (k:Package {name: 'keep-pkg'}) RETURN count(*) AS after_commit;
```
```
┌──────────────┐
│ after_commit │
├──────────────┤
│ 1            │
└──────────────┘
```

And rolling back:

```cypher
BEGIN TRANSACTION;
CREATE (:Package {name: 'temp-pkg', …});
MATCH (k:Package {name: 'temp-pkg'}) RETURN count(*) AS inside_txn;   -- 1
ROLLBACK;
MATCH (k:Package {name: 'temp-pkg'}) RETURN count(*) AS after_rollback;  -- 0
```
```
┌────────────┐        ┌────────────────┐
│ inside_txn │        │ after_rollback │
├────────────┤        ├────────────────┤
│ 1          │        │ 0              │
└────────────┘        └────────────────┘
```

Your own uncommitted writes are visible inside the transaction, and vanish on rollback.
Both verified.

| Statement | Effect |
|---|---|
| `BEGIN TRANSACTION` | Start a read-write transaction |
| `BEGIN TRANSACTION READ ONLY` | Start a read-only transaction |
| `COMMIT` | Make changes durable |
| `ROLLBACK` | Discard them |

> If a statement inside a transaction errors, the transaction is aborted. A later
> `ROLLBACK` then reports `No active transaction for ROLLBACK.` — that message means
> the failure already happened, not that rollback is broken.

## 3. Batching writes

The single most effective performance habit:

```cypher
BEGIN TRANSACTION;
CREATE (:Person {name: 'A', …});
CREATE (:Person {name: 'B', …});
CREATE (:Person {name: 'C', …});
COMMIT;
```

One transaction, one commit, one fsync. For genuinely large loads use
[`COPY`](../11-import-export/), which is faster still.

Balance batch size against memory: an enormous transaction holds its changes until
commit. Tens of thousands of rows per batch is a reasonable starting point.

## 4. One writer, many readers

This is the rule that shapes deployment:

- **One** write transaction at a time, across the whole database.
- **Many** concurrent readers.
- Readers are not blocked by the writer — they see the last committed state.

Two processes both opening read-write means the second fails to open. This is why the
tutorial's Explorer runs `READ_ONLY`; flip it to `READ_WRITE` and your shell is locked
out.

Open read-only explicitly when you only need to read:

```bash
./lbug.sh -r
```

```python
db = ladybug.Database("/data/tutorial.lbdb", read_only=True)
```

## 5. Concurrency inside a process

Within one process, create one `Database` and share it across `Connection` objects:

```python
db = ladybug.Database("/data/tutorial.lbdb")
c1 = ladybug.Connection(db)
c2 = ladybug.Connection(db)
```

Connections are independent transaction contexts; the engine parallelises a single
query across cores by itself. Do **not** open the same directory as two separate
`Database` objects in the same process.

There is an `AsyncConnection` in the Python client for async frameworks.

## 6. Isolation

Serializable — the strongest level. With a single writer this is easy to reason about:
your transaction sees a consistent snapshot, and nothing changes underneath it.

## 7. Durability and the WAL

Writes go to a write-ahead log (`tutorial.lbdb.wal`) and are checkpointed into the
main files.

```cypher
CHECKPOINT;
```

forces one. On restart the WAL is replayed automatically; `lbug -w` ignores replay
errors, which is a recovery tool rather than something to run routinely.

Back up **both** the database directory and its `.wal`, with the database closed.

## 8. Patterns

**A writer service plus reader clients.** One process holds the write connection;
everything else opens read-only. Simple and matches the engine.

**Batch ETL then read-only.** Load with a single writer, then serve reads from many
read-only openers.

**Never**: two services both opening read-write and hoping. The second will fail.

## Gotchas

| Gotcha | Detail |
|---|---|
| `No active transaction for ROLLBACK` | An earlier statement failed and aborted it. |
| Cannot open the database | Another process holds the write lock. |
| Slow inserts | Auto-commit per statement. Batch, or `COPY`. |
| Explorer blocks the shell | It is `READ_WRITE`. Use `READ_ONLY`. |
| Backup missing recent writes | Copy the `.wal` too, with the database closed. |

**Next:** [14 — Clients](../14-clients/)
