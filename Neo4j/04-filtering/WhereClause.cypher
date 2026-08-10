// WHERE
// Where filters go, what they can reference, and how placement changes both
// the result and the plan.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// Basic filtering
// ---------------------------------------------------------------------------

// Example 1: A single predicate
MATCH (m:Movie)
WHERE m.released > 2005
RETURN m.title, m.released
ORDER BY m.released;

// Example 2: Combining with AND / OR / NOT
MATCH (m:Movie)
WHERE m.released >= 1999 AND m.released <= 2003 AND m.runtime > 130
RETURN m.title, m.released, m.runtime
ORDER BY m.released, m.title;

MATCH (m:Movie)
WHERE m.budget > 100000000 OR m.revenue > 400000000
RETURN m.title, m.budget, m.revenue
ORDER BY m.revenue DESC;

MATCH (m:Movie)
WHERE NOT m.released = 2003
RETURN count(m) AS not_from_2003;

// Example 3: Parentheses control precedence. NOT binds tighter than AND,
// which binds tighter than OR - so write the parentheses you mean.
MATCH (m:Movie)
WHERE (m.released < 1995 OR m.released > 2010) AND m.runtime > 120
RETURN m.title, m.released, m.runtime
ORDER BY m.released;

// ---------------------------------------------------------------------------
// Where WHERE can appear
// ---------------------------------------------------------------------------

// Example 4: After MATCH - filters the matched rows
MATCH (p:Person)-[:ACTED_IN]->(m:Movie)
WHERE m.released > 2000
RETURN p.name, m.title
ORDER BY p.name, m.title
LIMIT 10;

// Example 5: After WITH - filters an intermediate result. This is Cypher's
// equivalent of HAVING.
MATCH (p:Person)-[:ACTED_IN]->(m:Movie)
WITH p, count(m) AS films
WHERE films >= 4
RETURN p.name AS prolific_actor, films
ORDER BY films DESC, p.name;

// Example 6: Attached to OPTIONAL MATCH - part of the optional pattern, not a
// filter on the result. See 03-matching/OptionalMatch.cypher.
MATCH (m:Movie)
OPTIONAL MATCH (u:User)-[r:RATED]->(m)
WHERE r.stars = 5
RETURN m.title, count(r) AS five_star_ratings
ORDER BY five_star_ratings DESC, m.title
LIMIT 10;

// Example 7: Inline inside a node or relationship pattern (Neo4j 5.x) - the
// filter sits next to what it filters
MATCH (m:Movie WHERE m.released > 2000)-[r:ACTED_IN WHERE r.billing = 1]-(p:Person)
RETURN m.title, p.name AS lead
ORDER BY m.title;

// Example 8: Inside a pattern comprehension
MATCH (p:Person {name: 'Tom Hanks'})
RETURN [(p)-[:ACTED_IN]->(m:Movie) WHERE m.released > 1996 | m.title] AS later_films;

// Example 9: Inside an EXISTS / COUNT subquery
MATCH (p:Person)
WHERE EXISTS { (p)-[:ACTED_IN]->(m:Movie) WHERE m.revenue > 400000000 }
RETURN p.name AS acted_in_a_blockbuster
ORDER BY p.name;

// ---------------------------------------------------------------------------
// Placement matters
// ---------------------------------------------------------------------------

// Example 10: Filtering early cuts the work downstream. Both queries return
// the same answer; the first expands fewer nodes.
PROFILE
MATCH (m:Movie)
WHERE m.released = 1999
MATCH (m)<-[:ACTED_IN]-(p:Person)
RETURN p.name;

PROFILE
MATCH (m:Movie)<-[:ACTED_IN]-(p:Person)
WHERE m.released = 1999
RETURN p.name;

// The planner usually reorders these into the same thing. It cannot when the
// filter depends on an aggregate, which is exactly when placement matters:

// Example 11: The filter must run after the aggregation, so it cannot be
// pushed down - the full expansion happens either way.
MATCH (g:Genre)<-[:IN_GENRE]-(m:Movie)
WITH g, avg(m.runtime) AS avgRuntime
WHERE avgRuntime > 125
RETURN g.name, round(avgRuntime, 1) AS avg_runtime
ORDER BY avg_runtime DESC;

