# 12 — Performance

TerminusDB's performance characteristics follow directly from its storage model:
**immutable layers**, one per commit. Understand that and the tuning advice writes
itself.

---

## Contents

1. [Why layers matter](#1-why-layers-matter)
2. [`optimize`](#2-optimize)
3. [`rollup`](#3-rollup)
4. [Measuring](#4-measuring)
5. [Write performance](#5-write-performance)
6. [Read performance](#6-read-performance)
7. [Server tuning](#7-server-tuning)
8. [A checklist](#8-a-checklist)

---

## 1. Why layers matter

Every commit appends a layer describing what changed. Reading a value means resolving it
through the chain:

```
base layer  ←  +8 docs  ←  −1 doc  ←  +1 doc  ←  … ←  main
```

Consequences:

- **Writes are cheap and never block readers.** A new layer is invisible until complete.
- **Reads get slower as the chain grows.** A thousand tiny commits means a thousand
  layers to consult.
- **Nothing is reclaimed on delete.** The data stays in older layers — that is what
  makes history possible.
- **Branching is free.** It is a pointer.

So the two big levers are: *make fewer, larger commits*, and *periodically collapse the
chain*.

## 2. `optimize`

Squashes the layer chain into a compact form:

```bash
../00-setup/tdb.sh optimize admin/example
```
```
admin/example optimized
```

Run it:

- after a bulk import;
- after a migration that rewrote every document;
- after deleting a lot of data, to actually reclaim the space;
- on a schedule, for a database with steady write traffic.

It also works on the server's own databases, which grow quietly over time:

```bash
../00-setup/tdb.sh optimize _system
../00-setup/tdb.sh optimize admin/example/_meta
```

`optimize` does not change what queries return, and history is preserved — you are
compacting representation, not discarding commits.

> On a small database you may see no size change at all. The tutorial dataset reports
> 30730 bytes before and after: with only a handful of layers there is nothing to
> reclaim. The wins appear at scale, after churn.

The image also ships an **auto-optimize plugin**, which announces itself in the logs on
every CLI invocation:

```
[INFO] auto-optimize plugin loaded: probabilistic GC (1%) and optimization (10%) enabled
```

It opportunistically optimizes a fraction of operations, so a healthy server partly
maintains itself. Explicit `optimize` after a big job is still worthwhile.

## 3. `rollup`

```bash
../00-setup/tdb.sh rollup admin/example
```
```
Rollup performed
```

`rollup` builds a **materialised view of the current commit** so reads do not walk the
delta chain. `optimize` reorganises storage; `rollup` precomputes the present. Use it on
a branch that is read constantly and written rarely — a published dataset, a reporting
branch.

## 4. Measuring

Two WOQL built-ins, both taking a **resource path**:

```bash
../00-setup/tdb.sh query admin/example "size('admin/example', S)"
# 30730^^xsd:decimal   (bytes)

../00-setup/tdb.sh query admin/example "triple_count('admin/example', N)"
# 763^^xsd:decimal
```

Passing a graph name like `"instance"` instead of a resource path fails with
`Badly formed ast`.

Watch layer growth over time — a database whose `size` climbs much faster than its
`triple_count` is accumulating churn and wants an `optimize`.

Turn on query logging while tuning:

```yaml
environment:
  TERMINUSDB_LOG_LEVEL: debug
```

## 5. Write performance

**Batch.** This is the whole game. One request with 10,000 documents is one commit and
one layer:

```bash
curl -s -u admin:root -X POST \
  "http://localhost:6363/api/document/admin/example?author=import&message=bulk" \
  -H 'Content-Type: application/json' --data-binary @big.json
```

10,000 requests of one document each is 10,000 layers and will be orders of magnitude
slower — and leaves the database needing an `optimize` afterwards.

**Use `@capture`/`@ref`** so a graph of interlinked documents loads in one pass instead
of insert-then-link round trips. See [03-documents §4](../03-documents/#4-id-capture).

**Import on a branch,** verify, then merge. Bad imports never touch `main`, and you can
delete the branch instead of undoing anything.

**`full_replace=true`** beats delete-then-insert for wholesale reloads: one commit
instead of two, and no intermediate state.

**Prefer `Set` over `List`.** A `List` allocates a `Cons` node per element; a `Set` is
plain repeated triples. Only pay for ordering when you need it.

**Retries.** Concurrent writers to the same branch can collide; the server retries
internally and reports `transaction_retry_count` in the response. Persistent nonzero
values mean too much write contention on one branch — split the work, or write to
separate branches and merge.

## 6. Read performance

**Ask for less.**

```bash
# expands every subdocument
?type=Film&as_list=true

# ids only — much cheaper for bulk export
?type=Film&as_list=true&unfold=false
```

**Page** with `skip`/`count` (Document API) or `offset`/`limit` (GraphQL) rather than
pulling everything and slicing client-side.

**Choose the right interface.** GraphQL projects exactly the fields you name in one
round trip; the Document API always returns whole documents. For "titles of 10,000
films", GraphQL moves far less data.

**Mind `@unfoldable`.** It is convenient and it makes every read of the *referring*
class heavier. Use it for small value-like classes, not for large ones.

**Order deliberately in WOQL.** The planner reorders (`--optimize true` by default), but
it needs a generator for every variable. Bind with a `triple`/`isa` before you filter.

**`rollup` read-heavy branches**, as above.

**Pin hot databases in memory:**

```yaml
environment:
  TERMINUSDB_PINNED_DATABASES: "admin/example"
  TERMINUSDB_LRU_CACHE_SIZE: "2000000000"
```

## 7. Server tuning

| Variable | Effect |
|---|---|
| `TERMINUSDB_SERVER_WORKERS` | HTTP worker threads. Raise for concurrent reads. |
| `TERMINUSDB_LRU_CACHE_SIZE` | Layer cache. The highest-leverage setting on a big dataset. |
| `TERMINUSDB_PINNED_DATABASES` | Keep named databases resident. |
| `TERMINUSDB_PINNED_ORGANIZATIONS` | Same, per organization. |
| `TERMINUSDB_CACHE_EVICTION_PROBABILITY` | How aggressively cache entries are dropped. |
| `TERMINUSDB_PARALLELIZE_ENABLED` | Parallel query execution. |
| `TERMINUSDB_DOC_WORK_LIMIT` | Cap on work per document operation. |
| `TERMINUSDB_SERVER_MAX_TRANSACTION_RETRIES` | Retry budget under write contention. |

**Give Docker enough memory.** The default 2 GB on Docker Desktop is the most common
cause of "TerminusDB is slow" on Windows and macOS. Raise it in
Settings → Resources. The store is memory-mapped: RAM is what makes it fast.

Use fast local storage for the volume. Network filesystems and memory-mapped stores are
a poor combination.

## 8. A checklist

Slow writes:

1. Are you making one request per document? Batch them.
2. Are you committing per row in a loop? One commit for the batch.
3. Is `transaction_retry_count` nonzero? Reduce write contention.
4. Have you run `optimize` since the last big job?

Slow reads:

1. Is `unfold` on when you only need ids?
2. Are you fetching whole documents when GraphQL could project three fields?
3. How many layers deep is the branch? `optimize`, then `rollup`.
4. Is the Docker memory limit still 2 GB?
5. Is `TERMINUSDB_LRU_CACHE_SIZE` big enough for the working set?

Growing disk:

1. Deletes do not reclaim space. `optimize`.
2. Long-lived branches keep their layers alive. Delete merged branches.
3. `size` climbing faster than `triple_count` means churn.

**Next:** [13 — Import & export](../13-import-export/)
