# 07 · Performance

## Read this part first

Cross-database benchmarks are the least trustworthy numbers in our industry. Almost all of
them are published by a vendor, tuned by someone who knows one system well and the other
badly, run on a dataset chosen because it flatters the sponsor, and compared against a
default configuration nobody would deploy. A 100× headline usually decomposes into a
missing index, an undersized cache, and one query that happens to hit the sponsor's
favourite optimisation.

So this document does two things. First, it explains the **cost model** of each engine —
what the fundamental operation is and how it scales — because that predicts your workload
better than anyone else's numbers. Second, it reports the published figures that have a
visible, reproducible harness behind them, including the results that are unflattering.

Where a number appears without a link, treat it as an order-of-magnitude intuition, not a
measurement.

---

## Cost models

The most useful question is: for the operation your workload is dominated by, what does
cost scale with?

| Operation | LadybugDB | Neo4j | TerminusDB | PostgreSQL |
|---|---|---|---|---|
| Point lookup by primary key | O(1)-ish, indexed | O(1)-ish, indexed | Indexed by IRI | O(log n) B-tree |
| Point lookup by non-key field | **Full column scan** | O(log n) if indexed | **Full scan** | O(log n) if indexed |
| One hop from a node | Sequential CSR run | Pointer walk, ∝ degree | Triple lookup × layer depth | B-tree probe per row |
| *k*-hop traversal, small fan-out | ∝ nodes visited | ∝ nodes visited | ∝ nodes visited × layers | **∝ table size × k** |
| *k*-hop traversal, large fan-out | **∝ factorised size** | ∝ paths materialised | ∝ paths materialised | ∝ intermediate rows, explodes |
| Aggregate over one property | **One column scan** | Read every node record | Triple scan | Heap scan, or index-only |
| Filtered scan of a large table | Vectorised column scan | Label scan + filter | Triple scan | Seq scan or index scan |
| Insert one row/node | Slow (auto-commit) | Moderate | **Very slow** (one commit) | **Fast** |
| Bulk load | **Very fast** (`COPY`) | Fast (`admin import`) | Moderate (batched) | **Very fast** (`COPY`) |
| Concurrent writes | **Serialised — one writer** | Good, endpoint locks | Optimistic with retries | **Excellent** |

Four structural facts fall out of that table:

1. **PostgreSQL's traversal cost scales with table size, not with the answer size.** This
   is the gap. Every level of a recursive CTE re-joins the base table, so a 6-hop query on
   a large table does six passes over a growing working set. The three graph engines all
   scale with the neighbourhood actually visited.
2. **LadybugDB's advantage is the fan-out case, not the depth case.** Index-free adjacency
   and CSR are both fast at following pointers; factorisation is what makes many-to-many
   joins tractable. If your traversals have small fan-out, LadybugDB and Neo4j land in the
   same place.
3. **Neither LadybugDB nor TerminusDB has a selective-filter story.** Without secondary
   indexes, `WHERE p.email = '…'` on a non-key column is a scan. LadybugDB scans fast
   (columnar, vectorised, multi-core, so a scan of ten million values is milliseconds);
   TerminusDB does not have that mitigation.
4. **TerminusDB has a variable in its cost model the others do not: layer depth.** The same
   query gets slower as commits accumulate and faster after `optimize` or `rollup`.

---

## Published benchmark: LDBC SNB, four engines

