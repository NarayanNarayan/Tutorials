# 04 · Query Languages

| | Language | Paradigm | Standard | Interfaces |
|---|---|---|---|---|
| PostgreSQL | SQL | Declarative relational algebra | ISO/IEC 9075 | One |
| Neo4j | Cypher | Declarative pattern matching | Converging on ISO/IEC 39075 (GQL) | One |
| LadybugDB | Cypher (own dialect) | Declarative pattern matching | openCypher-inspired, not conformant | One |
| TerminusDB | WOQL + GraphQL + Document API | Datalog + graph query + REST | None (GraphQL is a spec, not ISO) | **Three** |

Two of the four speak Cypher, and it is tempting to treat that as portability. It is not.
The dialects diverge enough that a non-trivial Neo4j query usually needs rewriting for
LadybugDB — the divergences are catalogued below.

---

## Standards, briefly

**SQL** has been an ISO standard since 1987 and is the only one of these with genuine
cross-vendor portability, though every vendor extends it and PostgreSQL extends it a lot.

**GQL** (ISO/IEC 39075:2024, published April 2024) is the first new ISO database language
standard since SQL. It was heavily influenced by Cypher, and Neo4j's stated strategy is to
evolve Cypher into a GQL-conformant implementation incrementally rather than shipping a
second language. The companion SQL/PGQ extension brings property-graph pattern matching
into SQL itself, which is worth watching: it is the path by which relational engines may
eventually absorb the pattern-matching syntax without adopting the storage model.

**LadybugDB's Cypher is not openCypher-conformant** and does not claim to be. It is
Cypher-shaped, with deliberate departures where the engine's design pulls in a different
direction.

**WOQL** is not standardised at all, and it has three different surface syntaxes depending
on whether you are using the CLI, raw JSON-LD over HTTP, or a client library.

---

## The same question, four ways

> **Q1.** The three packages with the most total commits, counting only contributors based
> in Germany, together with the number of distinct contributors.

### SQL

```sql
SELECT k.name,
       SUM(c.commits)      AS commits,
       COUNT(DISTINCT p.id) AS contributors
FROM package k
JOIN contributes_to c ON c.package_id = k.id
JOIN person p         ON p.id = c.person_id
WHERE p.country = 'DE'
GROUP BY k.name
ORDER BY commits DESC
LIMIT 3;
```

### Cypher (Neo4j)

```cypher
MATCH (p:Person {country: 'DE'})-[c:CONTRIBUTES_TO]->(k:Package)
RETURN k.name AS name,
       sum(c.commits) AS commits,
       count(DISTINCT p) AS contributors
ORDER BY commits DESC
LIMIT 3;
```

### Cypher (LadybugDB)

```cypher
MATCH (p:Person)-[c:ContributesTo]->(k:Package)
WHERE p.country = 'DE'
RETURN k.name AS name,
       sum(c.commits) AS commits,
       count(DISTINCT p) AS contributors
ORDER BY commits DESC
LIMIT 3;
```

Almost identical — but the inline property predicate `{country: 'DE'}` has moved to a
separate `WHERE` clause, because LadybugDB does not accept predicates inside the pattern.

### TerminusDB

Since `Contribution` is reified, this is a genuine aggregation query, which means WOQL:

```javascript
WOQL.select("v:Name", "v:Commits").and(
  WOQL.triple("v:Contribution", "@schema:person",  "v:Person"),
  WOQL.triple("v:Contribution", "@schema:package", "v:Package"),
  WOQL.triple("v:Contribution", "@schema:commits", "v:C"),
  WOQL.triple("v:Person",  "@schema:country", WOQL.string("DE")),
  WOQL.triple("v:Package", "@schema:name",    "v:Name")
).groupBy(["v:Name"], "v:C", "v:CommitList")
 .sum("v:CommitList", "v:Commits")
```

GraphQL can filter and traverse but cannot aggregate across a group like this, so the
Document API is out and GraphQL is out. That three-interface split is TerminusDB's
defining ergonomic feature and its defining ergonomic cost: you must know which tool the
question needs before you can write it.

