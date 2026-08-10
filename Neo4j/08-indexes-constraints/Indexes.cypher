// Indexes
// Range, text, point, and token lookup indexes: creation, inspection, and
// proving they are actually used.
//
// Requires: 00-setup/SampleDataset.cypher
// Writes: creates and drops indexes. No graph data is modified.

// ---------------------------------------------------------------------------
// Index types
// ---------------------------------------------------------------------------
//   TOKEN LOOKUP   label / relationship-type scans. Two exist by default, one
//                  for node labels and one for relationship types. Do not drop
//                  them - every MATCH (n:Label) depends on them.
//   RANGE          the default. Equality, ranges, prefixes (STARTS WITH), and
//                  index-backed ordering. Works on all property types.
//   TEXT           CONTAINS and ENDS WITH on STRING properties.
//   POINT          distance and bounding-box predicates on POINT properties.
//   FULL-TEXT      Lucene-backed, tokenized, scored. See FullTextIndexes.cypher.
//   VECTOR         approximate nearest neighbour. See VectorIndexes.cypher.

// Example 1: What exists right now
SHOW INDEXES
YIELD name, type, entityType, labelsOrTypes, properties, state, populationPercent
RETURN name, type, entityType, labelsOrTypes, properties, state, populationPercent
ORDER BY type, name;

// ---------------------------------------------------------------------------
// Range indexes
// ---------------------------------------------------------------------------

// Example 2: Create a single-property range index
CREATE INDEX movie_released_idx IF NOT EXISTS
FOR (m:Movie) ON (m.released);

// Example 3: Index creation is asynchronous. Wait for it before measuring.
CALL db.awaitIndexes(60);

SHOW INDEXES YIELD name, state, populationPercent
WHERE name = 'movie_released_idx'
RETURN name, state, populationPercent;

// Example 4: Confirm the planner uses it - look for NodeIndexSeek
EXPLAIN MATCH (m:Movie) WHERE m.released = 1999 RETURN m.title;

EXPLAIN MATCH (m:Movie) WHERE m.released > 2000 RETURN m.title;

EXPLAIN MATCH (m:Movie) WHERE m.released IN [1999, 2003] RETURN m.title;

// Example 5: An index also satisfies ORDER BY, removing the Sort operator
EXPLAIN MATCH (m:Movie) WHERE m.released > 1990 RETURN m.title ORDER BY m.released;

// Example 6: A range index does NOT help these
EXPLAIN MATCH (m:Movie) WHERE m.released <> 1999 RETURN m.title;      // negation
EXPLAIN MATCH (m:Movie) WHERE m.released + 1 = 2000 RETURN m.title;   // expression on the property
EXPLAIN MATCH (m:Movie) WHERE m.title ENDS WITH 'Men' RETURN m.title; // suffix

// ---------------------------------------------------------------------------
// Composite indexes
// ---------------------------------------------------------------------------

// Example 7: An index on several properties. Order matters: the index is
// sorted by the first property, then the second within it.
CREATE INDEX movie_genre_year_idx IF NOT EXISTS
FOR (m:Movie) ON (m.released, m.runtime);

CALL db.awaitIndexes(60);

// Example 8: Both properties - a full seek
EXPLAIN MATCH (m:Movie) WHERE m.released = 2003 AND m.runtime = 138 RETURN m.title;

// Example 9: Only the FIRST property - still usable, as a partial seek
EXPLAIN MATCH (m:Movie) WHERE m.released = 2003 RETURN m.title;

// Example 10: Only the SECOND property - the composite index cannot help;
// the planner falls back to a scan or another index
EXPLAIN MATCH (m:Movie) WHERE m.runtime = 138 RETURN m.title;

// Rule: order composite index properties by how often they appear in an
// equality predicate, most-selective and most-frequently-used first.

// ---------------------------------------------------------------------------
// Relationship indexes
// ---------------------------------------------------------------------------

// Example 11: Indexes work on relationship properties too
CREATE INDEX rated_stars_idx IF NOT EXISTS
FOR ()-[r:RATED]-() ON (r.stars);

CALL db.awaitIndexes(60);

EXPLAIN MATCH ()-[r:RATED]->() WHERE r.stars = 5 RETURN count(r);

// Example 12: A relationship index only helps when the relationship is the
// starting point. If the query anchors on a node and expands, the traversal
// is already cheap and the index is not used.
EXPLAIN MATCH (u:User {name: 'alice'})-[r:RATED]->(m:Movie) WHERE r.stars = 5 RETURN m.title;

// ---------------------------------------------------------------------------
// Text indexes
// ---------------------------------------------------------------------------

// Example 13: A TEXT index serves CONTAINS and ENDS WITH, which a range index
// cannot
CREATE TEXT INDEX movie_title_text_idx IF NOT EXISTS
FOR (m:Movie) ON (m.title);

CALL db.awaitIndexes(60);

