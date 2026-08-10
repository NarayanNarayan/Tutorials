# 06 — Query clauses

The clauses that shape a query: `WHERE`, `WITH`, `RETURN`, `ORDER BY`, `SKIP`, `LIMIT`,
`UNWIND`, `UNION`, `CALL`.

---

## Clause order

```
MATCH … WHERE … WITH … WHERE … RETURN … ORDER BY … SKIP … LIMIT
```

`WHERE` always attaches to the clause before it, and always comes **before** `RETURN`.
This is the single most common syntax error for people arriving from SQL.

## WHERE

```cypher
MATCH (k:Package)
WHERE k.stars > 20000 AND k.language = 'Python'
RETURN k.name, k.stars;
```

Operators: `= <> < <= > >=`, `AND OR XOR NOT`, `IS NULL`, `IS NOT NULL`,
`IN`, `STARTS WITH`, `ENDS WITH`, `CONTAINS`, `=~` (regex).

```cypher
MATCH (p:Person) WHERE p.country IN ['Ireland', 'Japan'] RETURN p.name;
MATCH (k:Package) WHERE k.name STARTS WITH 'core' RETURN k.name;
MATCH (k:Package) WHERE k.description CONTAINS 'graph' RETURN k.name;
MATCH (k:Package) WHERE k.name =~ '.*-kit' RETURN k.name;
```

Pattern predicates need `EXISTS` (see [08](../08-subqueries-macros/)):

```cypher
MATCH (k:Package)
WHERE NOT EXISTS { MATCH ()-[:DependsOn]->(k) }
RETURN k.name ORDER BY k.name;
```
```
┌───────────────┐
│ k.name        │
├───────────────┤
│ auth-guard    │
│ cache-store   │
│ cli-kit       │
│ ml-toolkit    │
│ orm-lite      │
│ test-runner   │
│ viz-plot      │
│ web-framework │
└───────────────┘
```

## WITH

`WITH` is the pipe: it projects intermediate results and lets you filter on aggregates.

```cypher
MATCH (p:Person)-[c:ContributesTo]->(k:Package)
WITH p, sum(c.commits) AS total
WHERE total > 2000
RETURN p.name, total ORDER BY total DESC;
```
```
┌─────────────┬────────┐
│ p.name      │ total  │
│ STRING      │ INT128 │
├─────────────┼────────┤
│ Chen Wei    │ 6770   │
│ Ada Reyes   │ 6720   │
│ Hana Sato   │ 4320   │
│ Fay Ndlovu  │ 3690   │
│ Dana Okafor │ 3550   │
└─────────────┴────────┘
```

There is no `HAVING`; `WITH … WHERE` is how you filter an aggregate.

Anything not carried through `WITH` goes out of scope — a frequent source of
"Variable x is not in scope".

`WITH *` carries everything, which is how you filter a `CALL`:

```cypher
CALL show_tables() WITH * WHERE name = 'Package' RETURN name, type;
```

## RETURN

```cypher
RETURN k.name AS package, k.stars AS stars      -- alias
RETURN DISTINCT k.language                       -- dedupe
RETURN *                                         -- everything in scope
RETURN count(*)                                  -- aggregate
```

Aliases become the column names. Remember reserved words: `AS table` and `AS acyclic`
are parser errors.

## ORDER BY, SKIP, LIMIT

```cypher
MATCH (k:Package)
RETURN k.name, k.downloads
ORDER BY k.downloads DESC, k.name ASC
SKIP 2 LIMIT 3;
```

`ASC` is the default. Multiple keys break ties left to right. `NULL` sorts last on
`DESC`. Always pair `SKIP` with a deterministic `ORDER BY`, or paging drifts.

## UNWIND

Expand a list into rows — the replacement for Neo4j's `FOREACH`, which does not exist.

```cypher
MATCH (p:Person)
UNWIND p.languages AS lang
RETURN lang, count(*) AS n ORDER BY n DESC, lang LIMIT 4;
```
```
┌────────┬───────┐
│ lang   │ n     │
├────────┼───────┤
│ Python │ 4     │
│ Rust   │ 3     │
│ C++    │ 2     │
│ Go     │ 2     │
└────────┴───────┘
```

`UNWIND` an empty list produces no rows, which silently drops that input row.

It also drives bulk writes from a parameter list:

```cypher
UNWIND $rows AS row
CREATE (:Person {name: row.name, country: row.country});
```

## UNION and UNION ALL

```cypher
MATCH (p:Person)   RETURN 'Person'  AS node_table, count(*) AS n
UNION ALL
MATCH (k:Package)  RETURN 'Package' AS node_table, count(*) AS n
UNION ALL
MATCH (c:Company)  RETURN 'Company' AS node_table, count(*) AS n;
```
```
┌────────────┬───────┐
│ node_table │ n     │
├────────────┼───────┤
│ Person     │ 10    │
│ Package    │ 12    │
│ Company    │ 4     │
└────────────┴───────┘
```

`UNION` deduplicates; `UNION ALL` does not. Column names and types must match across
branches — and note `AS table` would fail here, hence `node_table`.

## CALL

`CALL` invokes a procedure, not a subquery. Neo4j's `CALL { … }` subquery is **not
supported**.

```cypher
CALL show_tables() RETURN *;
CALL table_info('Package') RETURN *;
CALL show_functions() RETURN * LIMIT 5;
CALL db_version() RETURN *;
CALL show_sequences() RETURN *;
CALL show_connection('ContributesTo') RETURN *;
CALL show_official_extensions() RETURN *;
```

These replace Neo4j's `SHOW` statements. To filter one, pipe through `WITH *`.

## EXPLAIN and PROFILE

```cypher
EXPLAIN MATCH (p:Person)-[:ContributesTo]->(k:Package) RETURN p.name, k.name;
PROFILE MATCH (p:Person)-[:ContributesTo]->(k:Package) RETURN p.name, k.name;
```

`EXPLAIN` shows the plan; `PROFILE` runs it and annotates with real row counts. See
[15-performance](../15-performance/).

## Gotchas

| Gotcha | Detail |
|---|---|
| `RETURN … WHERE` | `WHERE` comes first. |
| `HAVING` | Does not exist. Use `WITH … WHERE`. |
| Variable out of scope after `WITH` | Carry it explicitly, or use `WITH *`. |
| `CALL { … }` subquery | Not supported. `EXISTS`/`COUNT` only. |
| `FOREACH` | Not supported. Use `UNWIND`. |
| `UNWIND` on an empty list | Produces zero rows and drops the input row. |
| Reserved aliases | `AS table`, `AS acyclic`, `AS key` all fail. |

**Next:** [07 — Functions](../07-functions/)
