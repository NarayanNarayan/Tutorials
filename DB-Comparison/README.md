# Four Databases, Compared

**LadybugDB · Neo4j · TerminusDB · PostgreSQL**

A detailed side-by-side comparison of the four databases covered by the tutorials in this
repository. The goal is not to crown a winner — they are not competing for the same job —
but to make the trade-offs each one made explicit, so you can tell in advance which one
will fight you and which one will get out of your way.

| | LadybugDB | Neo4j | TerminusDB | PostgreSQL |
|---|---|---|---|---|
| **Version compared** | 0.19.1 | 5.26 LTS | 12.0.6 | 17 / 18 |
| **One-line identity** | Embedded columnar graph engine | The production property-graph server | Git-for-data document graph | The general-purpose relational default |
| **Origin** | Community fork of Kuzu (Univ. of Waterloo) after Apple shut it down in 2025 | Neo Technology, 2007 | Trinity College Dublin / DataChemist, 2019 | UC Berkeley POSTGRES, 1986 |
| **Deployment** | Embedded library — no server | Client/server | Client/server (HTTP) | Client/server |
| **Data model** | Typed property graph | Property graph | JSON documents over RDF triples | Relations (object-relational) |
| **Schema** | Mandatory, typed | Optional, constraint-based | Mandatory, versioned as data | Mandatory, typed |
| **Query language** | Cypher (own dialect) | Cypher (→ GQL) | WOQL + GraphQL + Document API | SQL |
| **Storage** | Columnar + CSR adjacency | Record stores, index-free adjacency | Immutable succinct triple layers | Row heap + B-tree |
| **Writers** | One at a time | One leader per database | Optimistic, retried | Many concurrent |
| **Isolation** | Serializable | Read committed | Atomic commits, optimistic version check | Read committed → serializable |
| **The thing only it does** | Multi-hop analytical joins on a laptop, in-process | Mature graph ops: RBAC, clustering, GDS, APOC | Branch, diff, merge and time-travel the whole database | Everything else, well, with an extension for the rest |
| **The thing that will bite you** | Single writer, no secondary indexes | Enterprise licence for most ops features | Read latency grows with commit depth | Deep traversal falls off a cliff |
| **Licence** | MIT | GPLv3 (Community) / commercial (Enterprise) | Apache 2.0 | PostgreSQL Licence (BSD-like) |

---

## The 60-second version

**PostgreSQL** is the correct default. It is the most capable, best-documented, most
widely operated database of the four, and its extension ecosystem means "PostgreSQL plus
one extension" beats a specialist system more often than specialists like to admit. Its
one structural weakness is depth: a traversal is a self-join repeated once per hop, and
cost compounds with both depth and table size. Somewhere around four to six hops on a
few million edges, that stops being viable.

**Neo4j** exists to make that cliff go away. Relationships are stored as pointers on the
nodes themselves, so a hop costs the same whether the graph has a thousand edges or a
billion. Around that core it has fifteen years of production hardening — clustering,
RBAC, backup, a graph data science library, an enormous procedure library. Much of the
operational half is Enterprise-only, which is the real cost of choosing it.

**LadybugDB** takes the same property-graph model and rebuilds the engine on modern
analytical-database technique: columnar storage, vectorised execution, and factorised
intermediate results that keep many-to-many joins from exploding. It runs in your
process like SQLite. It is dramatically faster than Neo4j on the queries that hurt, and
it gives up nearly the entire operational surface to get there — one writer, no
secondary indexes, no clustering, no auth.

**TerminusDB** is answering a different question altogether. It is not primarily
competing on traversal speed; it is the only one of the four where the database has a
commit history, branches, diffs and merges, because its storage layer is a stack of
immutable deltas rather than a mutable heap. If "who changed this, when, and what did it
look like before" is a first-class requirement rather than an audit-log afterthought,
nothing else here comes close. You pay for it in read latency as commits accumulate and
in a notably thin indexing story.

---

## Documents

| # | Document | What it covers |
|---|---|---|
| 01 | [Design principles](01-design-principles.md) | The thesis behind each engine, what it makes free, and what it charges for |
| 02 | [Architecture & storage](02-architecture-and-storage.md) | Physical layout, memory, durability, what a hop actually costs |
| 03 | [Data model & schema](03-data-model-and-schema.md) | The same domain modelled four ways; type systems; integrity guarantees |
| 04 | [Query languages](04-query-languages.md) | SQL vs two Cypher dialects vs WOQL/GraphQL; the same question four ways |
| 05 | [Feature matrix](05-feature-matrix.md) | Shared features, gaps, and the exclusive capabilities of each |
| 06 | [Transactions & consistency](06-transactions-and-consistency.md) | ACID, isolation, concurrency, conflict handling, write patterns |
| 07 | [Performance](07-performance.md) | Cost models, published benchmarks, a first-party measurement, workload verdicts |
| 08 | [Operations & ecosystem](08-operations-and-ecosystem.md) | Deployment, HA, backup, security, clients, licensing, maturity |
| 09 | [Choosing](09-choosing.md) | Decision guide, worked scenarios, combinations, anti-patterns |

Reading in order works, but each document stands alone. If you only read one, read
[09-choosing](09-choosing.md); if you want the interesting part, read
[01-design-principles](01-design-principles.md).

---

## Where these facts come from

Four tiers of sourcing, marked throughout where it matters:

0. **A measurement run for this document.** [`bench/`](bench/) loads a provably identical
   synthetic graph into the Neo4j and LadybugDB tutorial containers and times the same
   Cypher against both. Results, methodology and — importantly — the limits of what it
   proves are in [07-performance](07-performance.md#first-party-measurement-neo4j-vs-ladybugdb-identical-graph).
   It is reproducible: `cd bench && ./generate.sh && ./bench.sh`.


1. **The tutorials in this repository.** The LadybugDB and TerminusDB tutorials were
   written against live instances and explicitly document the engine's behaviour where
   it disagrees with the vendor documentation. Those are the strongest claims here.
   The Neo4j and PostgreSQL tutorials are likewise hands-on but lean more on
   documentation.
2. **Published benchmarks with visible methodology**, cited by link in
   [07-performance](07-performance.md). Numbers without a reproducible harness behind
   them are excluded or flagged.
3. **General knowledge of the systems**, used for history, licensing, architecture
   terminology, and features the tutorials do not cover. Anything version-specific and
   fast-moving is worth re-checking against the release you actually run.

Version drift is the main hazard in a document like this. LadybugDB in particular is a
young, fast-moving fork; TerminusDB 12 has documented divergences from its own docs.
Where a claim is version-sensitive it says so.

## Related tutorials in this repository

- [`LadybugDB/`](../LadybugDB/) — 17 sections, embedded Cypher, run in Docker
- [`Neo4j/`](../Neo4j/) — 17 sections, Cypher and Neo4j Browser
- [`TerminusDB/`](../TerminusDB/) — 16 sections, Document API, GraphQL, WOQL
- [`PSQL/`](../PSQL/) — 15 sections, SQL and PostgreSQL specifics