---

> **Q2.** Every package reachable from `web-framework` through one to five `DependsOn`
> hops, excluding optional dependencies.

This is where the four genuinely diverge.

### SQL — recursive CTE

```sql
WITH RECURSIVE reachable AS (
    SELECT d.depends_id AS id, 1 AS depth
    FROM depends_on d
    JOIN package k ON k.id = d.package_id
    WHERE k.name = 'web-framework' AND NOT d.is_optional

    UNION ALL

    SELECT d.depends_id, r.depth + 1
    FROM reachable r
    JOIN depends_on d ON d.package_id = r.id
    WHERE r.depth < 5 AND NOT d.is_optional
)
SELECT DISTINCT k.name, MIN(r.depth) AS depth
FROM reachable r JOIN package k ON k.id = r.id
GROUP BY k.name ORDER BY depth;
```

Correct, and about four times the code. More importantly, each level re-joins the whole
`depends_on` table, and there is no cycle protection — on a graph with cycles this runs
forever unless you carry a visited-path array and check it, which adds more code again.

### Cypher (Neo4j)

```cypher
MATCH (start:Package {name: 'web-framework'})-[r:DEPENDS_ON*1..5]->(k:Package)
WHERE all(x IN r WHERE x.is_optional = false)
RETURN DISTINCT k.name, length(r) AS depth
ORDER BY depth;
```

### Cypher (LadybugDB)

```cypher
MATCH (start:Package)-[r:DependsOn*1..5 (rel, node | WHERE rel.is_optional = false)]->(k:Package)
WHERE start.name = 'web-framework'
RETURN DISTINCT k.name, length(r) AS depth
ORDER BY depth;
```

LadybugDB's inline recursive filter `(rel, node | WHERE …)` is nicer than Neo4j's here:
the predicate is pushed *into* the traversal, so a failing edge prunes the search
immediately instead of being filtered after the paths are built. Neo4j's `all(x IN r …)`
evaluates once the path is complete.

Two semantic differences to be careful about:

- Neo4j's variable-length patterns return **trails** (no repeated relationships).
  LadybugDB returns **walks** (edges may repeat), and you filter with `is_trail(p)` or
  `is_acyclic(p)` if you need otherwise. Same query, different answers on a cyclic graph.
- LadybugDB **requires an upper bound**. Unbounded `*` is not permitted, and the default
  cap is 30. Neo4j permits `-[*]->`, which its own tutorial lists as an anti-pattern, so
  arguably LadybugDB is protecting you from a foot-gun Neo4j leaves loaded.

### TerminusDB

WOQL has a `path` operator with a regex-like pattern language, and GraphQL exposes
generated `_path_to_<Class>` fields. Both handle reachability. Neither has Cypher's
ergonomics for "give me the depth and the intermediate nodes" in one shot.

---

## Cypher dialect divergence: Neo4j vs LadybugDB

If you are porting queries in either direction, this is the table that matters.

