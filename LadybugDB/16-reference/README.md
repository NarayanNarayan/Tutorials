# 16 — Reference

Cheat sheet, Neo4j differences, the reserved-word list, and every trap in this tutorial.

---

## Cheat sheet

```bash
# --- stack ---------------------------------------------------------------
docker compose build && docker compose up -d
./seed.sh                      # create + populate
./seed.sh --force              # wipe and rebuild
./lbug.sh                      # Cypher shell
./lbug.sh -r                   # read-only
./lbug.sh -b -s < script.cypher
# Explorer: http://localhost:8000
```

```cypher
-- DDL
CREATE NODE TABLE Person (name STRING PRIMARY KEY, age INT64 DEFAULT 0, tags STRING[]);
CREATE REL TABLE Follows (FROM Person TO Person, since DATE, MANY_MANY);
CREATE REL TABLE Multi (FROM A TO B, FROM A TO C, w INT64);
CREATE NODE TABLE T AS MATCH (n:Person) RETURN n.name AS name;
ALTER TABLE Person ADD email STRING DEFAULT '';
ALTER TABLE Person RENAME email TO mail;
ALTER TABLE Person RENAME TO People;
ALTER TABLE People DROP mail;
DROP TABLE People;

-- write
CREATE (:Person {name: 'A'});
MATCH (a:Person {name:'A'}), (b:Person {name:'B'}) CREATE (a)-[:Follows {since: date('2026-01-01')}]->(b);
MERGE (p:Person {name: 'A'}) ON CREATE SET p.age = 0 ON MATCH SET p.age = p.age + 1;
MATCH (p:Person {name:'A'}) SET p.age = 30;
MATCH (p:Person {name:'A'}) SET p.age = NULL;      -- there is no REMOVE
MATCH (p:Person {name:'A'}) DETACH DELETE p;

-- read
MATCH (p:Person) WHERE p.age > 20 RETURN p.name ORDER BY p.name SKIP 5 LIMIT 10;
MATCH (a)-[:R*1..3]->(b) RETURN DISTINCT b.name;
MATCH p = (a)-[:R* SHORTEST 1..5]->(b) RETURN length(p);
MATCH p = (a)-[:R* ALL SHORTEST 1..5]->(b) RETURN count(*);
MATCH (p:Person) OPTIONAL MATCH (p)-[:R]->(x) RETURN p.name, x.name;
MATCH (n) WHERE EXISTS { MATCH (n)-[:R]->() } RETURN n.name;
MATCH (n) RETURN n.name, COUNT { MATCH (n)-[:R]->() } AS deg;
UNWIND [1,2,3] AS i RETURN i;
MATCH (p:Person) WITH p, count(*) AS c WHERE c > 1 RETURN p.name;

-- introspection
CALL show_tables() RETURN *;
CALL table_info('Person') RETURN *;
CALL show_connection('Follows') RETURN *;
CALL show_functions() RETURN * LIMIT 10;
CALL show_indexes() RETURN *;
CALL show_sequences() RETURN *;
CALL show_attached_databases() RETURN *;
CALL db_version() RETURN *;
CALL show_tables() WITH * WHERE name = 'Person' RETURN name;   -- filter a CALL

-- extensions
INSTALL algo;   LOAD algo;
INSTALL fts;    LOAD fts;
INSTALL vector; LOAD vector;
INSTALL json;   LOAD json;

-- search
CALL CREATE_FTS_INDEX('Package', 'pkg_fts', ['description','name']);
CALL QUERY_FTS_INDEX('Package', 'pkg_fts', 'async http') RETURN node.name, score;
CALL CREATE_VECTOR_INDEX('Package', 'pkg_vec', 'embedding');
CALL QUERY_VECTOR_INDEX('Package','pkg_vec', CAST([0.2,0.85,0.45,0.12] AS FLOAT[4]), 3)
  RETURN node.name, distance;

-- algorithms
CALL project_graph('G', ['Package'], ['DependsOn']);
CALL page_rank('G') RETURN node.name, rank ORDER BY rank DESC;
CALL louvain('G') RETURN louvain_id, count(*);
CALL weakly_connected_components('G') RETURN group_id, count(*);
CALL strongly_connected_components('G') RETURN group_id, count(*);
CALL k_core_decomposition('G') RETURN node.name, k_degree;

-- import / export
LOAD FROM '/data/f.csv' RETURN * LIMIT 5;
COPY Person FROM '/data/people.csv';
COPY Person FROM (LOAD FROM ext.table RETURN a, b);
COPY (MATCH (n:Person) RETURN n.name) TO '/data/out.parquet';
EXPORT DATABASE '/data/dump' (format="csv");
IMPORT DATABASE '/data/dump';

-- external
INSTALL sqlite; LOAD sqlite;
ATTACH '/tmp/x.sqlite' AS ext (dbtype sqlite);
LOAD FROM ext.tbl RETURN *;
DETACH ext;

-- transactions
BEGIN TRANSACTION;  COMMIT;  ROLLBACK;  CHECKPOINT;

-- macros
CREATE MACRO score(a, b) AS a / 1000 + b * 10;
CREATE MACRO scaled(x, factor := 2) AS x * factor;

-- plans
EXPLAIN MATCH (n:Person) RETURN n.name;
PROFILE MATCH (n:Person) RETURN n.name;
```

---

## Neo4j differences

