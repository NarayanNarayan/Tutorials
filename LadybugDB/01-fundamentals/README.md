# 01 — Fundamentals

The mental model. LadybugDB looks like Neo4j from the query language and like DuckDB
from everywhere else, and understanding which half you are dealing with explains most
of its behaviour.

---

## 1. Embedded, not a server

There is no daemon, no port, no connection string, no authentication. A LadybugDB
database is a **directory on disk**, opened directly by your process:

```python
import ladybug
db   = ladybug.Database("/data/tutorial.lbdb")
conn = ladybug.Connection(db)
```

The consequences run through everything:

- **No network hop.** Queries run in your process; results land in your memory.
- **No users or roles.** Access control is filesystem permissions.
- **No client/server version skew.** The library *is* the database.
- **One writer.** See [§5](#5-one-writer-many-readers).
- **Deployment is a file copy.** Ship the directory.

This is the SQLite/DuckDB model applied to graphs. It suits analytics, embedded
applications, notebooks and pipelines. It does not suit "many services share one
database over the network" — for that you would put an API in front of it, which is
exactly what the Explorer and `api-server` projects do.

## 2. Strictly typed property graph

Neo4j lets you invent labels and properties as you go. LadybugDB does not: every node
table and relationship table is declared first, with typed columns.

```cypher
CREATE NODE TABLE Person (name STRING PRIMARY KEY, age INT64);
CREATE REL TABLE Follows (FROM Person TO Person, since DATE);
```

Think of a node table as a relational table whose rows happen to be nodes, and a
relationship table as a join table with typed columns and a fixed direction.

What you get for the constraint: columnar storage, real types, predictable plans, and
far better analytical performance. What you give up: schema-on-write flexibility.

> LadybugDB does also support **open type graphs** via `CREATE GRAPH`, where nodes can
> be created without declaring a table first. The strict path is the default and the
> one this tutorial uses.

## 3. Columnar storage and CSR indices

Node properties are stored **column by column**, like DuckDB or Parquet. Reading
`downloads` for every package touches only that column.

Relationships are stored as **CSR** (compressed sparse row) adjacency indices — the
classic sparse-matrix layout: for each source node, a contiguous run of destinations.
Traversing an edge is a sequential read, not a pointer chase or an index lookup.

Together they explain LadybugDB's positioning: many-hop joins over large graphs, run
in a vectorised, multi-core engine. The query processor also uses **factorisation** —
it keeps intermediate results compressed rather than materialising every combination,
which is what makes wide many-to-many joins tractable.

The practical upshot for you:

| Pattern | Suits LadybugDB |
|---|---|
| Scan and aggregate a property over millions of nodes | very well |
| 3–6 hop traversals with filters | very well |
| Fetch one node by primary key | fine |
| Many tiny write transactions | poorly — batch instead |
| Frequent schema changes | poorly |

## 4. Anatomy of a database directory

```
data/tutorial.lbdb          the database
data/tutorial.lbdb.wal      write-ahead log
```

Everything — schema, data, indices — lives inside. Copy it and you have copied the
database. Back it up while nothing is writing.

## 5. One writer, many readers

LadybugDB gives you **serializable ACID transactions**, with a single-writer model:
one write transaction at a time, concurrent readers welcome.

This is why the tutorial's Explorer runs `READ_ONLY`: if it held the write lock, your
shell could not open the database for writing. Two writers means one of them fails to
open.

Within a process, multiple connections to one `Database` object are fine and the engine
handles concurrency. Across processes, use read-only mode for all but one.

More in [13-transactions](../13-transactions/).

## 6. Where the data lives in the tutorial

```
00-setup/data/tutorial.lbdb        on your machine
/data/tutorial.lbdb                inside both containers
```

Both the toolbox and Explorer mount the same folder, which is what lets you query from
the shell and visualise in the browser without any coordination beyond the lock.

## 7. Cypher, with differences

LadybugDB speaks Cypher, so most Neo4j knowledge transfers. The differences that will
actually bite you:

| Neo4j | LadybugDB |
|---|---|
| Schema optional | Schema required |
| `labels(n)` | `label(n)` |
| `[x IN list \| expr]` | `list_transform(list, x -> expr)` |
| `REMOVE n.prop` | `SET n.prop = NULL` |
| `FOREACH` | `UNWIND` |
| `LOAD CSV FROM` | `LOAD FROM` (any format) |
| `SHOW FUNCTIONS` | `CALL show_functions()` |
| trail semantics | walk semantics |
| unbounded `*` | upper bound required (default 30) |
| `CALL { … }` subquery | not supported; `EXISTS`/`COUNT` only |

The full list is in [16-reference](../16-reference/#neo4j-differences).

## 8. Reserved keywords will surprise you

The parser reserves more words than you expect. Two found while writing this tutorial,
both as *column names*:

```cypher
CREATE REL TABLE DependsOn (FROM Package TO Package, optional BOOL);
-- Parser exception: mismatched input 'optional'

MATCH (p:Person) RETURN 'Person' AS table, count(*);
-- Parser exception: mismatched input 'table'
```

`optional`, `table`, `key`, `count`, `graph`, `load`, `start` and many others are
reserved. If a perfectly ordinary identifier produces a parser error listing dozens of
alternatives, that is what has happened. Rename it, or backtick-quote it.

## 9. Try it

```bash
cd 00-setup && ./lbug.sh
```

```cypher
CALL show_tables() RETURN *;
```
```
┌────────┬───────────────┬────────┬───────────────┬─────────┐
│ id     │ name          │ type   │ database name │ comment │
├────────┼───────────────┼────────┼───────────────┼─────────┤
│ 0      │ Person        │ NODE   │ main(graph)   │         │
│ 1      │ Package       │ NODE   │ main(graph)   │         │
│ 2      │ Company       │ NODE   │ main(graph)   │         │
│ 4      │ ContributesTo │ REL    │ main(graph)   │         │
│ 6      │ WorksAt       │ REL    │ main(graph)   │         │
│ 9      │ Sponsors      │ REL    │ main(graph)   │         │
│ 11     │ DependsOn     │ REL    │ main(graph)   │         │
└────────┴───────────────┴────────┴───────────────┴─────────┘
```

Other introspection calls:

```cypher
CALL show_connection('ContributesTo') RETURN *;   -- source and destination tables
CALL table_info('Package') RETURN *;              -- columns and types
CALL show_functions() RETURN * LIMIT 10;
CALL show_official_extensions() RETURN *;
CALL db_version() RETURN *;
```

## Check yourself

1. Why is there no `localhost:1234` to connect to?
2. Why does the tutorial run Explorer in `READ_ONLY`?
3. Why must you declare a node table before inserting nodes?
4. You want to hand a colleague this database. What do you send?

<details>
<summary>Answers</summary>

1. LadybugDB is embedded — it runs inside your process. The only thing on a port is
   Explorer, which is a separate web app that opens the same directory.
2. Because only one writer is allowed. A `READ_WRITE` Explorer would hold the lock and
   lock your shell out.
3. Storage is columnar and typed: the engine needs to know the columns and their types
   before it can lay them out.
4. The `tutorial.lbdb` directory, copied while nothing is writing. Or a logical export
   — see [11-import-export](../11-import-export/).

</details>

**Next:** [02 — Schema & DDL](../02-schema/)
