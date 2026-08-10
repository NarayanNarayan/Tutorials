# Data Types

What Neo4j can store, what it cannot, and how the temporal and spatial types behave.

## Prerequisites

`00-setup/SampleDataset.cypher` loaded. Files create nodes under a `:Demo` label and clean up
after themselves.

## Topics Covered

1. **Property Types** - the storable set, what is rejected, and how to work around it
2. **Temporal Types** - DATE, TIME, DATETIME and their local variants, zones, truncation
3. **Duration** - the three-component model and calendar-correct arithmetic
4. **Spatial Types** - POINT, coordinate reference systems, distance, point indexes
5. **Lists and Maps** - list properties, map projections, nested results, JSON

Conversion functions (`toInteger`, `toString`, ...) are in
[`../06-functions/ScalarFunctions.cypher`](../06-functions/ScalarFunctions.cypher).

## Files

- `PropertyTypes.cypher` - the type system and storage constraints
- `TemporalTypes.cypher` - dates, times, instants, zones, formatting
- `DurationTypes.cypher` - durations and period arithmetic
- `SpatialTypes.cypher` - points, distance, bounding boxes, point indexes
- `ListsAndMaps.cypher` - list properties, projections, nested API-shaped results

## Key Concepts

### Storable Property Types

| Type | Example |
| --- | --- |
| `BOOLEAN` | `true` |
| `INTEGER` | `42` (64-bit signed) |
| `FLOAT` | `3.14` (64-bit IEEE-754) |
| `STRING` | `'hello'` |
| `POINT` | `point({longitude: 0, latitude: 51})` |
| `DATE` | `date('2024-06-01')` |
| `TIME` / `LOCAL TIME` | `time('14:30Z')` / `localtime('14:30')` |
| `DATETIME` / `LOCAL DATETIME` | `datetime('2024-06-01T14:30Z')` / `localdatetime(...)` |
| `DURATION` | `duration({days: 30})` |
| `LIST` of the above | `[1, 2, 3]` - homogeneous, no nulls, no nesting |

**Not** storable: `null` (absence is the only representation), maps, nested lists, and
nodes/relationships/paths.

### Working Around the No-Maps Rule

| Approach | When |
| --- | --- |
| Flatten to prefixed properties (`address_city`) | few, fixed keys; needs to be queryable |
| Model as a related node | the sub-object has its own identity or is shared |
| Serialize to a JSON string | genuinely opaque blob, never queried |
| Parallel key/value lists | pragmatic but fragile - they can drift apart |

The graph-native answer is almost always a related node.

### Temporal Types

| Type | Has a zone | Use for |
| --- | --- | --- |
| `DATE` | - | birthdays, due dates |
| `DATETIME` | yes | audit timestamps, events (store UTC) |
| `LOCAL DATETIME` | no | wall-clock times - opening hours, alarms |
| `TIME` | yes | rarely useful on its own |
| `LOCAL TIME` | no | a time of day with no date |

Key operations:

```cypher
date(), datetime(), localdatetime(), time(), localtime()
datetime('2024-06-01T14:30:00[Europe/London]')
datetime({year: 2024, month: 6, day: 1, timezone: 'UTC'})
datetime.truncate('month', dt)          // bucket by period
dt.year, dt.quarter, dt.dayOfWeek, dt.epochMillis
duration.between(a, b), duration.inDays(a, b)
```

Store instants as UTC `DATETIME` and convert at the presentation edge.

### Duration Has Three Components

A duration holds **months**, **days**, and **seconds** separately, and they are never converted
into each other. That is what makes calendar arithmetic correct:

```cypher
date('2024-01-31') + duration({months: 1})   // 2024-02-29, not 2024-03-02
date('2024-01-31') + duration({days: 30})    // 2024-03-01
```

It also means comparing `duration({months: 1})` to `duration({days: 30})` is approximate. Convert
to one unit against a fixed anchor date if the comparison matters.

### Spatial

| CRS | SRID | Keys | Distance unit |
| --- | --- | --- | --- |
| cartesian | 7203 | `x, y` | plain units |
| cartesian-3d | 9157 | `x, y, z` | plain units |
| wgs-84 | 4326 | `longitude, latitude` | **metres** |
| wgs-84-3d | 4979 | `longitude, latitude, height` | metres |

`point.distance(a, b)` returns `null` if the CRSs differ - it will not silently give you a wrong
number. `point.withinBBox(p, sw, ne)` tests a bounding box, and both predicates can use a
`POINT INDEX`.

Point indexes bound the candidate set but cannot return results in distance order - an
`ORDER BY point.distance(...)` still sorts.

### Lists as Properties vs Related Nodes

Use a **list property** when the values are simple, few, always read together, have no attributes
of their own, and are never searched by membership at scale.

Use **related nodes** when you need an index on individual values, the values have attributes,
the same value is shared and worth traversing to, or the list would grow unboundedly.

A range index on a list property indexes the *whole list*, so `'x' IN n.tags` still scans. That is
usually the deciding factor.

### Map Projections

```cypher
m {.title, .released}                    // named properties
m {.*}                                   // everything
m {.*, profit: m.revenue - m.budget}     // everything plus computed
m {.title, cast: [(m)<-[:ACTED_IN]-(p) | p {.name}]}   // nested
```

Maps cannot be stored but can be returned, which is how you build a JSON-shaped API response in
one query instead of N.

## Best Practices

1. Store money as `INTEGER` minor units - there is no decimal type
2. Store instants as UTC `DATETIME`; use `LOCAL DATETIME` only for genuine wall-clock times
3. Use `datetime.truncate(unit, dt)` to bucket by period rather than string manipulation
4. Prefer half-open ranges (`>= start AND < end`) over `.year = 2023` - only the former can use an index
5. Build a `POINT` on write; storing `lat`/`lon` separately means no point index
6. Never mix CRSs in one property - `point.distance` will just return `null`
7. Model list members as nodes when you need to search or traverse by them
8. Use map projections to build nested results instead of N follow-up queries
9. Keep property values small; store large blobs elsewhere and keep a URI
10. Use a label rather than a boolean property for flags you filter on often

## Next

[`../08-indexes-constraints/`](../08-indexes-constraints/) - making queries fast and data correct.