// ---------------------------------------------------------------------------
// Filtering on relationships
// ---------------------------------------------------------------------------

// Example 12: On a relationship property
MATCH (u:User)-[r:RATED]->(m:Movie)
WHERE r.stars >= 4
RETURN u.name, m.title, r.stars
ORDER BY u.name, m.title
LIMIT 10;

// Example 13: On the relationship type, when the type is dynamic
MATCH (p:Person)-[r]->(m:Movie)
WHERE type(r) IN ['DIRECTED', 'PRODUCED']
RETURN p.name, type(r) AS role, m.title
ORDER BY p.name, m.title
LIMIT 10;

// Example 14: On a label, as an expression rather than in the pattern
MATCH (n)
WHERE n:Movie AND n.released > 2010
RETURN n.title, n.released;

// Example 15: On labels() for multi-label logic
MATCH (n)
WHERE 'Movie' IN labels(n)
RETURN count(n) AS movies;

// ---------------------------------------------------------------------------
// Filtering on nodes themselves
// ---------------------------------------------------------------------------

// Example 16: Inequality between two bound nodes
MATCH (a:Person)-[:ACTED_IN]->(m:Movie)<-[:ACTED_IN]-(b:Person)
WHERE a.name = 'Keanu Reeves' AND a <> b
RETURN DISTINCT b.name AS co_actor
ORDER BY co_actor;

// Example 17: Membership in a list of nodes
MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(cast:Person)
WITH collect(cast) AS matrixCast
MATCH (p:Person)-[:ACTED_IN]->(other:Movie)
WHERE p IN matrixCast AND other.title <> 'The Matrix'
RETURN p.name, collect(other.title) AS other_films
ORDER BY p.name;

// Example 18: Pattern predicates - filter by the existence of a shape
MATCH (p:Person)
WHERE (p)-[:DIRECTED]->(:Movie)-[:IN_GENRE]->(:Genre {name: 'Sci-Fi'})
RETURN p.name AS directed_scifi
ORDER BY p.name;

// ---------------------------------------------------------------------------
// WHERE with subqueries in scope
// ---------------------------------------------------------------------------

// Example 19: Compare a row against an aggregate computed earlier
MATCH (m:Movie)
WITH avg(m.runtime) AS avgRuntime
MATCH (m:Movie)
WHERE m.runtime > avgRuntime
RETURN m.title, m.runtime, round(avgRuntime, 1) AS average
ORDER BY m.runtime DESC;

// Example 20: Correlated - each movie compared to its own genre's average
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
WITH g, avg(m.runtime) AS genreAvg
MATCH (m:Movie)-[:IN_GENRE]->(g)
WHERE m.runtime > genreAvg
RETURN g.name AS genre, m.title AS above_genre_average,
       m.runtime, round(genreAvg, 1) AS genre_avg
ORDER BY genre, m.runtime DESC;

// ---------------------------------------------------------------------------
// Common mistakes
// ---------------------------------------------------------------------------

// Example 21: A misspelled property is null, and null is not an error. This
// returns zero rows and no warning.
MATCH (m:Movie)
WHERE m.Released > 2000        // capital R - the property is `released`
RETURN count(m) AS silently_zero;

// Example 22: Comparing to null is never true. Use IS NULL / IS NOT NULL.
MATCH (m:Movie)
WHERE m.tagline = null
RETURN count(m) AS always_zero;

MATCH (m:Movie)
WHERE m.tagline IS NULL
RETURN m.title AS actually_null;

// Example 23: NOT with null is still null, so a NOT predicate silently drops
// rows where the property is missing.
MATCH (m:Movie)
WHERE NOT m.tagline CONTAINS 'end'
RETURN count(m) AS excludes_null_taglines_too;

MATCH (m:Movie)
WHERE m.tagline IS NULL OR NOT m.tagline CONTAINS 'end'
RETURN count(m) AS includes_null_taglines;

// See NullHandling.cypher for the full three-valued logic story.
