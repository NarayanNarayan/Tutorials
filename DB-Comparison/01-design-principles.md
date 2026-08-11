# 01 · Design Principles

Every database makes one operation free and quietly charges you for everything else. The
fastest way to understand these four is to identify what each one decided to make free,
because every other difference — the query language, the schema rules, the deployment
model, the failure modes — falls out of that single decision.

| Database | Makes free | Charges for |
|---|---|---|
| PostgreSQL | Generality — one engine, one language, any shape of question | Depth. Every hop is another join |
| Neo4j | The hop. Following a relationship is a pointer dereference | Write amplification, per-entity overhead, licence |
| LadybugDB | The many-to-many join, via columnar scans and factorisation | Concurrency, flexibility, operational surface |
| TerminusDB | History. Commits, branches, diffs and merges of the whole database | Read latency as history grows, and indexing |

---

## PostgreSQL: the relation is the universal shape

PostgreSQL descends from Michael Stonebraker's POSTGRES project at Berkeley (1986),
which was itself a reaction to Ingres. The bet, inherited from Codd, is that if you can
represent data as sets of tuples and give people a closed algebra over those sets, you
can answer any question — including questions nobody anticipated when the schema was
written.

That bet has held up for forty years, and it is why PostgreSQL is the correct default.

**What follows from it:**

- **Relationships are computed, not stored.** A foreign key is a value, not a pointer.
  "Which orders belong to this customer" is answered by looking up a value in a B-tree
  at query time. This is why the model is so flexible: you can join any two columns of
  compatible type, whether or not anyone planned for it.
- **The query optimiser is the centre of the system.** Because relational algebra is
  declarative and closed under composition, the engine has enormous freedom to rewrite.
  Decades of work have gone into cost-based planning, and it is very good — right up
  until the cardinality estimates go wrong, which they eventually do on deep recursive
  plans.
- **Extensibility is a first-class design goal, not an afterthought.** POSTGRES was
  explicitly a research vehicle for user-defined types, operators, and index access
  methods. That is why PostGIS, pgvector, `pg_trgm`, TimescaleDB, Citus and Apache AGE
  can exist as extensions rather than forks. "PostgreSQL plus one extension" is a
  genuinely strong architecture, and it is the main reason to hesitate before adopting
  a specialist system.
- **MVCC with tuple versioning.** Readers never block writers and writers never block
  readers, achieved by never updating a row in place. The cost is dead tuples, which is
  why `VACUUM` exists and why it is the operational chore of running PostgreSQL.

**What it costs:** joins stack. One join is a cheap B-tree descent. Five joins is five
descents *per intermediate row*, with the planner guessing cardinalities at each level.
A variable-depth traversal must be written as a recursive CTE, which materialises a new
working set at every level and joins it against the full base table again. Cost grows
with depth *and* with total table size — not with the amount of data the answer actually
touches. That is the structural gap all three graph systems here are aiming at.

---

## Neo4j: store the relationship, don't compute it

Neo4j's founding observation is that if traversal is the dominant operation, you should
pay for it at write time instead of read time. Creating a relationship visits both
endpoint records and stitches the edge into each one's linked list of relationships. In
exchange, reading it is a pointer dereference: no index lookup, no join, no cardinality
estimate. Neo4j calls this **index-free adjacency**, and it is the whole argument.

**What follows from it:**

- **Traversal cost tracks what you touch, not what exists.** A three-hop query on a
  billion-edge graph costs the same as on a million-edge graph, provided the
  neighbourhoods are the same size. This is the single property that a relational
  engine structurally cannot match, and it is why "how deep do your queries go?" is the
  first question to ask when someone proposes a graph database.
- **You must anchor the query.** Since there is no join order to optimise your way out
  of a bad start, performance depends almost entirely on finding a small, well-indexed
  starting set and expanding from there. The Neo4j tutorial's optimisation chapter is
  largely twelve variations on this one theme.
- **The relationship is a first-class citizen with a type and properties.** Modelling
  guidance flows directly from this: if you find yourself storing a foreign key as a
  property, you have failed to use the model. Relationship *types* are the cheapest
  filter in the system, so `ACTED_IN` beats a generic `RELATED_TO` with a `kind`
  property.
