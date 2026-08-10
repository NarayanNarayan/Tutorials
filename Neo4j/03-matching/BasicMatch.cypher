// MATCH
// Finding patterns: anchoring, multi-clause matching, cardinality, and the
// cartesian products that catch people out.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// Anchoring - where a query starts
// ---------------------------------------------------------------------------
// Every MATCH begins at one or more anchor nodes and expands outward. The
// planner picks the anchor with the smallest estimated cardinality. Give it a
// label plus an indexed property and it can seek straight to a single node.

// Example 1: Anchored on a unique indexed property - one node, then expand
MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(p:Person)
RETURN p.name AS actor ORDER BY actor;

// Example 2: Anchored on a label only - scans every Movie, then expands
MATCH (m:Movie)<-[:ACTED_IN]-(p:Person)
WHERE m.released = 1999
RETURN m.title, collect(p.name) AS cast;

// Example 3: Compare the two plans
EXPLAIN MATCH (m:Movie {title: 'The Matrix'}) RETURN m;
EXPLAIN MATCH (m:Movie) WHERE m.runtime > 120 RETURN m;

// Example 4: Both ends anchored - the planner expands from whichever side it
// estimates is cheaper, and meets in the middle.
MATCH (p:Person {name: 'Tom Hanks'})-[:ACTED_IN]->(m:Movie {title: 'Apollo 13'})
RETURN p.name, m.title;

// ---------------------------------------------------------------------------
// Multiple MATCH clauses
// ---------------------------------------------------------------------------

// Example 5: Sequential MATCHes joined by a shared variable. Each MATCH runs
// against the rows the previous one produced.
MATCH (p:Person {name: 'Keanu Reeves'})-[:ACTED_IN]->(m:Movie)
MATCH (m)-[:IN_GENRE]->(g:Genre)
RETURN m.title AS movie, collect(g.name) AS genres
ORDER BY movie;

// Example 6: The same thing in one MATCH. Identical plan - pick whichever
// reads better.
MATCH (p:Person {name: 'Keanu Reeves'})-[:ACTED_IN]->(m:Movie)-[:IN_GENRE]->(g:Genre)
RETURN m.title AS movie, collect(g.name) AS genres
ORDER BY movie;

// Example 7: A second MATCH that finds nothing eliminates the row entirely.
// Keanu directed nothing, so this returns zero rows - not "Keanu, null".
MATCH (p:Person {name: 'Keanu Reeves'})-[:ACTED_IN]->(m:Movie)
MATCH (p)-[:DIRECTED]->(d:Movie)
RETURN p.name, m.title, d.title;

// Use OPTIONAL MATCH when a missing match should not drop the row - see
// OptionalMatch.cypher.

// ---------------------------------------------------------------------------
// Cardinality - how rows multiply
// ---------------------------------------------------------------------------

// Example 8: One row per matched path, not per node. The Matrix has 4 actors,
// so this is 4 rows, each repeating the movie title.
MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(p:Person)
RETURN m.title, p.name;

// Example 9: Two independent expansions multiply. 4 actors x 2 genres = 8 rows.
MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(p:Person)
MATCH (m)-[:IN_GENRE]->(g:Genre)
RETURN count(*) AS rows;

// Example 10: Aggregating each expansion separately avoids the multiplication.
// This is the standard fix for "my counts are too big".
MATCH (m:Movie {title: 'The Matrix'})
RETURN m.title,
       COUNT { (m)<-[:ACTED_IN]-(:Person) } AS actors,
       COUNT { (m)-[:IN_GENRE]->(:Genre) }  AS genres;

// Example 11: Or aggregate in stages with WITH
MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(p:Person)
WITH m, collect(p.name) AS cast
MATCH (m)-[:IN_GENRE]->(g:Genre)
RETURN m.title, cast, collect(g.name) AS genres;

// Example 12: Or use pattern comprehensions, which never multiply rows
MATCH (m:Movie {title: 'The Matrix'})
RETURN m.title,
       [(m)<-[:ACTED_IN]-(p:Person) | p.name] AS cast,
       [(m)-[:IN_GENRE]->(g:Genre)  | g.name] AS genres;

// ---------------------------------------------------------------------------
// Cartesian products
// ---------------------------------------------------------------------------

