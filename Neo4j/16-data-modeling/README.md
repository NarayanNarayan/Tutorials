# Data Modeling

How to decide what becomes a node, what stays a property, and what becomes a relationship - then
how to change your mind later without a migration window.

This is the chapter to revisit once the rest of the tutorial has given you a feel for how queries
actually traverse. Modeling advice is hard to absorb before you have written the queries it is
trying to make fast.

## Prerequisites

Chapters 1-9 are assumed. `Refactoring.cypher` needs APOC (`RETURN apoc.version();`), and
`ModelingPrinciples.cypher` and `AntiPatterns.cypher` query the shared sample graph. The other
files build their own data.

Every file creates scratch nodes under the `:Demo` label and deletes them at the end, so the
sample graph is left untouched.

## Topics Covered

1. **Modeling Principles** - the five decisions: node or property, type granularity, when to
   reify, labels, and direction
2. **Relational to Graph** - a mechanical translation of a normalized SQL schema
3. **Hierarchies and Trees** - org charts, taxonomies, DAGs, bills of materials, cycles
4. **Time Series and Versioning** - timestamps, linked lists, time trees, version nodes
5. **Refactoring** - reshaping a live graph with APOC, in batches
6. **Anti-Patterns** - the nine mistakes that make graphs slow, each one measured

## Files

- `ModelingPrinciples.cypher` - the decisions that define a model, with both options shown
- `RelationalToGraph.cypher` - tables, foreign keys, and join tables translated rule by rule
- `HierarchiesAndTrees.cypher` - recursive structures and the queries that justify them
- `TimeSeriesAndVersioning.cypher` - five ways to model time, and when each is right
- `Refactoring.cypher` - extract, collapse, rename, invert, deduplicate, migrate at scale
- `AntiPatterns.cypher` - what goes wrong, profiled before and after the fix

## Key Concepts

### Model for Your Queries, Not for Your Domain

The relational habit is to normalize the domain and then figure out the queries. In a graph the
order reverses: **write down the questions first**, then build the shape that answers them in the
fewest hops. Two teams modelling the same domain should end up with different graphs if they ask
different questions.

### Node or Property?

| | Node | Property |
| --- | --- | --- |
| Traversed to | yes | no |
| Shared between entities | yes | no |
| Has its own attributes | yes | no |
| Grouped or counted by | usually | sometimes |
| Cost to read | one hop | free |

The test: *will I ever start a query from this value, or ask what else shares it?* `Genre` passes.
`runtime` fails. `Age` fails. `Department` passes.

Getting this wrong in the "too many nodes" direction adds a hop to every query. Getting it wrong
in the "too few" direction means string comparisons where you wanted a traversal.

### Relationship Types Are the Cheapest Filter You Have

A typed hop skips non-matching relationships without reading them. A `type` property on a generic
relationship forces every one of them to be read and compared.

```cypher
(a)-[:ACTED_IN]->(m)                       // good
(a)-[:RELATED_TO {type: 'ACTED_IN'}]->(m)  // reads every RELATED_TO
```

Specific types also let you split a dense node's chain in two - see the anti-patterns file, where
that single change takes a query from 4048 db hits to 69.

### When a Relationship Must Become a Node

A relationship joins exactly two nodes and nothing can point at it. Reify when:

1. the fact involves **more than two** entities (person + company + role + office)
2. something needs to **reference the connection itself** (a return, an approval, a payment)
3. the same pair connects **repeatedly** and each occurrence has an identity

The cost is one extra hop in every query that touches it, so do not reify preemptively.

### Direction Encodes Meaning, Not Speed

Traversal costs the same in both directions. Store the direction that reads correctly, and match
undirected (`-[:FRIEND_OF]-`) when the distinction does not matter. Never store both directions of
a symmetric relationship - it doubles the writes and forces every query to deduplicate.

### Translating a Relational Schema

| SQL | Graph |
| --- | --- |
| row | node |
| table name | label |
| column | property |
| foreign key | relationship (**and the column goes away**) |
| join table, no extra columns | a relationship |
| join table, extra columns | a relationship with properties, or a node |
| lookup/enum table | a property, unless you traverse to it |
| self-referencing FK | a relationship to the same label |
| recursive CTE | `-[:REL*]->` |
| primary key | a uniqueness constraint |

