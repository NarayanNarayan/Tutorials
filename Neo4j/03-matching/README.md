# Pattern Matching and Traversal

Finding shapes in the graph, keeping rows that do not match, and following paths of unknown
length. This is the chapter where a graph database stops being a slower key-value store.

## Prerequisites

`00-setup/SampleDataset.cypher` loaded. All files here are read-only, except `ShortestPath.cypher`
which temporarily sets and then removes a `cost` property on `RATED` relationships.

## Topics Covered

1. **Basic MATCH** - anchoring, multiple clauses, cardinality, cartesian products
2. **OPTIONAL MATCH** - left-outer-join semantics and the WHERE placement trap
3. **Variable-Length Paths** - `*1..3` traversal, cost, and cheaper alternatives
4. **Quantified Path Patterns** - the GQL syntax (5.9+), repeating whole patterns
5. **Shortest Path** - `shortestPath`, path selectors, weighted routes via APOC and GDS

## Files

- `BasicMatch.cypher` - anchoring, row multiplication, relationship uniqueness, query shapes
- `OptionalMatch.cypher` - preserving unmatched rows, anti-joins, reporting patterns
- `VariableLengthPaths.cypher` - `*n..m`, path lists, cycles, exponential cost
- `QuantifiedPathPatterns.cypher` - `{n,m}` quantifiers, group variables, inline pruning
- `ShortestPath.cypher` - unweighted and weighted shortest paths, APOC expansion

## Key Concepts

### Anchoring

Every `MATCH` starts at one or more anchor nodes and expands. The planner picks the cheapest
anchor it can estimate. Give it a label plus an indexed property and it seeks directly:

```cypher
MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(p:Person)   // index seek, then expand
MATCH (m:Movie)<-[:ACTED_IN]-(p:Person) WHERE m.runtime > 120   // label scan, then expand
MATCH (n) WHERE n.title = 'The Matrix'                          // all-nodes scan - avoid
```

### Rows Multiply

`MATCH` produces one row per matched **path**, not per node. Two independent expansions from the
same node multiply:

```cypher
MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(p:Person)  // 4 actors
MATCH (m)-[:IN_GENRE]->(g:Genre)                               // x 2 genres
RETURN count(*)                                                // = 8 rows
```

Three ways to avoid the multiplication:

| Technique | When |
| --- | --- |
| `COUNT { (m)-[:REL]->() }` | you only need a count |
| `WITH ... collect(...)` between the expansions | you need both lists |
| Pattern comprehension `[(m)-->(x) \| x.name]` | cleanest; never multiplies |

### OPTIONAL MATCH and WHERE

A `WHERE` attached directly to an `OPTIONAL MATCH` is part of the optional pattern. A `WHERE`
after a `WITH` filters the rows, which throws away the null rows the `OPTIONAL MATCH` produced -
quietly turning it back into an inner join:

```cypher
OPTIONAL MATCH (u)-[r:RATED]->(m) WHERE r.stars = 5      // keeps every m
OPTIONAL MATCH (u)-[r:RATED]->(m) WITH m, r WHERE r.stars = 5   // drops m with no 5-star rating
```

### Relationship Uniqueness

Within one `MATCH`, Cypher never traverses the same relationship twice. This is why
`(a)-[:ACTED_IN]->(m)<-[:ACTED_IN]-(b)` does not pair an actor with themselves, and why
variable-length traversal terminates on cyclic graphs. It does **not** guarantee distinct nodes -
add `WHERE a <> b` when that matters. Separate `MATCH` clauses each get their own guarantee, so
the rule does not span them.

### Variable-Length Cost

A pattern with average degree `d` and depth `k` explores roughly `d^k` paths:

| Depth | d = 10 | d = 100 |
| --- | --- | --- |
| 2 | 100 | 10,000 |
| 3 | 1,000 | 1,000,000 |
| 4 | 10,000 | 100,000,000 |

Always set an upper bound. `-[:REL*]->` on a connected graph runs until the transaction times out.

### Variable-Length vs Quantified Path Patterns

| | `-[:REL*1..3]->` | `-[:REL]->{1,3}` |
| --- | --- | --- |
| Version | all | 5.9+ |
| Repeats | one relationship | any pattern |
| Filtering | after expansion | inline, prunes during expansion |
| Bound variable | list of relationships | group variables per element |

Inline filtering is the real win: a selective predicate inside a QPP prunes branches during the
search instead of discarding results afterwards.

### Path Functions

| Function | Returns |
| --- | --- |
| `length(p)` | number of relationships (a 3-hop path has length 3) |
| `nodes(p)` | list of nodes in path order |
| `relationships(p)` | list of relationships in path order |
| `size(nodes(p))` | node count = `length(p) + 1` |

### Choosing a Path Algorithm

| Need | Use |
| --- | --- |
| One shortest unweighted route | `shortestPath((a)-[:R*..8]-(b))` |
| All tied-shortest routes | `allShortestPaths(...)` |
| Shortest route satisfying a predicate | `ANY SHORTEST` + QPP with inline `WHERE` (5.21+) |
| Weighted, single pair | `apoc.algo.dijkstra` |
| Weighted, at scale / repeated | `gds.shortestPath.dijkstra` over a projection |
| Controlled expansion / termination | `apoc.path.expandConfig` |

## Best Practices

1. Anchor on an indexed property; check with `EXPLAIN` that you get `NodeIndexSeek`
2. Always bound variable-length patterns - depth 4 is the practical interactive limit
3. Use `DISTINCT` on the end node when you need reachability, not routes
4. Put filters inside a quantified pattern so they prune during expansion
5. Use `EXISTS { }` / `NOT EXISTS { }` for existence tests - it short-circuits
6. Watch for cartesian products in `EXPLAIN`; the planner warns about them
7. Aggregate between expansions with `WITH` to stop rows multiplying
8. Prefer pattern comprehensions when a row must survive with zero matches
9. `PROFILE` any traversal that feels slow and read the rows on `VarLengthExpand`
10. Drop GDS projections when finished - they hold memory until you do

## Next

[`../04-filtering/`](../04-filtering/) - WHERE, operators, predicates, and NULL semantics.