// Example 13: Two patterns with no shared variable produce every combination.
// Neo4j emits a warning in the plan for exactly this reason.
MATCH (p:Person), (m:Movie)
RETURN count(*) AS every_person_times_every_movie;

// Example 14: Deliberate and bounded - fine, because both sides are single nodes
MATCH (a:Person {name: 'Tom Hanks'}), (b:Person {name: 'Keanu Reeves'})
RETURN a.name, b.name;

// Example 15: Accidental and unbounded - the shape to watch for. This asks
// for every pair of actors in the database.
EXPLAIN
MATCH (a:Person)-[:ACTED_IN]->(:Movie), (b:Person)-[:ACTED_IN]->(:Movie)
RETURN a.name, b.name;

// Example 16: The fix is a shared variable - here, the same movie
MATCH (a:Person)-[:ACTED_IN]->(m:Movie)<-[:ACTED_IN]-(b:Person)
WHERE a.name < b.name
RETURN a.name, b.name, m.title
ORDER BY m.title, a.name
LIMIT 10;

// ---------------------------------------------------------------------------
// Relationship uniqueness
// ---------------------------------------------------------------------------
// Within one MATCH, Cypher never traverses the same relationship twice. This
// is why symmetric patterns do not return a node paired with itself.

// Example 17: One MATCH - a and b are always joined by two DIFFERENT
// relationships, so a = b only if that person acted in the film twice.
MATCH (a:Person)-[:ACTED_IN]->(m:Movie {title: 'Apollo 13'})<-[:ACTED_IN]-(b:Person)
RETURN count(*) AS ordered_pairs;

// Example 18: Two separate MATCH clauses lift the guarantee - each clause is
// independent, so the same relationship can be used in both, and a = b appears.
MATCH (a:Person)-[:ACTED_IN]->(m:Movie {title: 'Apollo 13'})
MATCH (b:Person)-[:ACTED_IN]->(m)
RETURN count(*) AS pairs_including_self;

// ---------------------------------------------------------------------------
// Practical query shapes
// ---------------------------------------------------------------------------

// Example 19: Recommendation - films liked by people who liked what I liked
MATCH (me:User {name: 'alice'})-[:RATED]->(seen:Movie)
MATCH (other:User)-[r1:RATED]->(seen)
WHERE other <> me AND r1.stars >= 4
MATCH (other)-[r2:RATED]->(rec:Movie)
WHERE r2.stars >= 4 AND NOT (me)-[:RATED]->(rec)
RETURN rec.title AS recommendation,
       count(DISTINCT other) AS endorsed_by,
       round(avg(r2.stars), 2) AS avg_stars
ORDER BY endorsed_by DESC, avg_stars DESC
LIMIT 5;

// Example 20: Second-degree connections - who my follows follow, that I do not
MATCH (me:User {name: 'alice'})-[:FOLLOWS]->(:User)-[:FOLLOWS]->(suggestion:User)
WHERE suggestion <> me AND NOT (me)-[:FOLLOWS]->(suggestion)
RETURN suggestion.name AS suggested, count(*) AS mutual_connections
ORDER BY mutual_connections DESC, suggested;

// Example 21: Bridge nodes - people who connect two genres
MATCH (g1:Genre {name: 'Sci-Fi'})<-[:IN_GENRE]-(:Movie)<-[:ACTED_IN]-(p:Person)
MATCH (p)-[:ACTED_IN]->(:Movie)-[:IN_GENRE]->(g2:Genre {name: 'Romance'})
RETURN DISTINCT p.name AS crosses_genres;

// Example 22: Aggregation over a traversal - studio reach
MATCH (s:Studio)<-[:PRODUCED_BY]-(m:Movie)<-[:ACTED_IN]-(p:Person)
RETURN s.name AS studio,
       count(DISTINCT m) AS films,
       count(DISTINCT p) AS distinct_actors
ORDER BY films DESC;

// ---------------------------------------------------------------------------
// MATCH does not guarantee order
// ---------------------------------------------------------------------------

// Example 23: Without ORDER BY, row order is whatever the storage engine
// produced. It is stable enough to look deterministic in a small graph and
// will change under you in a large one. Always ORDER BY if order matters.
MATCH (m:Movie) RETURN m.title LIMIT 5;

MATCH (m:Movie) RETURN m.title ORDER BY m.title LIMIT 5;
