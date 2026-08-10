# Clauses: Pipelines, Aggregation, and Subqueries

`WITH`, `UNWIND`, aggregation, `ORDER BY`/`SKIP`/`LIMIT`, `UNION`, and `CALL` subqueries - the
machinery for building multi-stage queries.

## Prerequisites

`00-setup/SampleDataset.cypher` loaded. All files are read-only; `OrderSkipLimit.cypher`
temporarily creates and drops one index.

## Topics Covered

1. **WITH** - the pipeline boundary, projection, `HAVING`, mid-query `LIMIT`
2. **UNWIND** - lists into rows, the bulk-load pattern, empty-list pitfalls
3. **Aggregation** - implicit grouping, `collect`, percentiles, conditional aggregation
4. **ORDER BY / SKIP / LIMIT** - sorting, pagination, index-backed ordering
5. **UNION** - combining result sets, and the alternatives that usually beat it
6. **CALL Subqueries** - per-row execution, top-N per group, `OPTIONAL CALL`

## Files

- `With.cypher` - projection, `HAVING`, chaining, mid-query pagination
- `Unwind.cypher` - list expansion, bulk writes, cardinality effects
- `Aggregation.cypher` - every aggregate function and the grouping rules
- `OrderSkipLimit.cypher` - sort order, keyset pagination, LIMIT placement
- `Union.cypher` - `UNION` vs `UNION ALL`, and when a label expression is better
- `CallSubqueries.cypher` - correlated subqueries, nesting, scoping

## Key Concepts

### There Is No GROUP BY

In any `RETURN` or `WITH` that contains an aggregate, every non-aggregating expression becomes a
grouping key automatically:

```cypher
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
RETURN g.name, count(m)        // grouped by g.name
RETURN g.name, m.title, count(m)   // grouped by BOTH - count is always 1
```

Adding a column to a `RETURN` silently changes the grouping. This is the single most common cause
of "my counts are wrong".

### WITH Is HAVING

`WHERE` cannot follow `RETURN`, so filtering on an aggregate means aggregating in a `WITH` first:

```cypher
MATCH (p:Person)-[:ACTED_IN]->(m:Movie)
WITH p, count(m) AS films
WHERE films >= 4                  // this is HAVING
RETURN p.name, films
```

`WITH` also *drops* everything you do not list. That is a feature - it keeps the row width small
between stages - but referencing a dropped variable is a compile error.

### Aggregate Functions

| Function | Notes |
| --- | --- |
| `count(*)` / `count(expr)` | `count(*)` counts rows; `count(expr)` skips nulls |
| `sum()` | 0 over no rows |
| `avg()`, `min()`, `max()` | `null` over no rows; `min`/`max` work on strings and dates |
| `collect()` | skips nulls; respects a preceding `ORDER BY` |
| `stDev()` / `stDevP()` | sample (n-1) / population (n) |
| `percentileDisc()` / `percentileCont()` | actual value / interpolated |

Add `DISTINCT` inside the call - `count(DISTINCT m)`, `collect(DISTINCT g.name)` - to deduplicate
the values fed to that one function.

### Conditional Aggregation

Cypher has no `FILTER` clause. Put a `CASE` inside the aggregate:

```cypher
count(CASE WHEN m.released >= 2000 THEN 1 END)      // count only matching rows
sum(CASE WHEN m.revenue > m.budget THEN 1 ELSE 0 END)
collect(CASE WHEN m.released < 2000 THEN m.title END)
```

### Top-N Per Group

Two ways. A `CALL` subquery is clearer:

```cypher
MATCH (g:Genre)
CALL (g) {
  MATCH (g)<-[:IN_GENRE]-(m:Movie)
  RETURN m.title AS title ORDER BY m.revenue DESC LIMIT 3
}
RETURN g.name, collect(title)
```

Order-collect-slice works on any version:

```cypher
MATCH (g:Genre)<-[:IN_GENRE]-(m:Movie)
WITH g, m ORDER BY m.revenue DESC
WITH g, collect(m.title)[0..3] AS top3
RETURN g.name, top3
```

### CALL Subquery Syntax

| Form | Versions |
| --- | --- |
| `CALL (x) { ... }` | 5.23+ (variable-scope clause, preferred) |
| `CALL () { ... }` | 5.23+ , explicitly uncorrelated |
| `CALL { WITH x ... }` | all 5.x (deprecated from 5.23) |
| `OPTIONAL CALL (x) { ... }` | 5.23+ , keeps the row when the subquery returns nothing |

A subquery runs **once per incoming row**. Returning N rows multiplies the outer row N times;
returning zero rows eliminates it. Aggregating inside the subquery guarantees exactly one row,
which is the pre-5.23 way to get `OPTIONAL CALL` behaviour.

### LIMIT Placement

`LIMIT` in a `WITH` truncates *before* the next stage runs:

```cypher
MATCH (m:Movie)
WITH m ORDER BY m.revenue DESC LIMIT 3   // only 3 movies survive
MATCH (m)<-[:ACTED_IN]-(p:Person)        // expansion touches 3, not all
```

The same `LIMIT` at the end expands everything and then discards. On a large graph this is the
difference between milliseconds and minutes.

### Pagination

`SKIP n` computes and discards `n` rows, so deep pagination is O(offset). For large offsets use
keyset pagination instead - carry the last sort value forward and seek past it:

```cypher
MATCH (m:Movie) WHERE m.title > $lastSeenTitle
RETURN m.title ORDER BY m.title LIMIT 20
```

`SKIP` without a deterministic, unique `ORDER BY` produces overlapping pages. Add a tiebreaker.

### UNION Rules

1. Every branch returns the same column names in the same order
2. `UNION` deduplicates whole rows; `UNION ALL` does not
3. A trailing `ORDER BY`/`SKIP`/`LIMIT` applies to the combined result
4. A top-level `UNION` ends the query - nest it in a `CALL` subquery to keep processing

Before reaching for `UNION`, check whether relationship-type alternation
(`-[:DIRECTED|WROTE]->`), a label expression (`:Movie|Genre`), or a `CASE` says it more directly.

## Best Practices

1. Aggregate in a `WITH`, filter the aggregate with the following `WHERE`
2. Watch what you add to a `RETURN` alongside an aggregate - it joins the grouping key
3. Use `count(DISTINCT x)` when two expansions have multiplied your rows
4. Put `LIMIT` as early in the pipeline as correctness allows
5. Use keyset pagination beyond a few hundred pages
6. Always pair `SKIP` with a unique, deterministic `ORDER BY`
7. Prefer `CALL` subqueries over collect/slice for top-N per group - the intent is visible
8. Use `UNION ALL` when branches cannot overlap; `UNION` pays to deduplicate
9. `UNWIND` on an empty list produces zero rows and kills the query - guard it
10. `UNWIND $rows AS row` with a parameter list is the only sane way to bulk load

## Next

[`../06-functions/`](../06-functions/) - the built-in function library.