| Topic | Neo4j | LadybugDB |
|---|---|---|
| Schema | Optional | **Required** |
| Deployment | Server | Embedded |
| `labels(n)` | List of labels | Exists, but returns a **STRING** |
| `label(n)` | — | The node's table name |
| `elementId()` | — | `id()` |
| List comprehension | `[x IN l \| e]` | `list_transform(l, x -> e)` |
| `REMOVE n.p` | Supported | Use `SET n.p = NULL` |
| `SET n += {…}` | Supported | Not supported |
| `FOREACH` | Supported | Use `UNWIND` |
| `CALL { … }` subquery | Supported | Not supported |
| Subqueries | Many forms | `EXISTS { }` and `COUNT { }` only |
| `LOAD CSV FROM` | CSV only | `LOAD FROM`, any format |
| `SHOW FUNCTIONS` | Statement | `CALL show_functions()` |
| Variable-length `*` | Unbounded allowed | Upper bound required (cap 30) |
| Path semantics | Trail (no repeated edge) | **Walk** (repeats allowed) |
| Shortest path | `shortestPath(...)` function | `-[:R* SHORTEST 1..5]->` in the pattern |
| `WHERE` in a pattern | Allowed | Must be its own clause |
| Secondary indexes | `CREATE INDEX` | Primary key only (plus FTS/vector) |
| Constraints | Unique, existence, … | Primary key only |
| List types | Heterogeneous | Homogeneous |
| `USE` / multi-graph | Supported | Separate databases |
| Spatial | Point types | Not supported |
| `FINISH` | Supported | Use `RETURN COUNT(*)` |

## Reserved words that bite

These fail as identifiers or aliases. Found while writing this tutorial:

| Word | Where it broke |
|---|---|
| `optional` | Column name in `CREATE REL TABLE` |
| `table` | `RETURN … AS table` |
| `acyclic` | `RETURN … AS acyclic` |
| `sorted` | `RETURN … AS sorted` |

Also reserved: `key` `count` `graph` `load` `start` `to` `from` `type` `set` `read`
`write` `no` `by` `as` `cycle` `sequence` and many more. The parser error lists every
token it expected — long and unhelpful, but the shape is recognisable. Rename, or
backtick-quote.

## Every trap in this tutorial

**Setup**
- Explorer in `READ_ONLY` cannot create an empty database — seed first.
- Only one writer: `READ_WRITE` Explorer locks the shell out.
- ATTACH extensions share a large `libduckdb.so`; the first install is slow and a
  partial download reads as a load failure.
- Use `-b -s` when scripting or you get ANSI progress output.

**Schema**
- Primary key required on node tables; it is the only uniqueness constraint.
- No comma between `FROM` and `TO`.
- **Renaming a table with a `SERIAL` column makes it undroppable** — the backing
  sequence keeps the old name. Rename it back, then drop.

**Types**
- Lists must be homogeneous; indexing is 1-based.
- `sum()` on `INT64` returns `INT128`.
- `CAST(3.7 AS INT64)` **rounds** to 4.

**Queries**
- `WHERE` before `RETURN`, always. No `HAVING`.
- No list comprehensions — `list_transform`.
- `count_if` is a **scalar**, not an aggregate.
- `greatest`/`least` take dates and timestamps only.
- `labels()` returns a STRING.
- Walk semantics: paths may repeat edges. Use `is_trail()`.
- Variable-length patterns need an upper bound.
- `CALL … RETURN … WHERE` is invalid; pipe through `WITH *`.

**Writes**
- Delete edges before nodes, or use `DETACH DELETE`.
- `SET n += {…}` unsupported; assign properties individually.
- `COPY` silently **skips** duplicate primary keys — read `skipped_duplicate_pk_count`.
- Writing to a table with an FTS/vector index needs `LOAD fts;` / `LOAD vector;`.

**Import/export**
- `EXPORT DATABASE` defaults to Parquet and **fails on `DECIMAL`**, after writing some
  files. Use `(format="csv")`.
- `/tmp` is inside the container; write to `/data`.

## Troubleshooting

| Symptom | Check |
|---|---|
| `Cannot create an empty database under READ ONLY mode` | Seed before starting Explorer. |
| Cannot open database for writing | Another writer holds it. |
| `Parser exception: mismatched input 'x'` | `x` is reserved. Rename it. |
| `Binder exception: Variable n is not in scope` | List comprehension, or a variable dropped by `WITH`. |
| `Trying to insert into an index … extension is not loaded` | `LOAD fts;` / `LOAD vector;`. |
| `Catalog exception: X_id_serial does not exist` | Renamed a `SERIAL` table. Rename back, then drop. |
| `Failed to load library … libduckdb.so` | Incomplete extension download. `INSTALL duckdb;` and wait. |
| `No active transaction for ROLLBACK` | A statement already aborted it. |
| Counts higher than expected on recursion | Walk semantics. `is_trail()`. |
| Everything is slow | Docker memory (2 GB default), buffer pool, whole-node returns. |

## Further reading

- Docs — <https://docs.ladybugdb.com/>
- Source — <https://github.com/LadybugDB/ladybug>
- Explorer — <https://github.com/LadybugDB/explorer>
- Neo4j differences — <https://docs.ladybugdb.com/cypher/difference>

When the docs and the engine disagree, believe the engine:

```cypher
CALL show_functions() RETURN * LIMIT 20;
CALL table_info('Package') RETURN *;
CALL db_version() RETURN *;
```

```bash
lbug --help
lbug --version
```

**Back to:** [tutorial index](../README.md)