- **Schema-optional, constraint-based.** Neo4j did not want to force up-front modelling,
  so structure is enforced piecemeal through uniqueness, existence, key and property-type
  constraints — several of which are Enterprise-only. The result is flexible but weaker
  than a declared schema: nothing stops a node from acquiring an unexpected property.
- **Maturity as a feature.** Fifteen years of production use bought clustering, RBAC
  down to property level, online backup, the GDS library, and APOC. This is Neo4j's real
  moat, and also where the commercial model lives.

**What it costs:** writes are heavier — an edge is stitched into two places, and creating
or deleting a relationship locks both endpoints, which is why supernodes serialise
writers. Isolation is read-committed only. The in-memory projection model for graph
algorithms means analytics run on a snapshot, not the live store. And the operational
features most teams need in production sit behind the Enterprise licence.

---

## LadybugDB: a graph database built like a column store

LadybugDB (via Kuzu, from Semih Salihoğlu's group at Waterloo) starts from a different
observation: the queries that hurt in graph workloads are not deep pointer chases, they
are **many-to-many joins whose intermediate results explode**. Index-free adjacency does
not save you there — the pointers are cheap, but there are combinatorially many of them,
and materialising every combination is what kills the query.

So the answer is not "make the hop cheap", it is "never materialise the cross product".

**What follows from it:**

- **Factorisation.** The engine keeps intermediate results in a compressed, factorised
  form rather than expanding every combination. On a query joining two many-to-many
  neighbourhoods, this is an exponential reduction, and it is the direct cause of the
  large speedups the published benchmarks show on multi-hop queries.
- **Columnar storage and vectorised execution**, borrowed wholesale from the analytical
  SQL world (DuckDB is the obvious sibling). Properties live in per-column arrays;
  operators process batches, not rows. Reading one property of ten million nodes touches
  one column.
- **CSR adjacency.** Relationships are stored as compressed sparse row indices — the
  same structure graph algorithm libraries use. Expanding a neighbourhood is a
  sequential read of a contiguous run, which is the friendliest possible access pattern
  for both cache and prefetcher.
- **A mandatory, strict schema.** Columnar storage needs to know the type and width of
  every column. This is not bureaucracy; it is what makes the storage layout possible.
  Every node table needs a primary key, every column is typed, and relationship
  multiplicity (`MANY_ONE`, `ONE_ONE`) is an enforced constraint.
- **Embedded, like SQLite.** No daemon, no port, no connection string, no auth — the
  database is a directory and the engine is a library in your process. Deployment is
  `cp -r`. This is a deliberate positioning: it wants to be the graph engine inside a
  data pipeline or a notebook, not the system of record behind a web application.
- **Interoperability over lock-in.** `ATTACH` speaks to PostgreSQL, DuckDB, SQLite,
  MySQL, Iceberg and Delta Lake; `LOAD FROM` reads Parquet and JSON directly; results
  come back as Arrow, Pandas, Polars, NetworkX or PyTorch Geometric. It expects to be
  one stage in a pipeline rather than the place data lives.

**What it costs:** a great deal. **One writer at a time**, enforced at the process level.
**No secondary indexes** — the primary key is the only point-lookup path, and that is a
deliberate choice, not a missing feature. No multiple labels per node, no relationship
keys, no uniqueness constraints beyond the PK, no spatial types, and a Cypher dialect
with real divergences from Neo4j's. No clustering, no users, no network protocol. It is
an analytical engine, and it is honest about it: the tutorial itself says it is poorly
suited to many small write transactions or frequent schema changes.

---

## TerminusDB: the database is a repository

TerminusDB's thesis is that the fundamental unit is not the row or the transaction but
the **commit**, and that a database ought to have the same relationship to its history
that a git repository has to its source code.

This is not a feature bolted onto a conventional store. It is a consequence of the
storage layer: `terminusdb-store` is a succinct, dictionary-encoded, memory-mappable RDF
triple store built out of **immutable layers**. A commit appends a layer describing
additions and removals relative to its parent. Nothing is ever rewritten.

**What follows from it:**

- **History is free because history is the storage format.** Old layers are not an audit
  log kept alongside the data; they *are* the data as it was. Time travel is not an API,
  it is a resource path — swap `branch/main` for `commit/<id>` in any read URL and every
  interface (Document API, GraphQL, WOQL) reads the past.
- **Branching costs a pointer write.** A branch is a reference to a layer. So is a tag,
  so is a commit. Branch-per-experiment, branch-per-import, branch-per-editor are all
  practical patterns rather than expensive ones.
- **Writers never block readers, structurally.** A layer becomes visible only when
  complete, so there is no torn read to protect against and no read lock to take.
- **Diff and merge are meaningful operations** on data, not just on files. You can diff
  two commits, two branches, or two documents, get a patch of `Insert`/`Delete`/`SwapValue`
  operations, and apply it elsewhere. Clone, push, pull and bundle work between servers.
- **Documents and graphs are the same thing.** A JSON document is stored as triples; a
  reference to another document is an edge. So you get document-store ergonomics (write
  JSON, read JSON, no query language needed for CRUD) over a graph substrate you can
  traverse. Three interfaces read the same data: the Document API for CRUD, GraphQL for
  app-facing reads, WOQL (Datalog) when the question is genuinely a question.
- **The schema is data.** Schema classes are documents in a `schema` graph, committed
  atomically alongside the instance data they describe. A commit that changes the shape
  and the contents together is one commit, and you can diff a schema change the way you
  diff a data change. No other database here can do this.

**What it costs:** reads walk the layer chain, so **read latency degrades as commits
accumulate** — which is why `optimize` (compact the chain) and `rollup` (materialise the
current state) exist and why per-document commit loops are catastrophically slow
compared to batched writes. Deletes do not reclaim space until `optimize` runs. There
are **no conventional secondary indexes** documented at all. `apply` is a patch, not a
three-way merge, so merging requires diffing from the common ancestor yourself. Schema
validation checks shape and type but not values — no ranges, no patterns, no cross-field
rules. The Python client lags the server by two major versions and has no GraphQL
support. And the whole thing is single-node: git-style sync between servers, but no
cluster.

---

## Four answers to the same three questions

### Where does a relationship physically live?

| | Answer |
|---|---|
| PostgreSQL | As a value in a column, resolved through a B-tree at query time |
| Neo4j | As a record linked into both endpoints' relationship chains |
| LadybugDB | As an entry in a CSR adjacency array, contiguous per source node |
| TerminusDB | As a triple in a layer — an edge in the RDF graph |

### What is the unit of change?

| | Answer | Consequence |
|---|---|---|
| PostgreSQL | The transaction, over mutable tuple versions | Old versions are garbage; `VACUUM` collects them |
| Neo4j | The transaction, over mutable records | Transaction log for durability; log retention must be bounded |
| LadybugDB | The transaction, WAL then checkpoint into columnar files | Single writer keeps it simple |
| TerminusDB | The commit, appended as an immutable layer | History is permanent by default; `optimize` to reclaim |

### Who is allowed to write at once?

| | Answer |
|---|---|
| PostgreSQL | Many, concurrently, with row-level MVCC |
| Neo4j | Many, with automatic locking; one leader per database in a cluster |
| LadybugDB | Exactly one process, enforced at open time |
| TerminusDB | Many, optimistically; the server retries collisions and reports the retry count |

---

## The honest summary

These four are not four solutions to one problem. They are:

- one **general-purpose database** that is right by default and structurally weak at depth,
- two **property-graph engines** that fix depth in different ways — Neo4j by making the
  hop free and hardening the operations around it, LadybugDB by making the join cheap and
  discarding the operations entirely,
- and one **versioned document graph** that is solving a governance problem rather than a
  traversal problem, and happens to be a graph because that was the convenient substrate.

The most common mistake is comparing LadybugDB to Neo4j as if they were substitutes. They
share a query language and a data model and almost nothing else: one is a library for
analysing graphs, the other is a server for running applications on them.

The second most common mistake is reaching for any of the three graph systems when the
real requirement was three-hop queries on a few hundred thousand edges, which PostgreSQL
handles fine.

---

Next: [02 · Architecture & storage](02-architecture-and-storage.md)