The rule people skip is the parenthesis: **delete the foreign key column.** Keeping both the
property and the relationship gives you two sources of truth, and they will drift.

### Modelling Time

| Approach | Answers | Use when |
| --- | --- | --- |
| timestamp property + index | ranges, ordering, aggregation | **start here** |
| linked list (`:NEXT`) | previous/next, sequential walks | order matters more than absolute time |
| time tree (Year→Month→Day) | attach facts to *periods*, calendar joins | campaigns, freezes, holidays |
| version nodes | point-in-time state, full history | the old value matters |
| dated relationships | "who worked where in 2021" | the *connection* has a lifetime |

They compose - a production time series often has an indexed timestamp *and* a `:NEXT` chain,
because the two answer different questions. A time tree is **not** a faster range scan than an
index; do not build one for that reason.

### Refactoring Is a Query, Not a Migration

There is no table DDL to alter, so reshaping is just Cypher (plus APOC for the fiddly parts).

| Goal | Tool |
| --- | --- |
| property → node | `MERGE` + connect + `REMOVE`, or `apoc.refactor.categorize` |
| relationship → node | `apoc.refactor.extractNode` |
| node → relationship | `apoc.refactor.collapseNode` |
| rename label / type / property | `apoc.refactor.rename.*` |
| flip direction | `apoc.refactor.invert` |
| repoint an endpoint | `apoc.refactor.from` / `apoc.refactor.to` |
| deduplicate | `apoc.refactor.mergeNodes` |
| any of the above, at scale | `apoc.periodic.iterate` or `CALL { } IN TRANSACTIONS` |

`apoc.refactor.extractNode(rels, labels, outType, inType)` is named from the **new node's** point
of view: `outType` leaves the new node toward the original end node, `inType` arrives from the
original start node. It is the argument order everyone gets backwards once.

The safe sequence: back up → count what will change → write the new shape **alongside** the old →
verify → migrate the application → only then drop the old → add the constraint that prevents a
recurrence. Both shapes coexisting is what keeps the refactor reversible.

### The Anti-Patterns, Ranked by How Often They Bite

1. **Foreign key as a property** - a join in a database built to avoid joins
2. **Dense nodes** - one node with a huge degree bottlenecks every query through it
3. **Unbounded `-[*]->`** - terminates, but explores far more than you asked for
4. **Generic relationship types** - `RELATED_TO` plus a type property
5. **Duplicated symmetric relationships** - double writes, double counting
6. **Structure serialized into a JSON string** - invisible to the query engine
7. **`MERGE` on a whole pattern** - creates duplicate end nodes when any part is missing
8. **No constraint on the business key** - duplicates, and slower `MERGE`
9. **Over-modeling** - a node per scalar attribute, a hop per read

## Best Practices

1. Write the questions before the model; the queries decide the shape
2. Make a value a node when you traverse to it, share it, or hang data off it - not otherwise
3. Name relationship types specifically; type is the cheapest filter in the database
4. Delete the foreign key column once the relationship exists
5. Reify a relationship only when a third entity or an external reference needs it
6. Store one direction of a symmetric relationship and match it undirected
7. Constrain every business key - it enforces uniqueness and backs a range index
8. Bound every variable-length pattern; anchor every query on an indexed property
9. Model time with a plain indexed timestamp until a specific question demands more
10. Watch for dense nodes as data grows; split by type, anchor at the cheap end, or bucket
11. Refactor by writing the new shape alongside the old, and drop the old last
12. Batch any refactor that touches more rows than fit comfortably in one transaction

## Next

That is the end of the tutorial. Good places to go from here:

- Re-read [`../09-performance/`](../09-performance/) with your own model in mind - `PROFILE` is
  the feedback loop that turns modeling advice into evidence
- [Neo4j modeling documentation](https://neo4j.com/docs/getting-started/data-modeling/)
- [GraphAcademy: Graph Data Modeling Fundamentals](https://graphacademy.neo4j.com/courses/modeling-fundamentals/)
- [Awesome Procedures on Cypher (APOC)](https://neo4j.com/docs/apoc/current/)
