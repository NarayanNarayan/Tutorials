// Query Optimization
// The rewrites that reliably make Cypher faster, each shown as a before/after
// pair you can PROFILE.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.
//
// The sample graph is tiny, so the absolute timings here mean nothing. Compare
// the SHAPE of the plans and the db-hit ratios - those hold at any scale.

// ---------------------------------------------------------------------------
// 1. Anchor on an index
// ---------------------------------------------------------------------------

// SLOW: no label, so AllNodesScan
PROFILE MATCH (n) WHERE n.title = 'The Matrix' RETURN n.released;

// BETTER: a label narrows it to a label scan
PROFILE MATCH (n:Movie) WHERE n.title = 'The Matrix' RETURN n.released;

// BEST: the unique constraint on :Movie(title) makes it a seek
PROFILE MATCH (m:Movie {title: 'The Matrix'}) RETURN m.released;

// ---------------------------------------------------------------------------
// 2. Do not defeat your own index
// ---------------------------------------------------------------------------

CREATE INDEX opt_movie_released IF NOT EXISTS FOR (m:Movie) ON (m.released);
CALL db.awaitIndexes(60);

// SLOW: a function on the indexed property forces a scan
PROFILE MATCH (m:Movie) WHERE toString(m.released) = '1999' RETURN m.title;

// FAST: compare the property directly
PROFILE MATCH (m:Movie) WHERE m.released = 1999 RETURN m.title;

// SLOW: arithmetic on the property
PROFILE MATCH (m:Movie) WHERE m.released + 0 = 1999 RETURN m.title;

// FAST: move the arithmetic to the other side
PROFILE MATCH (m:Movie) WHERE m.released = 1999 - 0 RETURN m.title;

// SLOW: case-insensitive comparison cannot use the index
PROFILE MATCH (m:Movie) WHERE toLower(m.title) = 'the matrix' RETURN m.released;

// FAST: store a normalized copy and index that, or use a full-text index

// ---------------------------------------------------------------------------
// 3. Filter before expanding
// ---------------------------------------------------------------------------

// SLOWER: expand every movie's cast, then discard most of it
PROFILE
MATCH (m:Movie)<-[:ACTED_IN]-(p:Person)
WHERE m.released = 1999
RETURN p.name;

// FASTER: narrow the movies first, then expand only those
PROFILE
MATCH (m:Movie)
WHERE m.released = 1999
WITH m
MATCH (m)<-[:ACTED_IN]-(p:Person)
RETURN p.name;

// The planner often reorders these itself. It cannot when the filter depends
// on an aggregate - which is exactly when you must do it by hand.

// ---------------------------------------------------------------------------
// 4. Limit early
// ---------------------------------------------------------------------------

// SLOWER: expand all 18 movies, aggregate, then keep 3
PROFILE
MATCH (m:Movie)<-[:ACTED_IN]-(p:Person)
WITH m, collect(p.name) AS cast
RETURN m.title, cast
ORDER BY m.revenue DESC LIMIT 3;

// FASTER: pick the 3 movies first, then expand only those
PROFILE
MATCH (m:Movie)
WITH m ORDER BY m.revenue DESC LIMIT 3
MATCH (m)<-[:ACTED_IN]-(p:Person)
RETURN m.title, collect(p.name) AS cast;

// ---------------------------------------------------------------------------
// 5. EXISTS instead of COUNT or OPTIONAL MATCH
// ---------------------------------------------------------------------------

// SLOWER: counts every match to answer a yes/no question
PROFILE MATCH (m:Movie) WHERE COUNT { (:User)-[:RATED]->(m) } > 0 RETURN count(m);

// FASTER: stops at the first match
PROFILE MATCH (m:Movie) WHERE EXISTS { (:User)-[:RATED]->(m) } RETURN count(m);

// SLOWER: materializes every rating, then counts
PROFILE
MATCH (m:Movie)
OPTIONAL MATCH (:User)-[r:RATED]->(m)
WITH m, count(r) AS n WHERE n = 0
RETURN m.title;

// FASTER: an anti-join that short-circuits
PROFILE
MATCH (m:Movie) WHERE NOT EXISTS { (:User)-[:RATED]->(m) }
RETURN m.title;

// ---------------------------------------------------------------------------
// 6. Avoid row multiplication
// ---------------------------------------------------------------------------

// SLOWER and WRONG-LOOKING: two expansions multiply, so count(*) is inflated
PROFILE
MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(p:Person)
MATCH (m)-[:IN_GENRE]->(g:Genre)
RETURN count(*) AS inflated, count(DISTINCT p) AS actors, count(DISTINCT g) AS genres;

// FASTER and clearer: count each pattern independently
PROFILE
MATCH (m:Movie {title: 'The Matrix'})
RETURN COUNT { (m)<-[:ACTED_IN]-(:Person) } AS actors,
       COUNT { (m)-[:IN_GENRE]->(:Genre) }  AS genres;

