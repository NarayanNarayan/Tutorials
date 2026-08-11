# 02 · Architecture & Storage

What each engine actually does with your bytes, and why that determines which queries
are fast.

## At a glance

| | LadybugDB | Neo4j | TerminusDB | PostgreSQL |
|---|---|---|---|---|
| Process model | In-process library | JVM server | HTTP server (Prolog + Rust) | Process per connection |
| Implementation | C++ | Java/Scala (JVM) | SWI-Prolog + Rust | C |
| Primary structure | Columnar property files + CSR adjacency | Fixed-size record stores | Immutable succinct triple layers | 8 KB page heap files |
| Mutability | Mutable, WAL + checkpoint | Mutable records, transaction log | **Append-only, never rewritten** | Append-new-version, `VACUUM` reclaims |
| Adjacency | CSR arrays | Doubly-linked relationship chains | Triples in a layer | B-tree lookup on FK |
| Cache | Buffer pool (~80% RAM default) | Page cache + JVM heap | Memory-mapped layers + LRU cache | `shared_buffers` + OS page cache |
| Durability | WAL, then `CHECKPOINT` | Transaction log flushed before commit returns | Layer visible only when complete | WAL, checkpointer, `fsync` |
| Compression | Columnar encoding | Minimal | Dictionary encoding + bit packing + delta | TOAST for oversized values |
| Parallelism | Multi-core within one query | Pipelined runtime; `parallel` runtime for reads | Configurable workers | Parallel query workers |

---

## PostgreSQL: heap files, B-trees and MVCC

**Physical layout.** A table is a *heap*: a sequence of 8 KB pages containing tuples in no
particular order. Indexes are separate structures pointing at tuple locations. Values too
large for a page are pushed out to a TOAST side table and compressed. There is no
clustered index in the SQL Server or MySQL sense — the heap is the table, and every index
is secondary.

**MVCC by tuple versioning.** An `UPDATE` does not modify a row. It writes a new tuple
version, marks the old one as expired at the current transaction id, and leaves it there.
Every tuple carries `xmin`/`xmax`; a snapshot decides which versions are visible. This is
why readers never block writers and writers never block readers.

The bill arrives later: dead tuples accumulate, so tables and indexes bloat, so `VACUUM`
must run to mark space reusable and advance the frozen transaction horizon. Autovacuum
handles this by default and mostly works; when it does not, table bloat and transaction
id wraparound are the classic PostgreSQL production incidents. `VACUUM FULL` genuinely
reclaims space but takes an exclusive lock.

**Index access methods.** The extensible index API is one of PostgreSQL's best ideas.
Covered in the tutorial:

| Method | Good for | Notes |
|---|---|---|
| B-tree | Equality, ranges, `ORDER BY`, prefix | Default; automatic for PK and `UNIQUE` |
| Hash | Equality only | No range support; smaller than B-tree |
| GIN | Arrays (`@>`, `&&`), JSONB (`@>`, `?`), full-text | Inverted index; read-optimised |
| GiST | Geometry, ranges (`TSRANGE`), FTS alternative | Extensible tree; write-friendlier than GIN |
| BRIN | Very large naturally-ordered tables | Stores per-block-range summaries; tiny |

(SP-GiST also exists but is not covered in the tutorial.) Partial, expression and
composite indexes are all supported, with the usual caveats: a composite index needs its
leftmost column, a partial index only helps queries matching its predicate, and an
expression index only helps if the query expression matches exactly.

**Memory and connections.** `shared_buffers` is the database's own cache, sitting in front
of the OS page cache — PostgreSQL deliberately relies on both. The awkward part is the
process-per-connection model: every connection is an OS process, so connection count is
expensive, and there is **no built-in pooler**. Production deployments put pgBouncer or
Pgpool-II in front. This is a genuine architectural wart and the tutorial says so.

**Durability.** Write-ahead log, `fsync`ed at commit, with periodic checkpoints. WAL is
also the basis for streaming physical replication and point-in-time recovery — one
mechanism serving three purposes, which is good design.

---

## Neo4j: record stores and index-free adjacency