| Feature | Neo4j | LadybugDB |
|---|---|---|
| Schema | Optional | **Required** |
| Multiple labels | `(:Person:Employee)` | Not supported — one table per node |
| `labels(n)` | Returns a list | Returns a **STRING**; prefer `label(n)` |
| Node id | `elementId(n)` | `id(n)` |
| List comprehension | `[x IN list \| expr]` | `list_transform(list, x -> expr)` |
| Remove a property | `REMOVE n.p` | `SET n.p = NULL` |
| Merge a map into a node | `SET n += {…}` | Not supported |
| `FOREACH` | Supported | Use `UNWIND` |
| `CALL { … }` subquery | Supported | **Not supported** |
| Subqueries | Full | `EXISTS { }` and `COUNT { }` only |
| Load CSV | `LOAD CSV FROM` | `LOAD FROM` — any format, not just CSV |
| Metadata | `SHOW FUNCTIONS`, `SHOW INDEXES` | `CALL show_functions()`, `CALL show_indexes()` |
| Unbounded paths | `-[*]->` allowed | Upper bound required, default cap 30 |
| Path semantics | Trail (no repeated edges) | **Walk**; use `is_trail()` / `is_acyclic()` |
| Shortest path | `shortestPath((a)-[*]-(b))` | `-[:R* SHORTEST 1..5]->` in the pattern |
| `WHERE` inside a pattern | `(n:Person WHERE n.age > 30)` | Must be a separate clause |
| Secondary indexes | Range, text, point, full-text, vector | PK, plus FTS and vector extensions |
| Constraints | Uniqueness, existence, key, type | Primary key only |
| Heterogeneous lists | Allowed | **Not allowed** |
| Multi-graph | `USE graph.name` | Separate databases |
| Spatial | `POINT` type and point indexes | **Not supported** |
| `FINISH` | Supported | Use `RETURN COUNT(*)` |
| `HAVING` | Not in Cypher; `WITH … WHERE` | Same |
| Macros | Not supported | **`CREATE MACRO`** |
| Attach external DBs | Not supported | **`ATTACH`** Postgres, DuckDB, SQLite, MySQL, Iceberg, Delta |

**Only LadybugDB has:** `CREATE MACRO` (scalar expressions with default arguments via
`:=`), `LOAD FROM` over Parquet and JSON, `COPY FROM`/`COPY TO`,
`EXPORT DATABASE`/`IMPORT DATABASE`, lambda-based `list_transform`/`list_filter`/`list_reduce`,
and `ATTACH` for cross-database queries.

**Only Neo4j has:** `CALL { … }` subqueries and `CALL { … } IN TRANSACTIONS`, multiple
labels, procedures and user-defined functions, the entire APOC library, spatial types,
and quantified path patterns (`-[:KNOWS]->{1,3}`).

Two parse-level traps in LadybugDB worth flagging because the errors are unhelpful:
`CALL … RETURN … WHERE` is a parse error (pipe through `WITH *` first), and there is a
long list of reserved words including `optional`, `table`, `key`, `count`, `graph`,
`load`, `start`, `to`, `from` and `type`.

---

## TerminusDB's three interfaces

The only database here where choosing the interface is part of writing the query.

| | Document API | GraphQL | WOQL |
|---|---|---|---|
| Shape | REST + JSON | GraphQL | Datalog |
| Best at | CRUD, bulk load, "give me these documents" | Traversal, filtering, app-facing reads | Logic, joins, aggregation, analytics |
| Writes | Yes | Yes (mutations) | Yes |
| Time travel | Yes, via resource path | Yes, via resource path | Yes, via resource path |

The rule of thumb from the tutorial: **Document API to get data in, GraphQL to get data
out, WOQL when the question is genuinely a question.**

**Document API.** CRUD without a query language. `@capture`/`@ref` lets you insert a whole
linked object graph in one commit. Filter-by-example works but is **equality only** — no
ranges, no text search, no traversal. `PUT` is a wholesale replace: omitted properties are
deleted, it is not a merge.

**GraphQL.** Generated automatically from the schema — no resolvers, no codegen. Strong
filtering (`eq`, `startsWith`, `regex`, `allOfTerms`), relationship filters, backlinks via
`_<prop>_of_<Class>`, path queries via `_path_to_<Class>`, `limit`/`offset`, `_count`. Its
limits are real: no aggregation across groups, no "not exists" filter, no comparison
between two branches of the same query, no inline fragments on inheritance (classes are
plain objects, not interfaces), and only offset paging. Mutations pass documents as a JSON
*string* rather than typed inputs, so the Document API is nicer for writes.

**WOQL.** Datalog: shared variables are the join. Around 100 AST operators; the JS client
exposes 110 helpers. It handles what the other two cannot — recursive paths, aggregation
(`count`, `group_by`, `sum`), negation, `opt`, arithmetic, CSV ingestion via `Get`, change
feeds via `added_triple`/`removed_triple`, and atomic read-plus-write in a single query.

