# Functions

The built-in function library, the APOC extensions, and how to add your own.

## Prerequisites

`00-setup/SampleDataset.cypher` loaded, and APOC installed (the tutorial container has it).
`UserDefinedFunctions.cypher` registers and then removes custom functions; everything else is
read-only.

## Topics Covered

1. **Scalar Functions** - `coalesce`, element accessors, type inspection, conversions
2. **List Functions** - comprehensions, `reduce`, `range`, the APOC collection library
3. **String Functions** - case, substrings, splitting, formatting, fuzzy matching
4. **Math Functions** - rounding, logs, trigonometry, statistics
5. **User-Defined Functions** - APOC custom functions and writing Java procedures

Aggregating functions (`count`, `sum`, `collect`, percentiles) are covered in
[`../05-clauses/Aggregation.cypher`](../05-clauses/Aggregation.cypher). Temporal and spatial
functions are in [`../07-data-types/`](../07-data-types/).

## Files

- `ScalarFunctions.cypher` - single-value functions and type handling
- `ListFunctions.cypher` - list manipulation, comprehensions, set operations
- `StringFunctions.cypher` - text processing and similarity
- `MathFunctions.cypher` - numeric work and the integer/float traps
- `UserDefinedFunctions.cypher` - extending Cypher with APOC or Java

## Key Concepts

### Functions vs Procedures

| | Function | Procedure |
| --- | --- | --- |
| Returns | one value | a stream of rows |
| Called with | any expression position | `CALL ... YIELD` |
| Example | `toUpper(x)` | `CALL db.labels() YIELD label` |

Discover both with `SHOW FUNCTIONS` and `SHOW PROCEDURES`, both of which accept
`YIELD name, signature, description`.

### Type Conversion

| Function | On failure |
| --- | --- |
| `toInteger`, `toFloat`, `toString`, `toBoolean` | returns `null` |
| `toIntegerOrNull`, `toFloatOrNull`, `toStringOrNull`, `toBooleanOrNull` | returns `null`, explicitly |
| `toIntegerList`, `toFloatList`, `toStringList`, `toBooleanList` | `null` per failed element |

Conversion failure is never an error, which makes `toIntegerOrNull(x) IS NOT NULL` a convenient
validity test on imported data.

### Type Inspection

```cypher
valueType(x)                    // 'INTEGER', 'LIST<STRING NOT NULL>', ...
x IS :: INTEGER                 // type predicate (5.9+)
x IS :: STRING NOT NULL
x IS NOT :: INTEGER             // find rows with the wrong type
```

### Integer vs Float

Cypher has exactly two numeric types: 64-bit `INTEGER` and 64-bit `FLOAT`. There is no decimal
type - store money as an integer count of minor units.

```cypher
7 / 2        // 3    integer division truncates
7 / 2.0      // 3.5
2 ^ 3        // 8.0  the power operator always returns a float
0.1 + 0.2 = 0.3   // false - never compare floats with =
```

The most common bug in the wild: `100 * a / b` with integers, which truncates before the
multiply matters. Write `100.0 * a / b`.

### List Comprehension vs Pattern Comprehension

```cypher
[x IN list WHERE pred | expr]          // list comprehension: transform a list
[(a)-[:REL]->(b) WHERE pred | expr]    // pattern comprehension: run a match inline
```

Pattern comprehensions never multiply the outer row and return `[]` rather than dropping the row
when nothing matches - which is why they beat an extra `MATCH` for building nested results.

### reduce

The only fold in Cypher:

```cypher
reduce(acc = initial, x IN list | expression)
```

The accumulator can be a map, which lets you carry several values through the fold.

### Cypher Has No List Sort

Use `apoc.coll.sort(list)`, or `UNWIND` → `ORDER BY` → `collect()`, which is order-preserving.

### Useful APOC Namespaces

| Namespace | For |
| --- | --- |
| `apoc.coll.*` | sort, set operations, partition, zip, statistics |
| `apoc.text.*` | join, format, pad, slug, similarity, phonetics, encoding |
| `apoc.map.*` | map merge, filter, key manipulation |
| `apoc.util.*` | md5, sha256, sleep, validate |
| `apoc.cypher.*` | run Cypher from Cypher |
| `apoc.do.*`, `apoc.case` | conditional execution |
| `apoc.path.*` | controlled expansion (chapter 3) |
| `apoc.periodic.*` | batching (chapters 10-11) |

### Extending Cypher

Three levels, in increasing order of effort and power:

1. **`apoc.custom.declareFunction` / `declareProcedure`** - a named Cypher snippet, stored in the
   database, no build step
2. **A Java `@UserFunction` / `@Procedure`** in a JAR dropped into `plugins/` - full speed, full
   API access
3. **`apoc.cypher.run`** - dynamic Cypher, useful for genuinely dynamic queries but reparsed per
   row; prefer a `CALL` subquery when the query is static

Anything callable must be permitted by `dbms.security.procedures.allowlist`, and anything that
touches the filesystem, threads, or the network must also appear in
`dbms.security.procedures.unrestricted`. In production, list specific namespaces, not `apoc.*`.

## Best Practices

1. Use `coalesce()` for display defaults rather than `CASE WHEN x IS NULL`
2. Never persist `elementId()` - it is reused after deletion and differs across instances
3. Force float arithmetic with a `1.0 *` or a `.0` literal before dividing
4. Compare floats with an epsilon, never with `=`
5. Prefer pattern comprehensions over extra `MATCH` clauses for nested projections
6. Prefer `STARTS WITH`/`CONTAINS` over `=~` - only the former can use an index
7. `toIntegerOrNull` is the cleanest validity check for imported strings
8. Prefer a `CALL` subquery over `apoc.cypher.run` for static queries - it is planned once
9. Store money as integer minor units; format only at the presentation edge
10. Keep `dbms.security.procedures.unrestricted` as narrow as the workload allows

## Next

[`../07-data-types/`](../07-data-types/) - property types, temporal, spatial, lists, and maps.
