# Cypher Basics

This folder covers the property graph model and the syntax you need before anything else: nodes,
labels, relationships, properties, patterns, and result projection.

## Prerequisites

The container is running and `00-setup/SampleDataset.cypher` has been loaded.

## Topics Covered

1. **Graph Model** - nodes, labels, relationships, properties, and why a graph beats joins
2. **Nodes and Labels** - node syntax, label expressions, why labels drive query cost
3. **Relationships** - direction, types, relationship properties, degree
4. **Properties** - reading and writing, allowed types, schema-optional data
5. **Pattern Syntax** - chaining, path variables, pattern predicates, comprehensions
6. **RETURN and Aliases** - projections, DISTINCT, map projections, ordering

## Files

- `GraphModel.cypher` - the model itself, and reading the inferred schema
- `NodesAndLabels.cypher` - node patterns, multi-label nodes, label expressions, node identity
- `Relationships.cypher` - direction, types, properties, degree, parallel relationships
- `Properties.cypher` - dot/bracket access, SET vs `+=` vs `=`, permitted property types
- `PatternSyntax.cypher` - the full pattern vocabulary, including EXISTS and comprehensions
- `ReturnAndAliases.cypher` - aliases, DISTINCT, map projections, ORDER BY/SKIP/LIMIT

## Key Concepts

### The Property Graph

Four things, and no others:

| Element | Written as | Notes |
| --- | --- | --- |
| Node | `(p:Person {name: 'Ada'})` | zero or more labels, any properties |
| Label | `:Person` | a grouping tag, not a class |
| Relationship | `-[r:KNOWS {since: 2020}]->` | exactly one type, one direction, two endpoints |
| Property | `name: 'Ada'` | primitive, temporal, spatial, or a list of those |

There is no schema by default. Two `:Person` nodes may hold entirely different properties. That
flexibility is why chapter 8 (constraints) matters as soon as the data is real.

### Reading a Pattern

```cypher
MATCH (person:Person)-[role:ACTED_IN]->(movie:Movie)
```

Read it left to right: "a Person node, connected by an outgoing ACTED_IN relationship, to a
Movie node." The arrow points the way the relationship is stored. Traversal costs the same in
either direction, so direction encodes meaning, not performance.

### Query Structure

```cypher
MATCH   (m:Movie)-[:IN_GENRE]->(g:Genre)   // find a pattern
WHERE   m.released >= 2000                 // filter rows
WITH    g, count(m) AS films               // aggregate, pipe onward
WHERE   films >= 2                         // filter the aggregate
RETURN  g.name, films                      // project
ORDER BY films DESC                        // sort
LIMIT   5                                  // truncate
```

Clauses run top to bottom, each feeding rows to the next. `WITH` is the boundary between stages -
it is what `HAVING` and subquery nesting do in SQL, but general-purpose.

### Cypher vs SQL

| SQL | Cypher |
| --- | --- |
| `SELECT ... FROM t` | `MATCH (n:T) RETURN ...` |
| `JOIN ON a.id = b.a_id` | `-[:RELATIONSHIP]->` |
| `WHERE` | `WHERE` |
| `GROUP BY` (explicit) | implicit - non-aggregated keys group automatically |
| `HAVING` | `WITH ... WHERE ...` |
| `LIMIT / OFFSET` | `LIMIT / SKIP` |
| recursive CTE | `-[:REL*1..5]->` |
| `INSERT` | `CREATE` |
| `UPSERT / MERGE` | `MERGE` |
| `UPDATE ... SET` | `SET` |
| `DELETE` | `DELETE` / `DETACH DELETE` |

There is no `GROUP BY`: any non-aggregating expression in a `RETURN` or `WITH` that also contains
an aggregate becomes a grouping key automatically.

### Case Sensitivity

- Keywords: case-insensitive (`MATCH` = `match`), written uppercase by convention
- Labels, relationship types, property keys, variables: **case-sensitive**
- A misspelled property returns `null` rather than raising an error - the most common cause of a
  query that runs fine and returns nothing

### Naming Conventions

| Element | Convention | Example |
| --- | --- | --- |
| Label | UpperCamelCase | `:Person`, `:MovieTheatre` |
| Relationship type | UPPER_SNAKE_CASE | `:ACTED_IN`, `:PRODUCED_BY` |
| Property | lowerCamelCase | `name`, `releasedYear` |
| Index / constraint | lower_snake_case | `person_name_unique` |

## Best Practices

1. Always label the anchor node of a query; an unlabelled `MATCH (n)` scans everything
2. Anchor on an indexed property, then traverse - do not filter after a broad scan
3. Return properties, not whole nodes, when the client only needs a few fields
4. Use `IS NULL` / `IS NOT NULL`; the old `exists(n.prop)` function was removed in Neo4j 5
5. Use parameters (`$name`) rather than string concatenation - plan reuse plus injection safety
6. Bind only the variables you use; anonymous nodes and relationships read better
7. Prefer `COUNT { (n)-[:REL]->() }` over `size((n)-[:REL]->())`, which was removed in Neo4j 5
8. Use pattern comprehensions when a row should survive even with zero matches
9. Name relationship types specifically (`ACTED_IN`, not `RELATED_TO`) - type filters are cheap
10. Remember `SET n = {...}` replaces the whole property map while `SET n += {...}` merges

## Next

[`../02-crud/`](../02-crud/) - creating, updating, and deleting graph data.
