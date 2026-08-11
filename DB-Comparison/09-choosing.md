# 09 · Choosing

## Start here

**Default to PostgreSQL.** Not because it is best at everything — it demonstrably is not —
but because the cost of being wrong is lowest. It handles relational, JSON, full-text,
spatial and vector workloads acceptably to excellently, everyone knows it, every cloud runs
it, and shallow graph queries work fine. Choose something else when you have a specific
reason, and be able to name the reason.

Three reasons are good enough on their own:

1. **Your queries traverse deeply.** Four or more hops, on millions of edges, routinely.
   This is the one PostgreSQL cannot engineer its way out of.
2. **You need the history of the data, not just the data.** Who changed what, when, what it
   looked like before, and the ability to branch and merge changes.
3. **Graph analytics is the product.** PageRank, community detection, embeddings,
   pathfinding at scale — not a query, an algorithm.

---

## Decision guide

```
Do you need database-level version control — branch, diff, merge, time-travel?
├── Yes ──────────────────────────────────────────────► TerminusDB (nothing else does this)
└── No
    │
    Are multi-hop traversals (4+) central to the workload?
    ├── No ────────────────────────────────────────────► PostgreSQL
    └── Yes
        │
        Does it back a live application — concurrent writers, users, HA?
        ├── Yes ───────────────────────────────────────► Neo4j
        │      (budget for Enterprise if you need RBAC,
        │       clustering, or online backup)
        └── No — it is analysis, a pipeline, or a batch job
               │
               Is the graph analysis join-heavy or embedded in Python?
               ├── Yes ────────────────────────────────► LadybugDB
               └── No, and you want the algorithm library ─► Neo4j + GDS
```

Two sanity checks before you act on that:

- **"4+ hops" means routinely, not occasionally.** One reporting query a week that takes
  eight seconds is not a reason to adopt a graph database.
- **If the answer is LadybugDB, confirm the single-writer rule is acceptable.** It is the
  constraint that most often disqualifies it after the decision has already been made.

---

## Worked scenarios

### 1. SaaS application backend — users, teams, projects, permissions

**PostgreSQL.** Permission checks are two or three hops, which is well inside its range.
You need concurrent writers, RLS is genuinely useful for tenant isolation, and everything
you will need next — JSON columns, full-text search, a job queue with `SKIP LOCKED` — is
already there.

### 2. Social network — friend recommendations, mutual connections, feed ranking

**Neo4j** if traversal is core to the product. Friends-of-friends with filtering is
exactly the shape it is built for, and GDS gives you recommendation algorithms for free.

But be honest about depth: if the queries are "friends of friends" (2 hops) on a few
million users, PostgreSQL with a well-indexed edge table is fine and you avoid running a
second database. Adopt Neo4j when the queries reach past three hops or when the
recommendation algorithms become the feature.

### 3. Fraud detection — transaction rings, shared identity attributes

**Neo4j** for real-time detection during a transaction: sub-second, concurrent,
transactional, and pattern matching is the natural expression of "these accounts share a
device fingerprint and a phone number."

**LadybugDB** for the batch analysis behind it — community detection over the full
transaction graph, cycle detection, feature generation for the model. This is a good
example of the two coexisting rather than competing.

### 4. Recommendation engine training / GNN feature pipeline

**LadybugDB.** Reads Parquet directly, no import step; exports straight to PyTorch
Geometric, NetworkX, Arrow, Pandas or Polars; runs in-process next to the training code;
handles multi-hop feature extraction faster than anything else here. The single-writer rule
is irrelevant because a pipeline has one writer.

### 5. Master data management with data stewardship and approvals

**TerminusDB.** Each steward works on a branch, changes are diffed and reviewed before
merging, the full provenance of every value is inherent rather than bolted on, and schema
migrations are versioned alongside the data they migrate. This is the scenario TerminusDB
was designed for, and the alternative — building change tracking, approval workflow and
audit into a PostgreSQL schema — is months of work that will still be worse.

### 6. Regulated data with a full audit trail requirement

