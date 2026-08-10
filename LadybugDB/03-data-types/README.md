# 03 — Data types

LadybugDB's type system follows PostgreSQL more than Neo4j's. Types are declared in the
schema, checked on write, and reported in every result header — the shell prints the
type under each column name, which is a genuinely useful habit to lean on.

---

## Numeric

| Type | Notes |
|---|---|
| `INT8` `INT16` `INT32` `INT64` `INT128` | Signed. `INT` is an alias for `INT32`. |
| `UINT8` `UINT16` `UINT32` `UINT64` | Unsigned. |
| `FLOAT` | 4 bytes. Aliases `REAL`, `FLOAT4`. |
| `DOUBLE` | 8 bytes. Alias `FLOAT8`. |
| `DECIMAL(p, s)` | Exact fixed-point. Use for money. |

```cypher
RETURN CAST(1 AS INT8) AS i8, CAST(3.14 AS DECIMAL(5,2)) AS dec;
```
```
┌──────┬───────────────┐
│ i8   │ dec           │
│ INT8 │ DECIMAL(5, 2) │
├──────┼───────────────┤
│ 1    │ 3.14          │
└──────┴───────────────┘
```

Watch the widening: `sum()` over `INT64` returns `INT128`.

```cypher
MATCH (p:Person)-[c:ContributesTo]->() RETURN sum(c.commits) AS total;
```
```
┌────────┐
│ total  │
│ INT128 │
└────────┘
```

## Text and binary

| Type | Notes |
|---|---|
| `STRING` | Variable-length UTF-8. No length limit to declare. |
| `UUID` | 16 bytes, RFC 4122. |
| `BLOB` | Binary. Alias `BYTEA`. |

```cypher
RETURN uuid('a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11') AS id;
```

## Temporal

| Type | Literal |
|---|---|
| `DATE` | `date('2026-08-11')` |
| `TIMESTAMP` | `timestamp('2026-08-11 10:30:00')` |
| `INTERVAL` | `interval('1 year 2 days')`. Alias `DURATION`. |

```cypher
RETURN interval('1 year 2 days') AS iv, timestamp('2026-08-11 10:30:00') AS ts;
```
```
┌───────────────┬─────────────────────┐
│ iv            │ ts                  │
│ INTERVAL      │ TIMESTAMP           │
├───────────────┼─────────────────────┤
│ 1 year 2 days │ 2026-08-11 10:30:00 │
└───────────────┴─────────────────────┘
```

Timestamp variants exist for timezone handling (`TIMESTAMP_TZ`, `TIMESTAMP_NS`,
`TIMESTAMP_MS`, `TIMESTAMP_SEC`). Date arithmetic works directly:

```cypher
MATCH (p:Person) RETURN p.name, p.joined + interval('1 year') AS anniversary LIMIT 2;
```

## Boolean and NULL

`BOOL` is `true`/`false`. `NULL` means unknown and propagates through expressions —
`NULL = NULL` is `NULL`, not `true`. Test with `IS NULL` / `IS NOT NULL`.

There is no `REMOVE`; clear a property with `SET n.prop = NULL`.

## Collections

### LIST — variable length, homogeneous

```cypher
CREATE NODE TABLE Person (name STRING PRIMARY KEY, languages STRING[]);
```
```cypher
MATCH (p:Person) RETURN p.name, p.languages LIMIT 2;
```
```
┌──────────────┬──────────────┐
│ p.name       │ p.languages  │
│ STRING       │ STRING[]     │
├──────────────┼──────────────┤
│ Ada Reyes    │ [C++,Rust]   │
│ Bo Lindqvist │ [Python]     │
└──────────────┴──────────────┘
```

**Elements must all be the same type** — unlike Neo4j, a list cannot mix strings and
integers. Indexing is **1-based**: `p.languages[1]` is the first element.

### ARRAY — fixed length

```cypher
embedding FLOAT[4]
```

Fixed-size, which is what the vector index requires. See
[09-indexes-search](../09-indexes-search/).

### STRUCT — fixed named fields

```cypher
hq STRUCT(city STRING, country STRING)
```
```cypher
MATCH (c:Company) RETURN c.name, c.hq.city AS city, c.hq.country AS country;
```
```
┌──────────────────┬───────────┬──────────────┐
│ c.name           │ city      │ country      │
├──────────────────┼───────────┼──────────────┤
│ Aurora Compute   │ Kyoto     │ Japan        │
│ Kestrel Data     │ Cape Town │ South Africa │
│ Meridian Systems │ Toronto   │ Canada       │
│ Northwind Labs   │ Dublin    │ Ireland      │
└──────────────────┴───────────┴──────────────┘
```

Dot access. Literal form is `{city: 'Dublin', country: 'Ireland'}`.

### MAP — dynamic keys

```cypher
RETURN map([1,2], ['x','y']) AS mp;
```

Keys and values are each uniformly typed. Use `STRUCT` when the fields are known,
`MAP` when they are not.

### UNION

Holds one of several typed alternatives — rare in practice.

## JSON

The `json` extension adds a native `JSON` type for genuinely unstructured data:

```cypher
INSTALL json; LOAD json;
```

Reach for it when the shape varies per row. If the shape is stable, use `STRUCT` —
you keep type checking and columnar storage.

## Graph types

These appear in results rather than schemas:

| Type | What it is |
|---|---|
| `NODE` | A whole node, with `_ID` and `_LABEL` |
| `REL` | A relationship, with `_SRC`, `_DST`, `_ID`, `_LABEL` |
| `RECURSIVE_REL` | A path of arbitrary length |

```cypher
MATCH p = (a:Package {name:'viz-plot'})-[:DependsOn*1..3]->(b:Package {name:'core-utils'})
RETURN nodes(p) AS ns;
```
```
┌──────────────────────────────────────────────────────────────┐
│ ns                                                           │
│ NODE[]                                                       │
├──────────────────────────────────────────────────────────────┤
│ [{_ID: 1:6, _LABEL: Package, name: viz-plot, ...}, ...]      │
└──────────────────────────────────────────────────────────────┘
```

Returning whole nodes is convenient and expensive — it materialises every column.
Return the properties you need instead.

## Casting

```cypher
RETURN CAST('42' AS INT64) AS n, CAST(3.7 AS INT64) AS rounded;
```
```
┌───────┬─────────┐
│ n     │ rounded │
│ INT64 │ INT64   │
├───────┼─────────┤
│ 42    │ 4       │
└───────┴─────────┘
```

Note that casting a float to an integer **rounds**, it does not truncate — `3.7`
becomes `4`. Use `floor()` if you want truncation.

`CAST(x AS TYPE)` is also how you build a typed array literal for vector search:

```cypher
CAST([0.20, 0.85, 0.45, 0.12] AS FLOAT[4])
```

## Type gotchas

| Gotcha | Detail |
|---|---|
| Heterogeneous lists | Rejected. All elements must share a type. |
| 1-based indexing | `list[1]` is the first element. |
| `sum()` widens | `INT64` in, `INT128` out. |
| `FLOAT` vs `DOUBLE` | Vector indexes want `FLOAT[n]`; be explicit. |
| `NULL` comparisons | `NULL = NULL` is `NULL`. Use `IS NULL`. |
| Money in `DOUBLE` | Use `DECIMAL(p, s)`. |
| Empty list vs NULL | `[]` is an empty list and round-trips as `[]`, distinct from `NULL`. |
| `CAST(3.7 AS INT64)` | Rounds to `4`. Use `floor()` to truncate. |

**Next:** [04 — Creating data](../04-creating-data/)
