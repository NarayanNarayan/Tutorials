# 07 — Functions

LadybugDB ships a large function library — closer to DuckDB's than Neo4j's. List the
lot with:

```cypher
CALL show_functions() RETURN * LIMIT 20;
```

(It returns one row per overload, so the raw list is long and repetitive.)

---

## Aggregates

```cypher
MATCH (k:Package)
RETURN count(*) AS n, avg(k.stars) AS avg_stars, min(k.stars) AS mn, max(k.stars) AS mx;
```

| Function | Notes |
|---|---|
| `count(*)`, `count(x)` | `count(x)` skips NULLs. |
| `sum(x)` | `INT64` in, **`INT128`** out. |
| `avg(x)` | Returns `DOUBLE`. |
| `min(x)`, `max(x)` | |
| `collect(x)` | Gather values into a list. |
| `histogram(x, …)` | Bucketed counts. |
| `percentile_cont(x, p)` | Continuous percentile. |

```cypher
MATCH (k:Package) RETURN collect(k.language) AS langs;
```
```
┌───────────────────────────────────────────────────────────────────────┐
│ langs                                                                 │
│ STRING[]                                                              │
├───────────────────────────────────────────────────────────────────────┤
│ [C++,C++,Rust,Rust,Python,Python,Python,Python,Go,Go,TypeScript,Rust] │
└───────────────────────────────────────────────────────────────────────┘
```

> ### `count_if` is not an aggregate
> Despite the name, `count_if(predicate)` is a **scalar** returning `0` or `1` per row:
>
> ```cypher
> MATCH (k:Package) RETURN count_if(k.stars > 10000) AS big;
> ```
> ```
> ┌───────┐
> │ big   │
> │ UINT8 │      -- 12 rows of 0/1, not a single count
> ├───────┤
> │ 1     │
> │ 1     │
> │ …     │
> ```
>
> To actually count matches, either filter and `count(*)`, or sum it:
> ```cypher
> MATCH (k:Package) WHERE k.stars > 10000 RETURN count(*) AS big;
> MATCH (k:Package) RETURN sum(count_if(k.stars > 10000)) AS big;
> ```

## Lists

All list functions take the `list_` prefix, and higher-order ones take **lambdas** —
there are no list comprehensions.

```cypher
RETURN list_sort([3,1,2])                    AS s1,   -- [1,2,3]
       list_distinct([1,1,2])                AS s2,   -- [1,2]
       list_sum([1,2,3])                     AS s3,   -- 6
       list_filter([1,2,3,4], x -> x > 2)    AS s4,   -- [3,4]
       list_reduce([1,2,3], (x,y) -> x + y)  AS s5,   -- 6
       list_transform([1,2], x -> x * 10)    AS s6;   -- [10,20]
```

Also: `list_append` `list_prepend` `list_concat` `list_contains` `list_position`
`list_reverse` `list_slice` `list_unique` `list_product` `list_any_value`
`list_to_string` `list_has_all` `cardinality`.

`list_transform` is what replaces `[x IN list | expr]`:

```cypher
MATCH p = (a:Package {name:'viz-plot'})-[:DependsOn*1..3]->(b:Package {name:'core-utils'})
RETURN list_transform(nodes(p), x -> x.name) AS chain;
```

## Arrays and vectors

Fixed-length `ARRAY` has its own family, used by vector search:

| Function | Purpose |
|---|---|
| `array_cosine_similarity(a, b)` | Cosine similarity |
| `array_distance(a, b)` | Euclidean distance |
| `array_squared_distance(a, b)` | Squared Euclidean |
| `array_dot_product(a, b)` / `array_inner_product(a, b)` | Dot product |
| `array_cross_product(a, b)` | Cross product |

```cypher
RETURN array_cosine_similarity(
  CAST([1.0,0.0,0.0,0.0] AS FLOAT[4]),
  CAST([1.0,0.0,0.0,0.0] AS FLOAT[4])) AS cos;
```
```
┌──────────┐
│ cos      │
│ FLOAT    │
├──────────┤
│ 1.000000 │
└──────────┘
```

Both arguments must be the same fixed-width array type — hence the `CAST`.

## Strings

```cypher
RETURN upper('ada')                    AS up,    -- ADA
       initcap('ada reyes')            AS ic,    -- Ada reyes
       levenshtein('kitten','sitting') AS lev,   -- 3
       concat('a','b','c')             AS cc,    -- abc
       lpad('7', 3, '0')               AS pad;   -- 007
```