**TerminusDB** if "show me exactly what this record looked like on 3 March and who changed
it" must be answerable from the database itself.

**PostgreSQL** if an audit table plus `pgaudit` satisfies the auditor, which it often does
and which is far less exotic operationally. Weigh the compliance requirement honestly
before adopting a niche database for it.

### 7. Knowledge graph for retrieval-augmented generation

**Neo4j** for a production RAG service: it has a real HNSW vector index, mature drivers,
and the combination — vector search to find entry points, then traverse for context — is
its documented GraphRAG pattern.

**LadybugDB** if the knowledge graph is built and queried in a Python service you control
and you want it embedded, with `FLOAT[n]` vector indexes and full-text search alongside.

**PostgreSQL + pgvector** if the "graph" part is thin and it is really vector search with
a couple of joins. Which, honestly, describes most RAG systems.

### 8. Analytics over a large existing PostgreSQL database, with graph queries

**PostgreSQL as the source of truth, LadybugDB as the analytical layer.** `ATTACH` the
Postgres database, `COPY` the tables you need into node and relationship tables, run the
graph queries, write results back. No ETL infrastructure, no second server, no sync
problem — the graph is a derived artifact you rebuild whenever you like.

### 9. Supply chain / dependency / impact analysis

**LadybugDB** if it is a periodic analysis: multi-hop reachability with a large fan-out is
its best case, and "if this supplier fails, what breaks" is a graph query with a big
intermediate result.

**Neo4j** if it must be live, queried by many users concurrently through an application.

### 10. Geospatial application

**PostgreSQL + PostGIS**, without hesitation. PostGIS is the reference implementation for
spatial SQL. Neo4j has point types with distance and bounding-box predicates, which is a
fraction of what PostGIS does. LadybugDB has no spatial types at all.

If you need spatial *and* deep traversal, keep PostGIS for the geometry and derive a graph
into LadybugDB or Neo4j for the traversal.

### 11. Content management with a complex, evolving schema

**TerminusDB** if the schema will keep changing and you want migrations reviewed and
revertible — inheritance, tagged unions and subdocuments model editorial content well, and
the generated GraphQL API is a genuine time saver.

**PostgreSQL with JSONB** if you would rather not learn WOQL, which is a defensible
position.

### 12. Embedded analytics in a desktop or CLI application

**LadybugDB**, and note it is the only candidate. It is the only one of the four that
embeds, and the WebAssembly build even puts it in a browser. If the data is not graph-
shaped, SQLite or DuckDB is the better sibling.

---

## Combining them

These systems compose better than they compete. Four patterns that work:

### PostgreSQL as source of truth + LadybugDB as graph analytics

```
Postgres (OLTP)  ──ATTACH/COPY──►  LadybugDB (rebuilt nightly)  ──►  results back to Postgres
```

The lowest-friction combination in this document. No streaming infrastructure, no dual
writes, no consistency problem: the graph is derived and disposable. If it drifts, rebuild
it. This should be the first thing you try when someone proposes adopting a graph database.

### PostgreSQL as source of truth + Neo4j as a query service

```
Postgres  ──CDC (Debezium)──►  Neo4j  ──►  application traversal queries
```

More operational weight — you now own a pipeline and a second production database — but
necessary when the traversal queries must be live rather than batch. Keep writes going to
one system only; dual writes into two databases is a consistency bug you will spend a year
on.

### TerminusDB as governed source + PostgreSQL as serving layer

```
TerminusDB (curation, review, branching)  ──publish on merge──►  Postgres (read-optimised)
```

Gets you TerminusDB's governance without exposing its read performance to end users.
Publishing on merge to `main` is a natural trigger.

### Neo4j for serving + LadybugDB for batch analytics

Export the graph, run heavy analytics in LadybugDB where they are faster and cheaper, write
scores back to Neo4j as node properties. A reasonable alternative to running GDS on the
production cluster.

**The pattern to avoid:** writing to two databases from application code. Pick one system
of record and derive everything else from it, by CDC, batch rebuild, or publish-on-commit.

