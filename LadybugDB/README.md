# LadybugDB Tutorial

A complete, hands-on tutorial for **LadybugDB** — the embedded columnar graph
database that speaks Cypher. Everything runs in Docker.

Every query, schema and command in this tutorial was executed against a live
LadybugDB **0.19.1** instance while it was being written. Where the documentation and
the engine disagree, this tutorial documents *the engine*, and says so.

---

## What LadybugDB is

Three ideas define it:

1. **It is embedded.** There is no server. LadybugDB runs inside your process, like
   SQLite or DuckDB — the database is a directory on disk.
2. **It is a property graph with a strict schema.** You declare node and relationship
   tables up front, with typed columns. It is closer to "PostgreSQL for graphs" than to
   a schemaless document store.
3. **It is columnar and vectorised.** Storage is column-oriented with CSR adjacency
   indices, and the engine uses factorised, multi-core query processing. It is built for
   *analytical* graph workloads — many-hop joins over large graphs.

It came from Kuzu: after Apple acquired and shut that project down in 2025, LadybugDB
continued it as an MIT-licensed community fork.

### How it compares

| | LadybugDB | Neo4j | DuckDB |
|---|---|---|---|
| Deployment | embedded | server | embedded |
| Model | property graph | property graph | relational |
| Query language | Cypher | Cypher | SQL |
| Schema | required, typed | optional | required |
| Storage | columnar | row/native graph | columnar |
| Best at | analytical graph queries | transactional graph apps | analytical SQL |

If you know Neo4j, you know most of the Cypher here — but there are real differences,
collected in [16-reference](16-reference/#neo4j-differences).

---

## Learning path

| # | Section | What you learn |
|---|---|---|
| 00 | [Setup](00-setup/) | Docker, the toolbox image, Explorer UI, seeding |
| 01 | [Fundamentals](01-fundamentals/) | The embedded model, architecture, storage |
| 02 | [Schema & DDL](02-schema/) | Node/rel tables, keys, multiplicity, ALTER |
| 03 | [Data types](03-data-types/) | Every type, with literals |
| 04 | [Creating data](04-creating-data/) | CREATE, MERGE, SET, DELETE, COPY |
| 05 | [Matching](05-matching/) | Patterns, recursion, shortest paths |
| 06 | [Query clauses](06-clauses/) | WHERE, WITH, UNWIND, UNION, ORDER, LIMIT |
| 07 | [Functions](07-functions/) | Scalar, list, string, date, aggregate, cast |
| 08 | [Subqueries & macros](08-subqueries-macros/) | EXISTS, COUNT, CREATE MACRO |
| 09 | [Indexes & search](09-indexes-search/) | Full-text search, vector search |
| 10 | [Graph algorithms](10-graph-algorithms/) | PageRank, Louvain, WCC, SCC, K-core, paths |
| 11 | [Import & export](11-import-export/) | CSV, Parquet, JSON, NumPy, DataFrames |
| 12 | [External databases](12-external-databases/) | ATTACH Postgres, DuckDB, SQLite, Neo4j |
| 13 | [Transactions](13-transactions/) | ACID, concurrency, the single-writer rule |
| 14 | [Clients](14-clients/) | Python, Node.js, CLI, and the rest |
| 15 | [Performance](15-performance/) | Buffer pool, joins, query plans |
| 16 | [Reference](16-reference/) | Cheat sheet, Neo4j differences, troubleshooting |

Short on time? **00 → 02 → 05 → 10** gets you from nothing to running PageRank.

---

## Quick start

```bash
cd 00-setup
docker compose build          # first time only, ~2 min
docker compose up -d
./seed.sh                     # create and populate the database
./lbug.sh                     # open the Cypher shell
```

```cypher
MATCH (p:Person)-[c:ContributesTo]->(k:Package)
RETURN p.name, sum(c.commits) AS commits
ORDER BY commits DESC LIMIT 3;
```

The Explorer UI is at **http://localhost:8000**.

---

## The dataset

One small open-source ecosystem, used by every section:

```
         WorksAt                ContributesTo              DependsOn
Person ──────────> Company    Person ──────────> Package ──────────┐
   ▲                  │                             ▲             │
   └────── Sponsors ──┘                             └─────────────┘
                       Sponsors                       (a DAG)
```

10 people, 12 packages, 4 companies, and a real dependency DAG. It is small enough to
verify results by eye, but rich enough that PageRank, Louvain and vector search all
return something meaningful — `core-utils` really is the most depended-upon package,
and the data-science packages really do cluster together in embedding space.

---

## Conventions

- The database lives at `00-setup/data/tutorial.lbdb` on your machine.
- `./lbug.sh` (bash) and `.\lbug.ps1` (PowerShell) open the shell in the container.
- Cypher examples end with `;` — the shell needs it.
- Output shown in this tutorial is real output, with the shell's box-drawing preserved.

## Version note

Written against **LadybugDB 0.19.1** (CLI and Python client), the
`ghcr.io/ladybugdb/explorer:latest` image, and `@ladybugdb/core` for Node.

Note that <https://docs.ladybugdb.com> currently advertises 0.11.0 on its install page
while the shipping release is 0.19.1 — check `lbug --version` rather than the docs.