Also: `lower` `ltrim` `rtrim` `trim` `left` `right` `substring` `replace` `reverse`
`split_part` `starts_with` `ends_with` `contains` `regexp_matches` `regexp_replace`
`string_split` `size` `md5` `sha256` `concat_ws` `octet_length`.

Note `initcap('ada reyes')` gives `Ada reyes` — it capitalises the first letter of the
*string*, not of each word.

## Dates and times

```cypher
RETURN date_part('year', date('2026-08-11')) AS yr,     -- 2026
       dayname(date('2026-08-11'))           AS dn,     -- Tuesday
       last_day(date('2026-08-11'))          AS ld,     -- 2026-08-31
       make_date(2026, 8, 11)                AS md;     -- 2026-08-11
```

Also: `current_date()` `current_timestamp()` `date_trunc` `datepart` `monthname`
`epoch_ms` `century` `to_epoch_ms`. Arithmetic with `INTERVAL` works directly:

```cypher
MATCH (p:Person) RETURN p.joined + interval('1 year') AS anniversary LIMIT 1;
```

## Null handling and conditionals

```cypher
RETURN coalesce(NULL, 'fallback') AS co,   -- fallback
       ifnull(NULL, 0)            AS inl,  -- 0
       nullif(5, 5)               AS nl;   -- NULL
```

`CASE` works as expected:

```cypher
MATCH (k:Package)
RETURN k.name,
       CASE WHEN k.stars > 20000 THEN 'popular'
            WHEN k.stars > 10000 THEN 'growing'
            ELSE 'niche' END AS tier
ORDER BY k.stars DESC LIMIT 4;
```

> `greatest()` and `least()` are **not** general varargs functions here. They accept
> only `(DATE, DATE)` and `(TIMESTAMP, TIMESTAMP)`:
>
> ```cypher
> RETURN greatest(1, 5, 3);
> -- Binder exception: Function GREATEST did not receive correct arguments:
> -- Actual:   (INT64,INT64,INT64)
> -- Expected: (DATE,DATE) -> DATE
> --           (TIMESTAMP,TIMESTAMP) -> TIMESTAMP
> ```
>
> For numbers use `CASE`, or `list_sort([...])` and take an end element.

## Graph functions

| Function | Returns |
|---|---|
| `label(n)` | The node's table name |
| `labels(n)` | Same thing — see below |
| `id(n)` | Internal id |
| `offset(n)` | Node offset within its table |
| `nodes(p)` / `rels(p)` | Path elements |
| `length(p)` | Hop count |
| `is_trail(p)` / `is_acyclic(p)` | Path predicates |
| `end_node(r)` | Destination node |
| `keys(n)` | Property names |

> The documentation says `labels()` was replaced by `label()`. In 0.19.1 **both exist**
> and return the same `STRING`:
>
> ```cypher
> MATCH (n:Person) RETURN label(n) AS singular, labels(n) AS plural LIMIT 1;
> ```
> ```
> ┌──────────┬────────┐
> │ singular │ plural │
> │ STRING   │ STRING │
> ├──────────┼────────┤
> │ Person   │ Person │
> └──────────┴────────┘
> ```
>
> Note `labels()` returns a **STRING, not a list** — so it is not Neo4j-compatible
> despite the name. A node belongs to exactly one table here. Prefer `label()`.

## Utility

```cypher
RETURN gen_random_uuid() AS id, md5('abc') AS hash;
```
```
┌──────────┬──────────────────────────────────┐
│ id       │ hash                             │
├──────────┼──────────────────────────────────┤
│ …uuid…   │ 900150983cd24fb0d6963f7d28e17f72 │
└──────────┴──────────────────────────────────┘
```

Also `cast` `hash` `error` `constant_or_null` `nextval` `currval` `db_version`
`current_setting` `catalog_version` `disk_info` `file_info`.

## Gotchas

| Gotcha | Detail |
|---|---|
| `count_if` | A scalar 0/1, not an aggregate. Wrap in `sum()`. |
| `greatest`/`least` | Dates and timestamps only. |
| `labels()` | Returns a `STRING`, not a list. |
| List comprehensions | Do not exist. Use `list_transform`. |
| `sum()` widening | Returns `INT128`. |
| `AS sorted` | `sorted` is reserved — parser error. |
| `initcap` | Capitalises the string, not each word. |

**Next:** [08 — Subqueries & macros](../08-subqueries-macros/)