// Or with pattern comprehensions when you need the values
PROFILE
MATCH (m:Movie {title: 'The Matrix'})
RETURN [(m)<-[:ACTED_IN]-(p:Person) | p.name] AS cast,
       [(m)-[:IN_GENRE]->(g:Genre)  | g.name] AS genres;

// ---------------------------------------------------------------------------
// 7. Bound variable-length traversals, and prune inside them
// ---------------------------------------------------------------------------

// DANGEROUS: unbounded. Fine here, catastrophic on a connected graph.
// PROFILE MATCH (a:User {name: 'alice'})-[:FOLLOWS*]->(b:User) RETURN count(*);

// SAFER: bounded
PROFILE MATCH (a:User {name: 'alice'})-[:FOLLOWS*1..3]->(b:User) RETURN count(*);

// BEST when a predicate applies: prune during expansion with a quantified
// path pattern rather than filtering afterwards
PROFILE
MATCH (a:User {name: 'alice'})-[r:FOLLOWS*1..3]->(b:User)
WHERE ALL(f IN r WHERE f.since >= date('2023-06-01'))
RETURN count(*);

PROFILE
MATCH (a:User {name: 'alice'})
      ((x:User)-[f:FOLLOWS]->(y:User) WHERE f.since >= date('2023-06-01')){1,3}
      (b:User)
RETURN count(*);

// ---------------------------------------------------------------------------
// 8. Return properties, not nodes
// ---------------------------------------------------------------------------

// Transfers every property of every node over the wire
PROFILE MATCH (m:Movie) RETURN m;

// Transfers three values per row
PROFILE MATCH (m:Movie) RETURN m.title, m.released, m.runtime;

// The db hits are similar; the difference is serialization and network, which
// PROFILE does not show. On wide nodes it dominates.

// ---------------------------------------------------------------------------
// 9. Use parameters
// ---------------------------------------------------------------------------
// A query with a literal in it is a different query string every time, so it
// misses the plan cache and is re-planned per execution. Parameters keep the
// string constant.
//
//   BAD:   'MATCH (m:Movie {title: "' + title + '"}) RETURN m'
//   GOOD:  MATCH (m:Movie {title: $title}) RETURN m
//
// This is also the only defence against Cypher injection.

// Example: inspect the plan cache hit rate
SHOW SETTINGS YIELD name, value
WHERE name CONTAINS 'query_cache'
RETURN name, value;

// ---------------------------------------------------------------------------
// 10. Aggregate at the right level
// ---------------------------------------------------------------------------

// SLOWER: aggregate the whole cross product, then deduplicate
PROFILE
MATCH (g:Genre)<-[:IN_GENRE]-(m:Movie)<-[:ACTED_IN]-(p:Person)
RETURN g.name, count(DISTINCT p) AS actors
ORDER BY actors DESC;

// FASTER: reduce in stages so each aggregation sees fewer rows
PROFILE
MATCH (g:Genre)<-[:IN_GENRE]-(m:Movie)
WITH g, collect(m) AS films
UNWIND films AS m
MATCH (m)<-[:ACTED_IN]-(p:Person)
WITH g, collect(DISTINCT p) AS actors
RETURN g.name, size(actors) AS actors
ORDER BY actors DESC;

// Whether staging helps depends on the data. Measure both.

// ---------------------------------------------------------------------------
// 11. Model for the query
// ---------------------------------------------------------------------------
// The biggest wins are usually modelling changes, not query rewrites:
//
//   - Denormalize a frequently-traversed two-hop path into a direct
//     relationship, maintained on write
//   - Split a high-degree "supernode" using intermediate nodes, so traversals
//     do not scan a million relationships
//   - Promote a hot property to a label - a token lookup beats a property scan
//   - Store a precomputed aggregate on the node when reads vastly outnumber
//     writes
//
// See 16-data-modeling for worked examples.

// Example: find supernodes, the usual cause of a mysteriously slow traversal
MATCH (n)
WITH n, COUNT { (n)--() } AS degree
WHERE degree > 10
RETURN labels(n) AS labels, coalesce(n.name, n.title) AS node, degree
ORDER BY degree DESC
LIMIT 10;

// ---------------------------------------------------------------------------
// 12. Watch for Eager
// ---------------------------------------------------------------------------
// An Eager operator materializes an entire intermediate result. In a write
// query it usually appears because a read might otherwise see its own writes.
// It is the most common cause of "the import worked on 1000 rows and ran out
// of memory on 1,000,000".
//
//   MATCH (a:Thing)
//   CREATE (:Thing {copyOf: a.id})     // Eager: the MATCH must complete first
//
// Fixes: split into two statements, or batch with CALL { } IN TRANSACTIONS.

// Example: spot the Eager
EXPLAIN
MATCH (m:Movie)
WITH collect(m) AS ms
UNWIND ms AS m
RETURN m.title;

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
DROP INDEX opt_movie_released IF EXISTS;
