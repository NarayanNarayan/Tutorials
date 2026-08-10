# Filtering

`WHERE`, the full operator set, predicate functions, three-valued logic, and string matching.

## Prerequisites

`00-setup/SampleDataset.cypher` loaded. All files are read-only;
`RegularExpressions.cypher` temporarily creates and then drops a full-text index.

## Topics Covered

1. **WHERE** - placement, what it can reference, and why placement changes results
2. **Operators** - comparison, arithmetic, string, list, boolean, CASE, precedence
3. **Predicates** - `ALL` / `ANY` / `NONE` / `SINGLE`, `EXISTS { }`, `COUNT { }`
4. **NULL Handling** - three-valued logic and every place it surprises you
5. **Regular Expressions** - `=~`, index-friendly string operators, full-text search

## Files

- `WhereClause.cypher` - where filters can appear and how the planner treats them
- `Operators.cypher` - the complete operator reference with precedence
- `Predicates.cypher` - list predicates, pattern predicates, `EXISTS` vs `COUNT`
- `NullHandling.cypher` - null semantics in comparisons, aggregates, sorting, writes
- `RegularExpressions.cypher` - regex syntax, string operators, full-text and APOC helpers

## Key Concepts

### Where a WHERE Can Go

| Position | Effect |
| --- | --- |
| After `MATCH` | filters matched rows |
| After `WITH` | filters an intermediate result - Cypher's `HAVING` |
| After `OPTIONAL MATCH` | part of the optional **pattern**, not a row filter |
| Inline in a pattern: `(m:Movie WHERE m.released > 2000)` | filters that element |
| Inside `[(a)-->(b) WHERE ... \| b.x]` | filters the comprehension |
| Inside `EXISTS { ... WHERE ... }` | filters the subquery |

### Operator Precedence (highest first)

```
.  []            property access, index
^                exponentiation
unary + -
*  /  %
+  -
=~ IN STARTS WITH ENDS WITH CONTAINS IS NULL IS NOT NULL
=  <>  <  >  <=  >=
NOT
AND
XOR
OR
```

Note `<>` for "not equal" - `!=` is a syntax error.

### Three-Valued Logic

`null` means *unknown*. `WHERE` keeps a row only when the predicate is `TRUE`, so a `null`
predicate drops it just as `FALSE` would.

| Expression | Result |
| --- | --- |
| `null = null` | `null` |
| `null <> null` | `null` |
| `null > 5` | `null` |
| `true AND null` | `null` |
| `false AND null` | `false` |
| `true OR null` | `true` |
| `NOT null` | `null` |
| `null IN [1,2]` | `null` |

Consequence: `WHERE NOT m.tagline CONTAINS 'x'` excludes movies **with no tagline at all**. If you
want the true complement, write `WHERE m.tagline IS NULL OR NOT m.tagline CONTAINS 'x'`.

### Null in Aggregates

| Function | Over zero rows | Nulls in input |
| --- | --- | --- |
| `count(*)` | 0 | counts every row |
| `count(expr)` | 0 | skips nulls |
| `sum()` | 0 | skips nulls |
| `avg()`, `min()`, `max()` | `null` | skips nulls |
| `collect()` | `[]` | skips nulls |

### Predicate Functions

| Function | Meaning | Over an empty list |
| --- | --- | --- |
| `ALL(x IN l WHERE p)` | every element | `true` |
| `ANY(x IN l WHERE p)` | at least one | `false` |
| `NONE(x IN l WHERE p)` | no element | `true` |
| `SINGLE(x IN l WHERE p)` | exactly one | `false` |

### EXISTS vs COUNT vs OPTIONAL MATCH

| Question | Use | Cost |
| --- | --- | --- |
| "is there at least one?" | `EXISTS { }` | stops at the first match |
| "how many?" | `COUNT { }` | counts them all |
| "give me them, or null" | `OPTIONAL MATCH` | materializes every match |

Using `COUNT { ... } > 0` where `EXISTS { ... }` would do is expensive on high-degree nodes.

`exists(n.property)` - the *function* - was removed in Neo4j 5. Use `n.property IS NOT NULL`.
`EXISTS { pattern }` - the *subquery* - is current and unrelated.

### String Matching and Indexes

| Operator | Index it can use |
| --- | --- |
| `=` | range |
| `STARTS WITH` | range (a prefix is a range) |
| `ENDS WITH` | text |
| `CONTAINS` | text |
| `=~` (regex) | **none** - always scans |
| `db.index.fulltext.queryNodes` | full-text |

`=~` is anchored: the pattern must match the whole string, so `'Matrix'` matches nothing while
`'.*Matrix.*'` does. Inline flags go at the front: `(?i)` for case-insensitive.

All string operators are case-sensitive. `toLower(x) CONTAINS 'y'` works but defeats the index -
either store a normalized copy and index that, or use a full-text index, which folds case for you.

## Best Practices

1. Use `IS NULL` / `IS NOT NULL`; comparing to `null` with `=` is always `null`
2. When negating a predicate on an optional property, handle the null case explicitly
3. Filter as early as possible, but remember post-aggregation filters cannot be pushed down
4. Prefer `EXISTS { }` over `COUNT { } > 0` and over `OPTIONAL MATCH` + count
5. Prefer `STARTS WITH` / `CONTAINS` over an equivalent regex - only they can use an index
6. Parenthesize mixed `AND`/`OR` even when precedence would do the right thing
7. Watch integer division: `runtime / 60` truncates, `runtime / 60.0` does not
8. Do not rely on boolean short-circuiting for safety; use `CASE` when a guard is essential
9. Use `coalesce()` to give missing values a display default
10. For ranked, fuzzy, or case-insensitive search, use a full-text index rather than a regex

## Next

[`../05-clauses/`](../05-clauses/) - WITH, UNWIND, aggregation, UNION, and subqueries.
