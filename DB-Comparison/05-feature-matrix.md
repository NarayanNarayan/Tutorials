# 05 · Feature Matrix

Legend: **Yes** · **No** · *Partial* · **Ent.** = Neo4j Enterprise only · *ext.* = via extension

---

## Core capabilities

| | LadybugDB | Neo4j | TerminusDB | PostgreSQL |
|---|---|---|---|---|
| ACID transactions | Yes | Yes | *Atomic commits* | Yes |
| Multi-statement transactions | Yes | Yes | **No** | Yes |
| Concurrent writers | **No** | Yes | *Optimistic, retried* | Yes |
| Declared schema | Yes | *Constraints only* | Yes | Yes |
| Value constraints (`CHECK`) | No | No | No | **Yes** |
| Referential actions on delete | *Detach* | *Detach* | **No** | **Yes** |
| Secondary indexes | **No** | Yes | **No** | Yes |
| Views / materialised views | No | No | *`rollup`* | **Yes** |
| Triggers | No | *APOC, Ent.* | No | **Yes** |
| Stored procedures / UDFs | *Macros* | *Java plugins* | No | **Yes** |
| Window functions | No | No | No | **Yes** |
| Partitioning | No | No | No | **Yes** |
| Foreign/external data access | **`ATTACH`** | No | No | **FDW** |
| Multi-tenancy (multiple DBs) | *Separate directories* | **Ent.** | Yes (orgs + DBs) | Yes |

## Graph capabilities

| | LadybugDB | Neo4j | TerminusDB | PostgreSQL |
|---|---|---|---|---|
| Native graph traversal | Yes | Yes | Yes | *Recursive CTE / AGE ext.* |
| Variable-length paths | *Bounded only* | Yes | Yes | *Hand-written* |
| Shortest path in-language | Yes | Yes | *WOQL paths* | *pgRouting ext.* |
| Properties on edges | Yes | Yes | **No** (reify) | *Join-table columns* |
| Typed edge endpoints enforced | **Yes** | No | Yes | Yes (FK) |
| Edge cardinality enforced | **Yes** | No | *Cardinality on Set* | *Via UNIQUE* |
| Multiple labels per node | **No** | **Yes** | *Via inheritance* | n/a |
| Undirected matching | Yes | Yes | *Backlinks* | n/a |
| Graph algorithm library | **Yes** (`algo`) | **Yes** (GDS) | No | *AGE / pgRouting* |
| Graph visualisation UI | Explorer | Neo4j Browser + Bloom | Dashboard | *pgAdmin, not graph-aware* |

## Indexing & search

| | LadybugDB | Neo4j | TerminusDB | PostgreSQL |
|---|---|---|---|---|
| B-tree / range | *PK only* | Yes | **No** | Yes |
| Composite | **No** | Yes | No | Yes |
| Partial | No | No | No | **Yes** |
| Expression | No | No | No | **Yes** |
| Hash | No | No | No | Yes |
| Inverted (arrays, JSON) | No | No | No | **GIN** |
| Spatial | No | Point index | No | **GiST + PostGIS** |
| Block-range for huge tables | No | No | No | **BRIN** |
| Full-text | *ext.*, BM25 | Yes, Lucene BM25 | *external indexer* | Yes, `tsvector` + GIN/GiST |
| Vector / ANN | *ext.* | Yes, HNSW (5.13+) | *external indexer* | *`pgvector` ext.* |
| Auto-maintained on write | Yes (PK) | Yes | n/a | Yes |

Two rows deserve a second look. **LadybugDB and TerminusDB both have essentially no
secondary indexing**, for opposite reasons: LadybugDB bets that columnar scans make it
unnecessary, TerminusDB simply does not have it. And LadybugDB's FTS and vector indexes
are **not auto-maintained** — they go stale after a bulk load and must be rebuilt, which
is a correctness hazard, not just a performance one.

## Analytics

| | LadybugDB | Neo4j | TerminusDB | PostgreSQL |
|---|---|---|---|---|
| Columnar / vectorised execution | **Yes** | No | No | *No (see Citus/DuckDB FDW)* |
| Parallel single query | Yes | *`parallel` runtime, reads* | *Configurable workers* | Yes |
| PageRank, Louvain, WCC, SCC, k-core | Yes | Yes (GDS) | No | *AGE* |
| Betweenness, closeness, eigenvector, HITS | *Limited* | **Yes** | No | No |
| Node embeddings (FastRP, node2vec) | No | **Yes** | No | No |
| Node similarity / KNN | *Vector index* | **Yes** | No | *pgvector* |
| Arrow / DataFrame output | **Yes** — Pandas, Polars, Arrow, NetworkX, PyTorch Geometric | *Driver-level* | No | *Via client* |
| Direct Parquet reads | **Yes** | No | No | *parquet_fdw ext.* |