**Physical layout.** Neo4j stores nodes, relationships and properties in separate files of
fixed-size records. Because records are fixed width, a node id is an offset: finding node
`n` is arithmetic, not a search. Each node record points to the head of its relationship
chain; each relationship record contains both endpoint ids and pointers to the next
relationship for each endpoint. Traversal is therefore a walk down a doubly-linked list
of fixed-size records.

This is **index-free adjacency**: the term is Neo4j's own, and although the tutorial in
this repository does not use the phrase, the property it names is the entire performance
argument. Following a relationship never consults an index, so its cost does not depend on
how large the graph is.

The corollary is that expanding a node costs time proportional to its *degree*. A
supernode with a million relationships is expensive to expand and, because relationship
writes lock both endpoints, expensive to write near. "Dense nodes" appear in the
tutorial's anti-pattern list for exactly this reason.

**Memory.** Two distinct pools, and confusing them is the most common Neo4j
misconfiguration:

- **Page cache** holds graph records read from disk. Ideally it holds the whole store.
  Check the hit ratio via `:sysinfo`; below ~0.9 on a steady workload means it is too
  small, and the symptom is disk I/O during traversals.
- **JVM heap** holds query execution state and transaction state. Rarely worth taking
  above 31 GB because compressed object pointers stop working. An out-of-memory error on
  a large write means the batch is too big, not that the heap is too small — the fix is
  `CALL { … } IN TRANSACTIONS` with a smaller batch.

