// CALL Subqueries
// A query inside a query. Subqueries give you per-row execution, isolated
// aggregation, post-union processing, and batched transactions.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.
//
// Two syntaxes exist:
//   CALL (x) { ... }        variable-scope clause, Neo4j 5.23+  (preferred)
//   CALL { WITH x ... }     importing WITH, all 5.x versions    (deprecated in 5.23+)
// Both are shown; use whichever your server supports.

// ---------------------------------------------------------------------------
// The basic idea
// ---------------------------------------------------------------------------
// A CALL subquery runs once per incoming row. Whatever it returns is joined
// back onto that row. Variables from outside are NOT automatically visible -
// you must import them explicitly, which is what the `(x)` or the `WITH x` is
// doing.

// Example 1: A subquery with no imports runs once, independently
CALL () {
  MATCH (m:Movie)
  RETURN count(m) AS totalMovies
}
RETURN totalMovies;

// Example 2: Importing a variable - the subquery runs once per actor
UNWIND ['Keanu Reeves', 'Tom Hanks', 'Meg Ryan'] AS actorName
CALL (actorName) {
  MATCH (p:Person {name: actorName})-[:ACTED_IN]->(m:Movie)
  RETURN count(m) AS films, collect(m.title) AS titles
}
RETURN actorName, films, titles
ORDER BY films DESC;

// Example 3: The pre-5.23 equivalent
UNWIND ['Keanu Reeves', 'Tom Hanks'] AS actorName
CALL {
  WITH actorName
  MATCH (p:Person {name: actorName})-[:ACTED_IN]->(m:Movie)
  RETURN count(m) AS films
}
RETURN actorName, films;

// Example 4: Forgetting to import is a compile error, not a silent null.
// Uncomment to see "Variable `actorName` not defined":
// UNWIND ['Keanu Reeves'] AS actorName
// CALL () { MATCH (p:Person {name: actorName}) RETURN p } RETURN p;

// ---------------------------------------------------------------------------
// Per-row aggregation - the killer feature
// ---------------------------------------------------------------------------
// Without a subquery, an aggregate collapses all rows into one group. Inside
// a subquery, it aggregates only that row's matches.

// Example 5: Top-3 highest-rated films per genre. A plain query cannot express
// this without collect/slice gymnastics.
MATCH (g:Genre)
CALL (g) {
  MATCH (g)<-[:IN_GENRE]-(m:Movie)
  RETURN m.title AS title, m.revenue AS revenue
  ORDER BY m.revenue DESC
  LIMIT 3
}
RETURN g.name AS genre, collect({title: title, revenue: revenue}) AS top3
ORDER BY genre;

// Example 6: The same shape, flattened with a rank
MATCH (g:Genre)
CALL (g) {
  MATCH (g)<-[:IN_GENRE]-(m:Movie)
  RETURN m.title AS title, m.revenue AS revenue
  ORDER BY m.revenue DESC
  LIMIT 3
}
RETURN g.name AS genre, title, revenue
ORDER BY genre, revenue DESC;

// Example 7: The most recent film per person
MATCH (p:Person)
CALL (p) {
  MATCH (p)-[:ACTED_IN]->(m:Movie)
  RETURN m.title AS latestFilm, m.released AS year
  ORDER BY m.released DESC
  LIMIT 1
}
RETURN p.name AS person, latestFilm, year
ORDER BY year DESC, person
LIMIT 10;

// Example 8: Several independent aggregates per row, without them multiplying
MATCH (m:Movie)
CALL (m) {
  MATCH (m)<-[:ACTED_IN]-(p:Person)
  RETURN count(p) AS castSize
}
CALL (m) {
  MATCH (m)<-[r:RATED]-(:User)
  RETURN count(r) AS ratings, avg(r.stars) AS avgStars
}
RETURN m.title, castSize, ratings,
       CASE WHEN ratings = 0 THEN null ELSE round(avgStars, 2) END AS avg_stars
ORDER BY castSize DESC, m.title
LIMIT 10;

// ---------------------------------------------------------------------------
// UNION inside a subquery
// ---------------------------------------------------------------------------
// A top-level UNION ends the query. Inside a subquery it does not, so you can
// keep processing the combined result.

// Example 9: Union two shapes, then aggregate the union
MATCH (p:Person {name: 'Lana Wachowski'})
CALL (p) {
  MATCH (p)-[:DIRECTED]->(m:Movie) RETURN m.title AS title, 'directed' AS role
  UNION
  MATCH (p)-[:WROTE]->(m:Movie)    RETURN m.title AS title, 'wrote' AS role
}
RETURN p.name AS person, role, collect(title) AS films
ORDER BY role;

// Example 10: Union across labels, then sort and limit the combined result
CALL () {
  MATCH (m:Movie) WHERE m.title CONTAINS 'Matrix'
  RETURN m.title AS label, 'Movie' AS kind
  UNION
  MATCH (p:Person) WHERE p.name CONTAINS 'Wachowski'
  RETURN p.name AS label, 'Person' AS kind
}
RETURN kind, collect(label) AS matches
ORDER BY kind;