## Version control & history

| | LadybugDB | Neo4j | TerminusDB | PostgreSQL |
|---|---|---|---|---|
| Commit history of the data | No | No | **Yes** | *WAL, not queryable as history* |
| Branching | No | No | **Yes** | No |
| Diff two states | No | No | **Yes** | No |
| Merge / rebase | No | No | **Yes** | No |
| Time travel to any past state | No | No | **Yes** | *PITR restores, does not query* |
| Push / pull between servers | No | No | **Yes** | *Replication, not merge* |
| Schema versioned with the data | No | No | **Yes** | No |

This block is TerminusDB's entire reason to exist, and the column is unambiguous. Note
that PostgreSQL's point-in-time recovery is not a substitute: PITR restores a whole
cluster to a moment, it does not let you *query* two moments and diff them, and it
certainly does not branch.

## Operations

| | LadybugDB | Neo4j | TerminusDB | PostgreSQL |
|---|---|---|---|---|
| Client/server protocol | **No** | Bolt + HTTP | HTTP | libpq wire protocol |
| Users & authentication | **No** (filesystem perms) | Yes | Yes | Yes |
| Role-based access control | No | **Ent.** | Yes (17 actions, orgs) | Yes |
| Row/property-level security | No | **Ent.** | No | **Yes (RLS)** |
| Online backup | No | **Ent.** | *Bundle / volume snapshot* | **Yes** |
| Point-in-time recovery | No | *From logs* | *Inherent — every commit* | **Yes** |
| Replication | No | **Ent.** | *Git-style push/pull* | **Yes, physical + logical** |
| Clustering / HA | No | **Ent.** | **No** | *Via Patroni etc.* |
| Read scale-out | No | **Ent. replicas** | *Clone to another server* | **Read replicas** |
| Horizontal sharding | No | **Ent. composite DBs** | No | *Citus ext.* |
| Connection pooling | n/a | Driver-level | HTTP | **External (pgBouncer)** |
| Metrics / monitoring | *Introspection calls* | **Ent.** Prometheus/JMX | *Logs* | `pg_stat_*`, `pg_stat_statements` |

The Neo4j column is the story here: nearly every operational feature a production system
needs is Enterprise-only. Community Edition gives you one user database, no RBAC, no
online backup, and no clustering. That is a licensing decision, not a technical one, but
it is decisive when you are choosing.

## Interoperability

| | LadybugDB | Neo4j | TerminusDB | PostgreSQL |
|---|---|---|---|---|
| Official clients | Python, Node, Java, Rust, Go, C/C++, WASM | Python, JS, Java, Go, .NET, Bolt drivers | JS (v12), Python (**v10.2.6, lags**) | Every language |
| Third-party ecosystem | Small, young | Large | Small | **Enormous** |
| CSV import | `COPY FROM` | `LOAD CSV`, `neo4j-admin import` | WOQL `Get` | `COPY` |
| CSV export | `COPY TO` | APOC | **No endpoint** | `COPY TO` |
| Parquet | **Read and write** | No | No | *ext.* |
| JSON | Read and write | *APOC* | Native | Native |
| RDF / Turtle | No | *Neosemantics plugin* | **Yes** | No |
| Attach/query other databases | **Postgres, DuckDB, SQLite, MySQL, Iceberg, Delta, Unity** | No | No | **FDW to almost anything** |
| Cloud object storage | `httpfs`, `s3`, `gcs`, `azure` | *APOC* | No | *ext.* |

---

## Exclusive features: what only one of them can do

### Only PostgreSQL

- **`CHECK` and exclusion constraints** — the only value-level integrity in the group.
- **Triggers and stored procedures** in multiple languages, including event triggers on DDL.
- **Window functions.** Ranking, running totals, `LAG`/`LEAD`. No graph database here has
  an equivalent.
- **Views and materialised views**, with concurrent refresh.
- **Table partitioning** by range, list and hash.
- **Row-level security** — policies that filter rows per user, enforced by the engine.
- **Rich index families** — partial, expression, GIN, GiST, BRIN.
- **JSONB** with containment operators and GIN indexing: a first-class semi-structured
  store inside a relational database.
- **PostGIS.** Not just "spatial support" — the reference implementation for spatial SQL.
- **Foreign data wrappers** to almost any external system.
- **Logical replication and PITR** as mature, documented, widely operated features.
- **The ecosystem.** pgvector, TimescaleDB, Citus, Apache AGE, `pg_trgm`, `pg_stat_statements`,
  and the fact that every ORM, BI tool and hosting provider already supports it.

### Only Neo4j