**Durability.** Committed data goes to the transaction log before commit returns. Log
retention must be bounded (`100M size` in the tutorial's compose file) or the disk fills.

**Query execution.** A cost-based planner using cardinality estimates from sampled index
statistics, with the plan cached. Runtimes: `pipelined` (default), `slotted`,
`interpreted`, and a read-only `parallel` runtime from 5.13. `EXPLAIN` shows the plan;
`PROFILE` runs it and annotates each operator with actual rows and **db hits**, which is
the number to watch. The operator hierarchy you want to see, best to worst:
`NodeIndexSeek` → `NodeIndexSeekByRange` → `NodeIndexScan` → `NodeByLabelScan` →
`AllNodesScan` (the last is essentially always a bug).

**Analytics run elsewhere.** GDS algorithms do not run against the live store. They run
over a compressed, read-only **in-memory projection** built with
`gds.graph.project`. That projection is a snapshot: writes to the database after
projection are invisible until you re-project. It occupies memory until dropped. This is
a real architectural boundary — the transactional store and the analytical engine are
different systems that happen to ship together.

---

## LadybugDB: columns, CSR, and factorised execution

**Physical layout.** Node properties are stored **column by column**, in the DuckDB/Parquet
tradition. `RETURN p.name` for ten million people reads one column and skips the rest,
which matters a lot when the table also has a `FLOAT[256]` embedding column. (Which is
why "return the property, not the whole node" is a real optimisation here and not
pedantry — `RETURN p` reads every column including the embedding.)

Relationships are stored as **compressed sparse row** adjacency: for each source node, its
destinations occupy a contiguous run. Expanding a neighbourhood is a sequential scan of
that run — no pointer chasing, no index probe, and the hardware prefetcher does exactly
the right thing.

**Execution.** Three ideas stacked:

1. **Vectorisation** — operators process batches of values, amortising per-row
   interpretation overhead. Standard analytical-database technique.
2. **Factorisation** — the key one. Intermediate results are kept in a compressed
   factorised representation instead of a flat list of tuples. For a query joining two
   many-to-many neighbourhoods, the flat representation is the cross product; the
   factorised one is the two sets plus the fact that they combine. This is an exponential
   difference on multi-hop queries, and it is the mechanism behind the large speedups in
   the published benchmarks.
3. **Multi-core** — a single query uses many threads automatically.

**Memory.** One lever: the buffer pool, defaulting to about 80% of available memory and
settable via `-d`/`--default_bp_size` on the CLI, `buffer_pool_size=` in Python, or
`LBUG_BUFFER_POOL_SIZE` for Explorer. The tutorial names Docker Desktop's 2 GB default on
Windows and macOS as the most common cause of "LadybugDB is slow", which is worth
remembering before you tune anything else.

**Durability.** The database is a directory plus a sibling `.wal` file. Writes hit the WAL
first; `CHECKPOINT` folds the WAL into the main files. On restart the WAL replays
automatically, and `lbug -w` is the recovery escape hatch that ignores replay errors.
Backup means copying *both* the directory and the `.wal`, with the database closed —
there is no online backup because there is no server to take one.

**Indexing.** Almost none, deliberately. The primary key of each node table is indexed
automatically and is the only point-lookup path. `CREATE INDEX ON :Label(prop)` does not
exist and is not planned; the answer is that columnar scans are fast enough that a
secondary index would rarely pay for itself. Two extension-provided exceptions:

- **Full-text** (`INSTALL fts`), BM25-scored, via `CREATE_FTS_INDEX` / `QUERY_FTS_INDEX`.
- **Vector** (`INSTALL vector`), approximate nearest neighbour in sublinear time over
  fixed-length `FLOAT[n]` arrays.

Both are **not automatically maintained** — rebuild them after a bulk load — and the
extension must be `LOAD`ed in the session or writes to an indexed table fail.

**Introspection.** `CALL disk_info()`, `file_info()`, `fsm_info()`, plus `EXPLAIN` and
`PROFILE`, and the shell prints compile and execute time separately, which is genuinely
useful when a query is slow to plan rather than slow to run.

---

## TerminusDB: immutable succinct layers

This is the most unusual storage design of the four, and it explains essentially every
TerminusDB behaviour, good and bad.

**Everything is triples.** A JSON document is not stored as a document; it is decomposed
into RDF triples. A `Film` with a `cast` property becomes triples linking the film IRI to
person IRIs via `@schema:cast`. A reference to another document is an edge. Within each
commit there are two graphs — `instance` (your data) and `schema` (your types) — versioned
together in one atomic commit.

**Layers.** The store (`terminusdb-store`, Rust, v0.19.8 here) is a **succinct** data
structure: dictionary-encoded, bit-packed, and memory-mappable, so the OS page cache does
the caching. The physical unit is an **immutable layer**. A commit appends a layer holding
the additions and removals relative to its parent. Nothing already written is ever
modified. A branch is just a pointer to the newest layer; reading walks the chain back
through parents.

Everything else follows mechanically:

| Property | Because |
|---|---|
| Commits and branches are cheap | Branching writes a pointer |
| History is free | The old layers *are* the history |
| Writers never block readers | A layer appears atomically when complete |
| **Reads slow down as layers accumulate** | Every read walks the delta chain |
| **Deletes do not reclaim space** | The data is still in an older layer |
| Per-document commit loops are pathological | Each one adds a layer |

The two maintenance operations exist precisely to manage that:

- **`optimize`** compacts the layer chain and reclaims space from deletes. Query results
  are unchanged and history is preserved. Run it after bulk imports, migrations and mass
  deletes.
- **`rollup`** materialises the current commit so reads skip the delta chain entirely.
  Made for read-heavy, rarely-written branches — published datasets, reporting snapshots.

**How schema shapes storage.** The type family you choose has a direct physical cost:

| Family | Physical representation | Cost |
|---|---|---|
| `Set` | Repeated triples on one predicate | Cheapest |
| `List` | An RDF linked list of `Cons` nodes (`rdf:first`/`rdf:rest`) | Expensive to store and traverse |
| `Array` | Indexed nodes carrying `sys:index`, `sys:index2`, … | Expensive |
| `Optional` | Absent triple | Free |

"Prefer `Set` over `List`" is the tutorial's advice and it is a storage-layer fact, not a
style preference. Note also that an empty `Set` is indistinguishable from an absent
property — the key simply never comes back.

**Indexing.** There is no documented B-tree-style secondary index. What exists is
`rollup` as read acceleration, internal `sys:index` nodes that serve `Array` ordering
rather than queries, and an `/api/index` endpoint for semantic indexing that requires an
external indexer service (`TERMINUSDB_SEMANTIC_INDEXER_ENDPOINT`). For a database
positioned around knowledge graphs, this is the most surprising gap in the comparison.

**Resource paths.** Addressing is part of the architecture. The full form is
`<org>/<db>/<repo>/<type>/<name>`:

| Path | Meaning |
|---|---|
| `admin/example` | Short for `admin/example/local/branch/main` |
| `admin/example/local/branch/dev` | A named branch |
| `admin/example/local/commit/<id>` | Read-only snapshot at a commit — this is time travel |
| `admin/example/local/branch/main/schema` | The schema graph alone |
| `admin/example/local/_commits` | The commit history, itself queryable with WOQL |
| `_system` | Server database: users, roles, organisations |

Time travel needs no API because it is addressing. Every read interface accepts the same
paths.

**Memory and tuning.** `TERMINUSDB_LRU_CACHE_SIZE`, `TERMINUSDB_PINNED_DATABASES`,
`TERMINUSDB_SERVER_WORKERS`, `TERMINUSDB_PARALLELIZE_ENABLED`. Memory-mapped storage on a
network filesystem is called out as a known performance trap, as is — again — Docker
Desktop's 2 GB default.

---

## What a three-hop traversal actually does

Same question, four machines. "Starting from one person, find everyone within three hops
of `KNOWS`."

**PostgreSQL** — a recursive CTE. Level 1 joins `friendships` against the anchor row.
Level 2 joins the full `friendships` table against level 1's output. Level 3 does it
again. Each level materialises a working set and probes a B-tree once per row in it. Work
scales with table size at every level, and the planner is estimating cardinalities it
cannot know. Fine at depth 2–3 on modest data; degrades sharply beyond that.

**Neo4j** — seek the anchor node in an index, then walk relationship chains. Each hop
reads records and follows pointers. Total work is proportional to the size of the
neighbourhood visited and completely independent of how many people are in the database.
If any node on the path is a supernode, that node's expansion dominates.

**LadybugDB** — look up the anchor by primary key, then scan contiguous CSR runs, one
per level, in vectorised batches across cores, keeping the intermediate result factorised
so the second and third levels never materialise their cross product. Fastest of the four
when the intermediate results are large; roughly comparable to Neo4j when they are small,
because then there is nothing for factorisation to compress and the fixed overheads
dominate.

**TerminusDB** — resolve the anchor IRI, then follow `KNOWS` triples through the layer
chain, checking each layer for additions and removals. Correct and expressive, but the
per-hop constant is higher than the other three and it grows with the number of layers
since the last `optimize` or `rollup`.

---

## Storage footprint and the shape of growth

| | Grows with | Reclaimed by | Compression |
|---|---|---|---|
| PostgreSQL | Live rows + dead tuples + index bloat | Autovacuum (marks reusable), `VACUUM FULL` (returns to OS) | TOAST for large values |
| Neo4j | Records + property store + indexes | Store copy / `neo4j-admin` compaction | Limited |
| LadybugDB | Column files + CSR + WAL until checkpoint | `CHECKPOINT`; `EXPORT`/`IMPORT` to rebuild | Columnar encodings |
| TerminusDB | **Every commit ever made** | `optimize` only | Dictionary + bit packing + delta — very compact per triple |

TerminusDB is the interesting entry: individual layers are extremely compact thanks to
succinct encoding, but total size is monotonically non-decreasing until you compact. The
tutorial's own dataset measured 30,730 bytes for 763 triples both before and after
`optimize`, because there was nothing to reclaim yet — a useful reminder that the effect
only appears with real churn.

---

## Failure modes worth knowing

| Database | Classic production failure |
|---|---|
| PostgreSQL | Autovacuum falls behind → bloat → transaction id wraparound risk; connection exhaustion without a pooler |
| Neo4j | Page cache too small for the store → traversals hit disk; unbounded transaction log fills the volume; supernode serialises writers; `Eager` operator in a plan blows the heap |
| LadybugDB | A second process cannot open the database read-write; FTS/vector index silently stale after bulk load; Parquet `EXPORT DATABASE` fails on `DECIMAL` columns leaving a partial export |
| TerminusDB | Thousands of tiny commits → read latency collapse; deletes never reclaim space without `optimize`; live volume snapshot taken without stopping the server is inconsistent |

---

Next: [03 · Data model & schema](03-data-model-and-schema.md)