Its problems are ergonomic. **Three dialects** with different variable and IRI spelling —
CLI uses capitalised variables and full IRIs, JSON-LD over HTTP uses `{"variable": "Title"}`
with prefixed `@schema:title`, and the client DSL uses `"v:Title"`. Getting the dialect
wrong on the CLI silently returns zero rows rather than erroring. The planner reorders
clauses by default and needs a "generator" pattern to bind variables before filters, or it
raises `api:NoViableMode`.

Also worth knowing: there is **no SPARQL endpoint**, despite the RDF foundation. Turtle
export exists so external SPARQL tools can consume the data, and that is the extent of it.

---

## Expressive power

| | LadybugDB | Neo4j | TerminusDB | PostgreSQL |
|---|---|---|---|---|
| Pattern matching | Yes | Yes | GraphQL paths / WOQL triples | SQL/PGQ only via extension |
| Variable-length traversal | Bounded only | Yes | WOQL `path`, GraphQL `_path_to_` | Recursive CTE |
| Shortest path in the language | `* SHORTEST` | `shortestPath()` + GDS | WOQL path patterns | Hand-written or pgRouting |
| Aggregation | Yes | Yes | WOQL only | Yes |
| Window functions | **No** | **No** | **No** | **Yes** |
| Recursive queries | Pattern recursion | Pattern recursion | WOQL recursion | `WITH RECURSIVE` |
| Subqueries | `EXISTS`/`COUNT` only | Full, incl. `CALL { }` | WOQL nesting | Full, incl. correlated and lateral |
| Set operations | `UNION`, `UNION ALL` | `UNION`, `UNION ALL` | WOQL `or` | `UNION`/`INTERSECT`/`EXCEPT` |
| User-defined functions | `CREATE MACRO` (expressions) | Procedures/UDFs in Java | No | **PL/pgSQL, PL/Python, PL/v8, C …** |
| Stored procedures | No | Via plugins | No | Yes |
| Triggers | No | APOC triggers (Enterprise) | No | Yes |
| Views | No | No | No | Views + materialised views |
| Lambdas over lists | `list_transform/filter/reduce` | `reduce()`, comprehensions | — | Array functions, `LATERAL` |
| Query external systems | **`ATTACH`** | No | No | Foreign data wrappers |

The most consequential row is **window functions**. `ROW_NUMBER`, `RANK`,
`LAG`/`LEAD`, running totals over partitions — none of the three graph databases has
them, and there is no clean workaround. Any analytical query with a ranking-within-group
or period-over-period shape is substantially harder outside SQL. If your workload is
"traverse a bit, then do real analytics", that is a strong argument for keeping the
analytics in PostgreSQL and using the graph engine for the traversal.

Second most consequential is **user-defined functions**. PostgreSQL lets you push
arbitrary logic into the database in half a dozen languages. Neo4j lets you write
procedures in Java and deploy them as plugins. LadybugDB gives you scalar macros only,
and TerminusDB gives you nothing.

---

## Learning curve

Roughly, from easiest to hardest for a developer who already knows SQL:

1. **Cypher (either dialect)** — a day to be productive. ASCII-art patterns are genuinely
   intuitive and the mental shift from "join on keys" to "match a shape" is small. The
   hard part is not the syntax, it is learning to anchor queries and to think about
   traversal cost.
2. **SQL** — already known, but PostgreSQL's advanced surface (window functions, `LATERAL`,
   recursive CTEs, JSONB operators, planner behaviour) takes years to exhaust.
3. **TerminusDB's Document API and GraphQL** — easy individually; the cost is learning
   which of the three interfaces answers which question.
4. **WOQL** — the steepest by a wide margin. Datalog is unfamiliar to most developers, the
   three dialects are actively confusing, the planner needs coaxing, and errors are
   unhelpful. This is the single largest adoption barrier TerminusDB has.

---

Next: [05 · Feature matrix](05-feature-matrix.md)