---

## Migration notes

| From → To | Difficulty | Watch out for |
|---|---|---|
| PostgreSQL → Neo4j | Moderate | Row→node, table→label, FK→relationship, join table→relationship (or node if it has attributes), recursive CTE→`-[:R*]->`. Drop the FK columns; keeping them is the top anti-pattern |
| PostgreSQL → LadybugDB | **Easy** | `ATTACH` the database and `COPY` from it. Types map cleanly; the schema is already declared |
| Neo4j → LadybugDB | **Harder than it looks** | Same language, real dialect differences: multiple labels have no equivalent, `CALL { }` and `FOREACH` are gone, walk vs trail semantics change results on cyclic graphs, no secondary indexes. There is a `neo4j` extension but it is a one-shot migration tool, not a live attach |
| LadybugDB → Neo4j | Moderate | Cypher mostly ports; you gain features rather than lose them. Node tables become labels; multiplicity constraints have no equivalent and must move into the application |
| Anything → TerminusDB | Moderate | The modelling shift is the work: edges with properties must be reified, and you must choose key strategies deliberately (`Lexical` for idempotent import) |
| TerminusDB → anything | **Hard** | Nothing else has commits and branches. You can export the current state to JSON or Turtle; the history does not survive except as a `bundle` only TerminusDB can read |

---

## Anti-patterns

**Do not use PostgreSQL for** unbounded-depth traversal, real-time recommendation over deep
graphs, or graph algorithms at scale. Apache AGE gives you Cypher syntax on the relational
engine; it does not give you graph performance.

**Do not use Neo4j for** general-purpose application data that happens to have foreign keys.
If your queries are one or two joins, you are paying an operational and licensing cost for
a capability you are not using. Also: do not build on Community Edition and discover the
Enterprise boundary in your second year.

**Do not use LadybugDB for** anything with concurrent writers, anything needing
authentication or a network protocol, or as a system of record. The single-writer rule and
the absence of security are not gaps to be filled — they are the design. And do not
underestimate the missing secondary indexes: if your workload is selective lookups on
non-key columns, this is the wrong engine.

**Do not use TerminusDB for** high write throughput, latency-sensitive serving, or
workloads needing selective filtering on unindexed fields. And do not adopt it for
auditability alone if an audit table would do — the operational cost of a niche database
with a lagging Python client is real.

**Do not use any graph database because "our data is a graph."** All data is a graph. The
question is whether your *queries* traverse it. Look at the actual queries and count the
hops.

**Do not adopt a second database to fix one slow query.** Fix the query, add an index, or
denormalise. A second production database is a permanent tax on the team.

---

## Which one shines, in one line each

**PostgreSQL** shines when you need one database to do many things well, with the least
operational risk, the deepest ecosystem, and an extension for whatever you did not
anticipate.

**Neo4j** shines when connected data is the product, when traversal must be fast and live
and concurrent, and when you need the operational maturity — clustering, RBAC, backup — and
the analytics breadth of GDS around it.

**LadybugDB** shines when you need to run heavy graph analysis over large graphs from a
Python process, with no server, reading Parquet and returning DataFrames, and the queries
that used to take a second now take twenty milliseconds.

**TerminusDB** shines when the *history* of the data is as important as the data — when
curation, review, provenance, branching and time travel are requirements rather than
features, and no amount of audit tables would be as good as having them built into the
storage layer.

---

## A short honest summary

For most teams, most of the time, the answer is PostgreSQL, and the second database is a
mistake waiting to be discovered.

When PostgreSQL genuinely is not enough, the question is which of the three specialists
matches the shape of the problem — and the shapes are quite different. Neo4j is the safe
production choice with the highest licensing cost. LadybugDB is the fast analytical choice
with the highest operational limitations and the highest project risk. TerminusDB is the
only choice for a governance problem and the wrong choice for a performance one.

None of them replaces PostgreSQL. All three work well alongside it.

---

Back to the [index](README.md).
