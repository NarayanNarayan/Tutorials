# Indexes and Constraints

Making queries fast and data correct. Neo4j is schema-optional by default; this chapter is how you
opt in.

## Prerequisites

`00-setup/SampleDataset.cypher` loaded. Every file creates and then drops its own indexes and
constraints, and uses `:Demo*` labels for any data it writes.

## Edition Note

Community Edition supports **uniqueness constraints only**. Existence, node/relationship key, and
property type constraints are Enterprise features. All index types are available in both editions.
Enterprise-only statements in `Constraints.cypher` are commented out with an audit query beside
them that works everywhere.

## Topics Covered

1. **Indexes** - range, text, point, composite, relationship indexes; proving they are used
2. **Constraints** - uniqueness, existence, key, and type constraints
3. **Full-Text Indexes** - Lucene analyzers, scoring, fuzzy and boolean queries
4. **Vector Indexes** - embeddings, k-NN search, hybrid search, GraphRAG

## Files

- `Indexes.cypher` - creating, inspecting, and measuring every non-search index type
- `Constraints.cypher` - all four constraint kinds and how to adopt them on existing data
- `FullTextIndexes.cypher` - human-facing search with ranking
- `VectorIndexes.cypher` - similarity search over embeddings

## Key Concepts

### Index Types

| Type | Serves | Notes |
| --- | --- | --- |
| Token lookup | `MATCH (n:Label)` | two exist by default - never drop them |
| Range | `=`, `<`, `>`, `IN`, `STARTS WITH`, `ORDER BY` | the default; all property types |
| Text | `CONTAINS`, `ENDS WITH` | strings only; still case-sensitive |
| Point | `point.distance`, `point.withinBBox` | cannot order by distance |
| Full-text | `db.index.fulltext.queryNodes` | tokenized, scored, case-insensitive |
| Vector | `db.index.vector.queryNodes` | approximate k-NN over `LIST<FLOAT>` |

Range and text indexes can coexist on the same property; the planner picks per query. Full-text
and vector indexes are **never** chosen automatically - you must `CALL` their procedures.

### Creating Indexes

```cypher
CREATE INDEX movie_released_idx IF NOT EXISTS FOR (m:Movie) ON (m.released);
CREATE INDEX movie_composite IF NOT EXISTS FOR (m:Movie) ON (m.released, m.runtime);
CREATE TEXT INDEX movie_title_text IF NOT EXISTS FOR (m:Movie) ON (m.title);
CREATE POINT INDEX place_loc IF NOT EXISTS FOR (p:Place) ON (p.location);
CREATE INDEX rated_stars IF NOT EXISTS FOR ()-[r:RATED]-() ON (r.stars);

CALL db.awaitIndexes(60);   -- population is asynchronous
```

Always name them and always use `IF NOT EXISTS` - unnamed indexes get generated names that
migration scripts cannot target.

### Composite Index Ordering

A composite index is sorted by the first property, then the second within it. So an index on
`(a, b)` serves:

- `WHERE a = 1 AND b = 2` - full seek
- `WHERE a = 1` - partial seek, still useful
- `WHERE b = 2` - **not usable**

Order the properties by how often they appear in an equality predicate.

### Constraints

| Constraint | Syntax | Edition | Backing index |
| --- | --- | --- | --- |
| Uniqueness | `REQUIRE n.prop IS UNIQUE` | all | yes |
| Composite uniqueness | `REQUIRE (n.a, n.b) IS UNIQUE` | all | yes |
| Existence | `REQUIRE n.prop IS NOT NULL` | Enterprise | no |
| Node key | `REQUIRE (n.a, n.b) IS NODE KEY` | Enterprise | yes |
| Relationship key | `REQUIRE (r.a, r.b) IS RELATIONSHIP KEY` | Enterprise | yes |
| Property type | `REQUIRE n.prop IS :: INTEGER` | Enterprise | no |

A **uniqueness constraint allows null** - a node missing the property entirely does not violate
it, and any number of such nodes may exist. Only a node key enforces presence as well.

### Why Constraints Matter Even Single-Threaded

A uniqueness constraint is what turns a concurrent `MERGE` race into a clean retry instead of a
silent duplicate. Two transactions can both fail to find a node and both create it; with the
constraint in place one of them loses, retries, and finds the winner's node. Without it, you get
two nodes and no error.

### Adopting Constraints on Existing Data

Creating a constraint fails if the current data violates it. Find the violations first:

```cypher
MATCH (n:Thing)
WITH n.code AS code, count(*) AS n, collect(n) AS nodes
WHERE n > 1
RETURN code, n, [x IN nodes | elementId(x)]
```

Then merge or delete the duplicates - `apoc.refactor.mergeNodes` relinks relationships onto the
survivor - and create the constraint.

### Full-Text Query Syntax

| Syntax | Meaning |
| --- | --- |
| `matrix reloaded` | either term (OR), more matches score higher |
| `matrix AND reloaded` | both required |
| `+matrix -revolutions` | required / prohibited |
| `"free your mind"` | exact phrase |
| `matr*` , `ma?rix` | wildcards |
| `matriks~` , `keanu~1` | fuzzy, optional edit distance |
| `title:matrix` | scoped to one property |
| `title:matrix^3` | boosted term |
| `"beginning end"~5` | proximity |

Scores are BM25 - comparable within one result set, meaningless across queries. Do not threshold
on an absolute value; normalize against the top hit instead.

### Vector Indexes

```cypher
CREATE VECTOR INDEX chunkEmbedding IF NOT EXISTS
FOR (c:Chunk) ON (c.embedding)
OPTIONS {indexConfig: {
  `vector.dimensions`: 1536,
  `vector.similarity_function`: 'cosine'
}};

CALL db.index.vector.queryNodes('chunkEmbedding', 5, $queryVector)
YIELD node, score
```

Rules: dimensions must match the model exactly, use the same model for indexing and querying, and
re-embed everything if you change models. `k` is applied by the index *before* any downstream
`WHERE`, so over-fetch when you intend to filter.

The point of doing this in a graph database is Example 10 of `VectorIndexes.cypher`: retrieve by
similarity, then traverse from the hits to assemble context. A dedicated vector store cannot.

### When Not to Index

Every index costs write throughput and disk. Skip it when the label is small, the property is very
low cardinality (use a **label** for booleans - a token lookup beats a property scan), or the
property never appears in a `WHERE`, `ORDER BY`, or `MERGE`.

## Best Practices

1. Create a uniqueness constraint for every business key - it gives you an index for free
2. Create constraints and indexes **before** a bulk load, not after
3. Always name indexes and constraints, and always use `IF NOT EXISTS`
4. `CALL db.awaitIndexes(60)` after creating one, before measuring anything
5. Verify with `EXPLAIN` that you get `NodeIndexSeek`, not `NodeByLabelScan`
6. Order composite index properties by equality-predicate frequency
7. Add a `TEXT` index alongside the range index when you need `CONTAINS`
8. Use a full-text index for anything a human types - never a regex
9. `CALL db.resampleOutdatedIndexes()` if plans look wrong after a bulk load
10. Never store `elementId()` as a key; index a business key instead

## Next

[`../09-performance/`](../09-performance/) - EXPLAIN, PROFILE, and the query planner.