The most directly relevant public benchmark is
[prrao87/graph-benchmark-ldbc](https://github.com/prrao87/graph-benchmark-ldbc), which runs
LDBC Social Network Benchmark queries against Neo4j, Kuzu, **Ladybug** and lance-graph in
one harness. It is the only benchmark found that includes LadybugDB by name.

Versions tested: `neo4j-2025.12.1`, `kuzu-0.11.3`, `ladybug-0.15.3`. Note that the
LadybugDB tutorial in this repository uses **0.19.1**, so these numbers are already behind.

Selected results (multipliers are versus Neo4j; higher is better for the challenger):

| Query | Neo4j | Kuzu | Ladybug | Comment |
|---|---|---|---|---|
| q4 | 4.1 ms | 1.0 ms (4.0×) | 1.6 ms (2.5×) | Typical short query |
| q6 | 3.9 ms | 0.8 ms (5.0×) | 1.4 ms (2.8×) | |
| q7 | 2.2 ms | 31.1 ms (0.1×) | **50.1 ms (0.04×)** | Neo4j wins by 20× |
| q8 | 14.6 ms | 2.9 ms (5.1×) | 4.5 ms (3.2×) | |
| q13 | 9.9 ms | 50.8 ms (0.2×) | **82.8 ms (0.1×)** | Neo4j wins by 8× |
| q20 | **475.7 ms** | 11.9 ms (39.9×) | **17.0 ms (28.0×)** | The expensive-join case |
| q27 | 3.5 ms | 15.2 ms (0.2×) | 24.0 ms (0.1×) | |
| q30 | **1255.2 ms** | 158.7 ms (7.9×) | **231.9 ms (5.4×)** | The expensive-join case |

Across the 28 queries in the published excerpt:

- **Ladybug is faster on 15, slower on 12, tied on 1.**
- **Median speedup versus Neo4j: about 1.1×** — that is, on a typical query the two are
  roughly equal.
- **Total time across all queries: Neo4j ~1,859 ms, Ladybug ~531 ms (3.5×).** But remove
  just the two expensive queries (q20 and q30) and the totals invert: Neo4j ~129 ms,
  Ladybug ~282 ms. Ladybug is slower in aggregate on the other 26.
- **Ladybug 0.15.3 was consistently slower than Kuzu 0.11.3** in this harness, on
  essentially every query.

That is the honest shape of it, and it is more useful than a headline multiplier:

> On short, selective queries that already run in single-digit milliseconds, Neo4j is
> competitive and sometimes clearly better. On queries whose intermediate results explode
> — the ones taking hundreds of milliseconds to a second on Neo4j — the columnar engines
> win by 5× to 40×.

Which is exactly what the architecture predicts. Factorisation only pays when there is
something to compress. The 28× on q20 and the 0.04× on q7 are the same engine making the
same trade-off in two directions.

The practical reading: **if your slow queries are slow because of join blow-up,
LadybugDB is transformative. If your workload is thousands of small selective queries per
second, it is not, and its lack of secondary indexes will hurt.**

### Kuzu versus Neo4j on a smaller synthetic graph

The [kuzudb-study](https://github.com/prrao87/kuzudb-study) benchmark
([write-up](https://thedataquarry.com/blog/embedded-db-2/)) uses ~100K nodes and ~2.5M
edges against Neo4j Community:

| | Neo4j | Kuzu | Factor |
|---|---|---|---|
| Node ingestion | 1.85 s | 0.13 s | 14× |
| Edge ingestion | 28.79 s | 0.45 s | 64× |
| **Total ingestion** | **30.64 s** | **0.58 s** | **53×** |
| Query 5 (simple) | 0.0075 s | 0.0134 s | 0.6× |
| Query 6 (simple) | 0.0194 s | 0.0362 s | 0.5× |
| Query 8 (multi-hop) | 3.2203 s | 0.0086 s | **374×** |
| Query 9 (multi-hop) | 3.8970 s | 0.0955 s | **41×** |

Same pattern again, more extreme: Neo4j wins the trivial queries, loses the multi-hop
many-to-many queries by two orders of magnitude. The ingestion comparison is somewhat
unfair — the author notes Neo4j's fast path is `neo4j-admin import`, which was not used
because it means leaving Python — but the point stands that LadybugDB's bulk-load path is
unusually good and requires no special tooling.

For scale: the Kuzu team routinely tested on LDBC SF100 (~280M nodes, 1.7B edges), so an
embedded engine handling graphs in that range is a reasonable expectation.

---

## First-party measurement: Neo4j vs LadybugDB, identical graph

Everything above is someone else's number. This section is ours, run against the live
containers from this repository's tutorials, with the harness included so you can re-run
it: [`bench/`](bench/).

**Setup.** A deterministic synthetic graph — 20,000 nodes, 100,000 edges, out-degree
exactly 5, generated by a fixed arithmetic rule so both engines provably hold the same
graph. Neo4j 5.26 Community and LadybugDB 0.19.1, both in Docker on the same machine,
both warm (each query run twice, the second reported). The query text is identical
Cypher in both engines.

**Correctness check first.** Every query returns identical results in both engines —
5, 30, 155, 762 and 3,439 distinct nodes at 1–5 hops, average 49.5, 1,000 filtered rows.
Identical answers mean we are comparing the same work, not two different queries.

| Query | Result | Neo4j | LadybugDB | Winner |
|---|---|---|---|---|
| 1-hop | 5 | **0 ms** | 29.3 ms | Neo4j |
| 2-hop | 30 | **0 ms** | 27.5 ms | Neo4j |
| 3-hop | 155 | **1 ms** | 34.6 ms | Neo4j |
| 4-hop | 762 | **2 ms** | 40.5 ms | Neo4j |
| 5-hop | 3,439 | **4 ms** | 55.8 ms | Neo4j, 14× |
| Aggregate `avg` over 20k | 49.5 | **3 ms** | 13.7 ms | Neo4j |
| Filtered join (`val = 7`) | 1,000 | **3 ms** | 18.2 ms | Neo4j |

Bulk load of the same data: LadybugDB **0.89 s** via `COPY` from CSV, Neo4j **3.88 s**
via Cypher with `CALL … IN TRANSACTIONS`. That load comparison is not fair to Neo4j — its
fast path is `neo4j-admin import`, which was not used — but it does show that
LadybugDB's `COPY` needs no special tooling to be quick.

### Neo4j won every query. That is not a contradiction.

It is the cost model doing exactly what the table at the top of this document predicts,
and it is worth sitting with, because it cuts against the fashionable narrative:

1. **Out-degree is 5.** There is no join blow-up, so there is nothing for factorisation
   to compress. This document already says *"LadybugDB's advantage is the fan-out case,
   not the depth case"* — this measures that claim instead of asserting it. Five hops at
   degree 5 reaches 3,439 nodes; Neo4j walks 3,439 pointers and is done.
2. **The graph is tiny.** 20k nodes sits entirely in page cache for both engines.
   Columnar layout and vectorised execution are amortisation strategies, and there is
   nothing here to amortise.
3. **Compile time is a large share of LadybugDB's number.** The 5-hop query splits as
   **15.2 ms compiling, 37.3 ms executing**. Vectorised plan construction is not free,
   and at this scale it is roughly a third of the total. An application using prepared
   statements pays it once; this shell-based harness pays it per query.

The honest reading of both datasets together:

> On small graphs with low fan-out — which describes a great many real applications —
> Neo4j is not merely competitive with the columnar engines, it is **one to two orders of
> magnitude faster**. LadybugDB's published LDBC wins come specifically from queries
> whose intermediate results explode, and they are large when they come. If your graph
> fits in memory and your traversals do not fan out, the columnar engine is solving a
> problem you do not have.

That is the same conclusion the LDBC excerpt reaches from the other direction: Ladybug
was slower on 12 of 28 queries, and slower in aggregate once the two pathological queries
were removed. Two independent measurements, one shape.

### What this measurement does not show

Stated plainly, because a benchmark's limits matter more than its numbers:

- **Nothing about scale.** At 20M nodes rather than 20k, cache behaviour changes
  completely and the ranking may well invert. Columnar storage is a strategy for data
  that does not fit in memory.
- **Nothing about high fan-out.** Degree 5 is the friendly case. A social graph with
  supernodes is where factorisation earns its keep.
- **Nothing about concurrency.** Single client, single thread — so LadybugDB's
  one-writer rule never bites and Neo4j's maturity never shows.
- **It measures shell round-trips**, including compile time, not embedded library calls.
  LadybugDB called in-process from Python skips a layer this harness pays every time.
- **Two engines, not four.** TerminusDB is not a traversal engine, and PostgreSQL was not
  running; adding it fairly means modelling the same graph relationally and using a
  recursive CTE.

Which is exactly why the guidance at the end of this document is to benchmark your own
workload. This measurement took about twenty minutes and overturned the assumption it
started with.

---

## PostgreSQL versus the graph engines on traversal

There is no benchmark here worth quoting numerically — the published ones are mostly
marketing — but the structural argument is solid and the community's practical thresholds
are consistent.

A recursive CTE at level *k* joins the full edge table against level *k−1*'s working set.
Cost grows with depth **and** with total table size, and the planner is estimating
cardinalities at each level with statistics that get less reliable the deeper it goes.
Beyond about four levels the estimates are wrong often enough that plans become unstable —
the query that ran in 200 ms for six months chooses a different join order one afternoon
and takes thirty seconds.

Roughly consistent practical guidance from people who have measured it (see
[this survey of the four Postgres approaches](https://evokoa.com/blog/postgres-as-a-graph-database/)):

| Approach | Practical depth ceiling |
|---|---|
| Recursive CTE | 3–4 hops |
| pgRouting | 5–6 hops, and it is really for routing |
| Apache AGE (Cypher in Postgres) | 4–5 hops — it emulates traversal on the relational engine, so it inherits the same limits |
| A real graph engine | Depth is not the limiting factor |

Treat these as order-of-magnitude, since everything depends on fan-out and table size. The
useful conclusion is the shape: **PostgreSQL does not degrade gracefully with depth, it
falls off a cliff**, and the cliff is somewhere around 4–6 hops on millions of edges.

Note also that Apache AGE does **not** fix this. It gives you Cypher syntax over the
relational engine — valuable for migration and expressiveness, not a performance
substitute for storing adjacency.

In the other direction, PostgreSQL comfortably wins on write throughput, concurrent
connections, selective indexed lookups, and any analytical query involving window
functions or complex aggregation.

---

## TerminusDB performance

TerminusDB does not compete on raw query speed and there is no credible published
benchmark against the other three. What the tutorial documents is more useful anyway,
because TerminusDB's performance problems are structural and predictable.

**The dominant variable is layer depth.** Every read walks the delta chain. A database with
thousands of small commits is slow to read, and no amount of hardware fixes it — you fix it
with `optimize` (compact the chain) or `rollup` (materialise the current state).

**The catastrophic anti-pattern is the per-document commit loop.** 10,000 single-document
requests versus one batched request is measured as "orders of magnitude" apart, and the
damage is double: the load itself is slow, and it leaves 10,000 layers behind that make
every subsequent read slow.

Other documented slow paths:

- `List` and `Array` storage compared to `Set` — a `List` is a linked list of RDF `Cons`
  nodes, so traversing it is a pointer chase per element.
- `unfold=true` on documents with many subdocuments.
- Memory-mapped storage on a network filesystem.
- Docker Desktop's 2 GB default on Windows and macOS — cited as the most common cause of
  "TerminusDB is slow", the same as for LadybugDB.

The tuning levers are `TERMINUSDB_LRU_CACHE_SIZE`, `TERMINUSDB_PINNED_DATABASES`,
`TERMINUSDB_SERVER_WORKERS` and `TERMINUSDB_PARALLELIZE_ENABLED`. The absence of secondary
indexes means there is no equivalent of "add an index and the query gets fast" — your
options are to restructure the query, `rollup` the branch, or accept it.

---

## Workload-by-workload verdicts

| Workload | Best | Worst | Why |
|---|---|---|---|
| OLTP: many small concurrent transactions | **PostgreSQL** | LadybugDB | MVCC and mature concurrency vs one writer |
| Selective point lookups at high QPS | **PostgreSQL** | TerminusDB | B-tree vs no index |
| 1–2 hop traversal, small graph | Any — **PostgreSQL** is fine | — | Not worth a new database |
| 3–5 hop traversal, small fan-out | **Neo4j** | PostgreSQL | Pointer walks, mature planner |
| Multi-hop many-to-many joins | **LadybugDB** | PostgreSQL | Factorisation is the whole point |
| Full-graph analytics (PageRank, communities) | **Neo4j GDS** or **LadybugDB** | TerminusDB | GDS is broader; LadybugDB is faster and in-process |
| Aggregation over one property of millions of nodes | **LadybugDB** | Neo4j | Column scan vs reading every record |
| Analytics with window functions | **PostgreSQL** | *all graph DBs* | Nobody else has them |
| Bulk load of a large graph | **LadybugDB** | TerminusDB | `COPY` from Parquet vs layered commits |
| Semi-structured / JSON documents | **PostgreSQL (JSONB)** or TerminusDB | Neo4j | Neo4j cannot store maps |
| Full-text search | **PostgreSQL** or Neo4j | TerminusDB | Mature FTS vs external indexer |
| Vector similarity | **PostgreSQL + pgvector** or Neo4j | TerminusDB | Both have real ANN indexes |
| Vector search *combined with* traversal | **Neo4j** or **LadybugDB** | — | Both do GraphRAG natively |
| Geospatial | **PostgreSQL + PostGIS** | LadybugDB | PostGIS is the reference; LadybugDB has no spatial types at all |
| Auditability and history | **TerminusDB** | *all others* | It is the storage model |
| Collaborative editing with branching | **TerminusDB** | — | Nothing else can |
| GNN / ML feature pipelines | **LadybugDB** | TerminusDB | Direct PyG/NetworkX/Arrow export |
| Write throughput above ~10k/s | **PostgreSQL** | LadybugDB, TerminusDB | Concurrency model |

---

## Tuning levers, side by side

| | First thing to check | Then | Then |
|---|---|---|---|
| PostgreSQL | Is there an index, and is `EXPLAIN ANALYZE` using it? | `shared_buffers`, `work_mem`, autovacuum health | Partitioning, materialised views, a pooler |
| Neo4j | Does `PROFILE` show `NodeIndexSeek` or `AllNodesScan`? | Page cache big enough for the store; heap for query state | Bound variable-length patterns; batch writes; resample statistics |
| LadybugDB | Is the buffer pool actually large? (Docker's 2 GB default) | Return properties not whole nodes; anchor on the primary key | Bound recursion; push predicates into the traversal; `COPY` for loads |
| TerminusDB | How many layers since the last `optimize`? | `optimize` / `rollup`; batch every write | `Set` over `List`; `unfold=false`; LRU cache and pinned databases |

Universal advice that applies to all four: **measure before tuning**, use the engine's own
plan tool (`EXPLAIN ANALYZE`, `PROFILE`, `EXPLAIN`/`PROFILE`, `optimize` diagnostics), and
check memory allocation before anything else. Two of the four tutorials independently name
Docker Desktop's default 2 GB memory limit as the single most common cause of unexplained
slowness on Windows and macOS, which is worth internalising before you spend an afternoon
on query rewrites.

---

## Scale ceilings

Rough guidance, not guarantees.

| | Comfortable | Strained | Ruled out |
|---|---|---|---|
| LadybugDB | Hundreds of millions of nodes, billions of edges on one machine | Anything needing concurrent writers | Multi-node, HA, high-concurrency serving |
| Neo4j | Billions of nodes/edges; Enterprise clusters for HA and read scale-out | Supernodes; write throughput on one leader | True horizontal write sharding |
| TerminusDB | Millions of documents on one node | Deep commit histories; high write concurrency | Multi-node clustering |
| PostgreSQL | Terabytes; thousands of concurrent connections with a pooler | Deep traversal; very large single-table scans without partitioning | Nothing structural — extensions cover most gaps |

---

## How to benchmark this yourself

If the decision matters, run your own. Two afternoons of work beats anyone's published
table.

1. **Use your data, or a generator with your fan-out distribution.** Graph performance is
   dominated by degree distribution. A benchmark on a uniform random graph tells you
   nothing about a graph with supernodes.
2. **Use your queries**, including the ones that are currently slow. That is the whole
   question.
3. **Give every engine the same memory and configure each one properly.** An untuned
   comparison measures defaults, not engines.
4. **Warm the cache, then measure.** Cold-cache numbers measure your disk.
5. **Report the distribution, not the mean.** As the LDBC results above show, a single
   pathological query dominates any total. p50 and p99 are the numbers that matter.
6. **Measure ingestion separately**, and use each engine's real fast path — `COPY`,
   `neo4j-admin import`, batched document inserts.
7. **Measure with concurrency if you will have concurrency.** This is where LadybugDB's
   single-writer rule stops being a footnote.

---

Next: [08 · Operations & ecosystem](08-operations-and-ecosystem.md)
