# 12 — External databases

LadybugDB can **attach** other databases and query them from Cypher — PostgreSQL,
DuckDB, SQLite, MySQL, Neo4j, and lakehouse formats like Iceberg and Delta. Rows from
an attached system can be scanned, joined against your graph, or copied straight in.

This is the "graph layer over the data you already have" story, and it works well.

---

## 1. Attach and detach

```cypher
INSTALL sqlite;
LOAD sqlite;

ATTACH '/tmp/ext.sqlite' AS ext (dbtype sqlite);
```

Then read its tables with `LOAD FROM`, qualified by the alias:

```cypher
LOAD FROM ext.ratings RETURN * ORDER BY pkg LIMIT 5;
```

```cypher
DETACH ext;
```
```
┌─────────────────────────────────┐
│ result                          │
├─────────────────────────────────┤
│ Detached database successfully. │
└─────────────────────────────────┘
```

`CALL show_attached_databases() RETURN *;` lists what is attached.

> ### The first INSTALL is slow, and a partial download looks like a bug
> The relational connectors share a large `libduckdb.so`. The first `INSTALL sqlite`
> (or `postgres`, or `duckdb`) downloads tens of megabytes, and while that is
> incomplete you get:
>
> ```
> IO exception: Failed to load library:
>   /root/.lbdb/extension/0.19.0/linux_amd64/common/libduckdb.so
>   which is needed by extension: duckdb.
> ```
>
> It is not broken — it is unfinished. Run `INSTALL duckdb;` explicitly, let it
> complete, and the whole family then loads. This cost me several confusing minutes
> while writing this section.

## 2. Connectors

| System | `dbtype` | Extension |
|---|---|---|
| PostgreSQL | `postgres` | `postgres` |
| DuckDB | `duckdb` | `duckdb` |
| SQLite | `sqlite` | `sqlite` |
| MySQL | `mysql` | `mysql` |
| Neo4j | — | `neo4j` (a migration tool, not an attach) |
| Iceberg | `iceberg` | `iceberg` |
| Delta Lake | `delta` | `delta` |
| Unity Catalog | `unity` | `unity` |
| Another LadybugDB | `lbug` | built in |

PostgreSQL takes a connection string:

```cypher
INSTALL postgres; LOAD postgres;
ATTACH 'dbname=mydb user=me password=secret host=localhost' AS pg (dbtype postgres);
LOAD FROM pg.customers RETURN * LIMIT 5;
```

## 3. Importing external data

The pattern that makes this worth using — `COPY FROM` a subquery over the attached
database:

```cypher
CREATE NODE TABLE IF NOT EXISTS Rating (pkg STRING PRIMARY KEY, score INT64);
COPY Rating FROM (LOAD FROM ext.ratings RETURN pkg, score);
MATCH (r:Rating) RETURN count(*) AS imported;
```
```
┌──────────┐
│ imported │
├──────────┤
│ 3        │
└──────────┘
```

Verified end to end against a real SQLite file. The same shape works for Postgres —
which is how you build a graph over an existing relational system without an ETL tool:
attach it, `COPY` the tables you care about into node and relationship tables, and
traverse.

## 4. Joining across systems

Because `LOAD FROM ext.table` is just a row source, it composes with graph patterns:

```cypher
LOAD FROM ext.ratings
WITH pkg, score
MATCH (k:Package {name: pkg})<-[:ContributesTo]-(p:Person)
RETURN k.name, score, collect(p.name) AS contributors
ORDER BY score DESC;
```

External rows on one side, graph traversal on the other, one query.

## 5. Attaching another LadybugDB

```cypher
ATTACH '/data/other.lbdb' AS other (dbtype lbug);
MATCH (p:other.Person) RETURN p.name LIMIT 5;
DETACH other;
```

Useful for comparing two snapshots, or copying between databases without an export.

## 6. Neo4j migration

The `neo4j` extension is a **migration tool** rather than a live attach — it reads from
a running Neo4j instance and writes LadybugDB tables. Since Neo4j is schema-optional and
LadybugDB is not, you supply the mapping. This repo's [Neo4j tutorial](../../Neo4j/) is
a decent source of a graph to migrate if you want to try it.

## 7. Cloud storage

`httpfs` reads over HTTP(S) and S3-compatible storage; `s3`, `gcs` and `azure` add
provider specifics:

```cypher
INSTALL httpfs; LOAD httpfs;
LOAD FROM 's3://my-bucket/packages.parquet' RETURN * LIMIT 5;
```

Credentials go through `CALL db_config` or environment variables — see the extension
docs for the exact keys.

## 8. When to reach for this

| Situation | Approach |
|---|---|
| Graph queries over a relational database | `ATTACH` + `COPY` into graph tables |
| One-off analysis of a Parquet file | `LOAD FROM` directly, no attach |
| Ongoing sync from Postgres | `ATTACH` + scheduled `COPY` |
| Data in a lakehouse | `iceberg` / `delta` |
| Migrating off Neo4j | `neo4j` extension |
| Comparing two LadybugDB databases | `ATTACH … (dbtype lbug)` |

Note that attaching does not make LadybugDB a federated query engine with pushdown
guarantees — the external table is scanned. For repeated queries, `COPY` the data in.

## Gotchas

| Gotcha | Detail |
|---|---|
| `libduckdb.so` missing | Incomplete first download. `INSTALL duckdb;` and wait. |
| `LOAD` fails after `INSTALL` succeeded | Same cause — the shared library, not the connector. |
| Alias not found | `ATTACH` is per session. Re-attach after reconnecting. |
| Scanning a huge external table repeatedly | `COPY` it in once instead. |
| Type mismatches | External types are mapped on a best-effort basis; check with `LOAD FROM … LIMIT 5`. |

**Next:** [13 — Transactions](../13-transactions/)