// ---------------------------------------------------------------------------
// Correlated vs uncorrelated
// ---------------------------------------------------------------------------

// Example 11: Uncorrelated - computed once, then attached to every row. Note
// the empty import list, which is what makes it uncorrelated.
CALL () {
  MATCH (m:Movie)
  RETURN avg(m.revenue) AS globalAvg
}
MATCH (m:Movie)
WHERE m.revenue > globalAvg
RETURN m.title, m.revenue, round(globalAvg) AS global_average
ORDER BY m.revenue DESC;

// Example 12: Correlated - re-evaluated per row, so each film is compared to
// its own genre's average
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
CALL (g) {
  MATCH (g)<-[:IN_GENRE]-(peer:Movie)
  RETURN avg(peer.revenue) AS genreAvg
}
WITH m, g, genreAvg
WHERE m.revenue > genreAvg
RETURN g.name AS genre, m.title AS above_average, m.revenue, round(genreAvg) AS genre_avg
ORDER BY genre, m.revenue DESC;

// ---------------------------------------------------------------------------
// Cardinality
// ---------------------------------------------------------------------------

// Example 13: A subquery returning N rows multiplies the outer row N times
MATCH (m:Movie {title: 'The Matrix'})
CALL (m) {
  MATCH (m)<-[:ACTED_IN]-(p:Person)
  RETURN p.name AS actor
}
RETURN m.title, actor;   // 4 rows

// Example 14: A subquery returning zero rows ELIMINATES the outer row - it
// behaves like an inner join, not an outer one.
MATCH (m:Movie)
CALL (m) {
  MATCH (m)<-[r:RATED]-(:User) WHERE r.stars = 5
  RETURN count(r) AS fiveStars
}
RETURN m.title, fiveStars
ORDER BY m.title;

// The aggregate above always produces one row, so nothing is lost. But a
// non-aggregating subquery that matches nothing drops the row entirely:
MATCH (m:Movie)
CALL (m) {
  MATCH (m)<-[r:RATED]-(u:User) WHERE r.stars = 5
  RETURN u.name AS fan
}
RETURN m.title, fan
ORDER BY m.title;   // movies with no 5-star rating are absent

// Example 15: OPTIONAL CALL keeps the row and nulls the columns (Neo4j 5.23+)
MATCH (m:Movie)
OPTIONAL CALL (m) {
  MATCH (m)<-[r:RATED]-(u:User) WHERE r.stars = 5
  RETURN u.name AS fan
}
RETURN m.title, fan
ORDER BY m.title;

// Pre-5.23, get the same effect by aggregating inside the subquery so it
// always returns exactly one row:
MATCH (m:Movie)
CALL (m) {
  OPTIONAL MATCH (m)<-[r:RATED]-(u:User) WHERE r.stars = 5
  RETURN collect(u.name) AS fans
}
RETURN m.title, fans
ORDER BY m.title;

// ---------------------------------------------------------------------------
// Scoping rules
// ---------------------------------------------------------------------------
// - Only imported variables are visible inside the subquery
// - Only RETURNed variables escape it
// - A returned name must not collide with a variable already in outer scope
// - The subquery must end with RETURN (or be a unit subquery that only writes)

// Example 16: Renaming on the way out avoids a collision
MATCH (m:Movie {title: 'The Matrix'})
CALL (m) {
  MATCH (m)<-[:ACTED_IN]-(person:Person)
  RETURN person.name AS castMember
}
RETURN m.title, collect(castMember) AS cast;

// Example 17: A unit subquery returns nothing and does not change cardinality.
// Used for writes - see 11-transactions for CALL { ... } IN TRANSACTIONS.
//
//   MATCH (n:Thing)
//   CALL (n) { SET n.touched = true }
//   RETURN count(n);

// ---------------------------------------------------------------------------
// Nesting
// ---------------------------------------------------------------------------

// Example 18: Subqueries nest to any depth
MATCH (s:Studio)
CALL (s) {
  MATCH (s)<-[:PRODUCED_BY]-(m:Movie)
  CALL (m) {
    MATCH (m)<-[:ACTED_IN]-(p:Person)
    RETURN count(p) AS castSize
  }
  RETURN m.title AS title, castSize
  ORDER BY castSize DESC
  LIMIT 2
}
RETURN s.name AS studio, collect({film: title, cast: castSize}) AS biggest_casts
ORDER BY studio;

// ---------------------------------------------------------------------------
// When to use what
// ---------------------------------------------------------------------------
//   Need                                    Use
//   -------------------------------------   ---------------------------------
//   aggregate per outer row                 CALL subquery
//   top-N per group                         CALL subquery with ORDER BY/LIMIT
//   keep processing after a UNION           UNION inside a CALL subquery
//   existence test                          EXISTS { }
//   count of matches                        COUNT { }
//   left-join semantics                     OPTIONAL MATCH or OPTIONAL CALL
//   batched writes                          CALL { } IN TRANSACTIONS
//   simple pipeline stage                   WITH