- **Multiple labels per node** — `(:Person:Employee:Alumni)`, with cheap label filters.
- **The GDS library.** Betweenness, closeness, eigenvector, HITS, Leiden, node2vec,
  FastRP, KNN — a genuinely comprehensive graph data science toolkit with `stream`,
  `stats`, `mutate` and `write` execution modes and memory estimation for every algorithm.
- **APOC.** Path expanders with uniqueness modes, `apoc.refactor.*` for in-place graph
  surgery, virtual nodes and relationships, `apoc.periodic.*` batching, schema inference.
- **`CALL { … } IN TRANSACTIONS`** — batched writes inside a single query, with
  `ON ERROR` handling and status reporting.
- **Property-level access control** (Enterprise) — distinguishing traverse, read and match
  privileges on labels and properties.
- **Neo4j Browser and Bloom** — visualisation that is genuinely part of the workflow.
- **Causal clustering** with read replicas.
- **Spatial `POINT` types** with real coordinate reference systems.

### Only LadybugDB

- **Embedded deployment of a graph database.** SQLite ergonomics: no server, no port, no
  credentials, database is a directory, deployment is a file copy, `:memory:` mode works.
- **Columnar + factorised execution.** The reason multi-hop many-to-many joins are fast.
- **`ATTACH`** to PostgreSQL, DuckDB, SQLite, MySQL, Iceberg, Delta Lake and Unity Catalog,
  then join those tables against graph patterns in one Cypher query. (Scan-only — there is
  no predicate pushdown guarantee.)
- **Direct Parquet and JSON reads** via `LOAD FROM`, with no import step.
- **Zero-copy analytics handoff** — `get_as_df()`, `get_as_arrow()`, `get_as_pl()`,
  `get_as_networkx()`, `get_as_torch_geometric()`. For a GNN pipeline this is the whole
  argument.
- **Enforced relationship multiplicity** as a schema constraint.
- **`CREATE MACRO`** for reusable scalar expressions.
- **Rich numeric types for a graph DB** — `INT128`, unsigned integers, `DECIMAL`,
  `STRUCT`, `MAP`, fixed-width `ARRAY`.
- **WebAssembly build** — a graph database in the browser.

### Only TerminusDB

- **Git semantics on the database itself.** Commits, branches, diff, patch, apply, reset,
  squash, rebase, clone, push, pull, fetch, bundle. Not an audit log — the actual storage
  model.
- **Time travel by URL.** Swap `branch/main` for `commit/<id>` and every interface reads
  that point in history.
- **Schema and data versioned in one atomic commit**, so a migration and the data change
  it enables are a single reviewable, diffable, revertible unit.
- **The commit graph is queryable data** at `…/local/_commits` — you can run WOQL over
  your own history.
- **Three interfaces over one dataset**: REST documents, generated GraphQL, and Datalog.
- **Auto-generated GraphQL** from the schema with no resolvers and no codegen.
- **Rich document modelling** — multiple inheritance, `@abstract`, `TaggedUnion`/`@oneOf`,
  `@subdocument`, `@unfoldable`, `Enum` classes.
- **`bundle`** — the entire database *including history* as a single portable file.
- **RDF/Turtle import and export**, being genuinely triple-based underneath.

---

## The notable gaps

Things you might reasonably expect and will not find.

| Database | Missing | Impact |
|---|---|---|
| LadybugDB | Any secondary index | Non-PK point lookups are scans |
| LadybugDB | Concurrent writers | Rules it out as an application backend |
| LadybugDB | Users, auth, network protocol | Must be wrapped in your own service |
| LadybugDB | Spatial types | No geographic queries at all |
| LadybugDB | `CALL { }` subqueries, `FOREACH`, `SET +=` | Porting Neo4j queries takes real work |
| Neo4j | Decimal type | Money must be stored as integer minor units |
| Neo4j | Maps and nested lists as property values | Flatten, promote to a node, or serialise to JSON |
| Neo4j | Repeatable-read or serializable isolation | Read-committed is the ceiling |
| Neo4j | Most operational features in Community | RBAC, backup, clustering all need Enterprise |
| TerminusDB | Secondary indexes | Selective filtering has no index to lean on |
| TerminusDB | Value constraints | Range and pattern checks live in your application |
| TerminusDB | Cascading delete | Dangling references are permitted |
| TerminusDB | Clustering, replication | Single node plus git-style sync |
| TerminusDB | CSV export, SPARQL endpoint | Format client-side; Turtle only for RDF |
| TerminusDB | A current Python client | Two majors behind, no GraphQL support |
| PostgreSQL | Cheap deep traversal | The reason the other three exist |
| PostgreSQL | Built-in connection pooling | pgBouncer or equivalent is mandatory at scale |
| PostgreSQL | Native graph algorithms | AGE and pgRouting exist but are not comparable to GDS |

---

Next: [06 · Transactions & consistency](06-transactions-and-consistency.md)