EXPLAIN MATCH (m:Movie) WHERE m.title CONTAINS 'Matrix' RETURN m.title;
EXPLAIN MATCH (m:Movie) WHERE m.title ENDS WITH 'Men' RETURN m.title;

// Example 14: A text index does NOT serve range predicates or ordering. If you
// need both, create both a range and a text index on the same property - they
// coexist and the planner picks per query.
EXPLAIN MATCH (m:Movie) WHERE m.title > 'M' RETURN m.title;

// Example 15: Text indexes are still case-sensitive. For case-insensitive
// search, use a full-text index.
MATCH (m:Movie) WHERE m.title CONTAINS 'matrix' RETURN count(m) AS zero_rows;

// ---------------------------------------------------------------------------
// Point indexes
// ---------------------------------------------------------------------------

// Example 16: Point indexes serve point.distance and point.withinBBox.
// See 07-data-types/SpatialTypes.cypher for a worked example.
//
//   CREATE POINT INDEX place_location_idx FOR (p:Place) ON (p.location);

// ---------------------------------------------------------------------------
// Naming, listing, and dropping
// ---------------------------------------------------------------------------

// Example 17: Always name your indexes. Omitting the name is legal -
// `CREATE INDEX FOR (p:Person) ON (p.born)` - but it gets a generated name
// like `index_a1b2c3d4` that a migration script cannot reliably target.
CREATE INDEX person_born_idx IF NOT EXISTS FOR (p:Person) ON (p.born);

SHOW INDEXES YIELD name, labelsOrTypes, properties
WHERE 'Person' IN labelsOrTypes
RETURN name, labelsOrTypes, properties;

// Example 18: Filter the index list
SHOW INDEXES
YIELD name, type, entityType, labelsOrTypes, properties, state
WHERE type <> 'LOOKUP'
RETURN name, type, entityType, labelsOrTypes, properties, state
ORDER BY name;

// Example 19: Drop by name
DROP INDEX movie_genre_year_idx IF EXISTS;

// Example 20: An index owned by a constraint cannot be dropped directly - drop
// the constraint instead. Uncomment to see the error:
// DROP INDEX movie_title IF EXISTS;

SHOW CONSTRAINTS YIELD name, type, labelsOrTypes, properties, ownedIndex
RETURN name, type, labelsOrTypes, properties, ownedIndex;

// ---------------------------------------------------------------------------
// Measuring the effect
// ---------------------------------------------------------------------------

// Example 21: PROFILE reports db hits per operator. Compare an unindexed
// property against an indexed one.
DROP INDEX movie_released_idx IF EXISTS;

PROFILE MATCH (m:Movie) WHERE m.released = 1999 RETURN m.title;

CREATE INDEX movie_released_idx IF NOT EXISTS FOR (m:Movie) ON (m.released);
CALL db.awaitIndexes(60);

PROFILE MATCH (m:Movie) WHERE m.released = 1999 RETURN m.title;

// On 18 movies the difference is invisible. On 18 million it is the difference
// between a scan of every row and a handful of index reads.

// ---------------------------------------------------------------------------
// When NOT to index
// ---------------------------------------------------------------------------
// Every index costs write throughput and disk. Skip an index when:
//   - the label has few nodes; a scan is already cheap
//   - the property is very low cardinality (a boolean) - use a label instead
//   - the property is never used in a WHERE, ORDER BY, or MERGE
//   - the workload is write-heavy and the property is updated constantly
//
// Do index:
//   - every property used as a MERGE key (a constraint is better still)
//   - every property that anchors a common query
//   - properties used in range filters and ORDER BY on large labels

// Example 22: Find labels large enough to be worth indexing
MATCH (n)
UNWIND labels(n) AS label
WITH label, count(*) AS nodes
RETURN label, nodes,
       CASE WHEN nodes > 10000 THEN 'index the anchor properties'
            ELSE 'probably fine unindexed' END AS advice
ORDER BY nodes DESC;

// ---------------------------------------------------------------------------
// Index-related procedures
// ---------------------------------------------------------------------------

// Example 23: Wait for population, and check readiness
CALL db.awaitIndexes(60);

SHOW INDEXES YIELD name, state, populationPercent
WHERE state <> 'ONLINE'
RETURN name, state, populationPercent;

// Example 24: Resample statistics. The planner's estimates come from sampled
// index statistics; if a plan looks wrong after a bulk load, resample.
CALL db.resampleOutdatedIndexes();

// ---------------------------------------------------------------------------
// Clean up the indexes created here
// ---------------------------------------------------------------------------
DROP INDEX movie_released_idx IF EXISTS;
DROP INDEX movie_title_text_idx IF EXISTS;
DROP INDEX rated_stars_idx IF EXISTS;
DROP INDEX person_born_idx IF EXISTS;

SHOW INDEXES YIELD name, type
WHERE type <> 'LOOKUP'
RETURN name, type ORDER BY name;
