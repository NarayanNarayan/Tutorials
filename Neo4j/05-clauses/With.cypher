// WITH
// The pipeline operator. WITH ends one query part and begins the next,
// carrying forward only the variables you name.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// What WITH does
// ---------------------------------------------------------------------------
// 1. Projects: only the variables listed survive into the next part
// 2. Aggregates: any aggregate function forces grouping on the other columns
// 3. Filters: WHERE after WITH is Cypher's HAVING
// 4. Orders and paginates mid-query: ORDER BY / SKIP / LIMIT
// 5. Separates read from write, and one write from the next

// Example 1: Projection - only m and count survive; p is gone afterwards
MATCH (p:Person)-[:ACTED_IN]->(m:Movie)
WITH m, count(p) AS castSize
RETURN m.title, castSize
ORDER BY castSize DESC, m.title;

// Example 2: Referring to a dropped variable is an error. Uncomment to see:
// MATCH (p:Person)-[:ACTED_IN]->(m:Movie)
// WITH m, count(p) AS castSize
// RETURN p.name, castSize;

// Example 3: Carry a variable through explicitly to keep it
MATCH (p:Person)-[:ACTED_IN]->(m:Movie)
WITH p, m, m.released AS year
WHERE year > 2005
RETURN p.name, m.title, year
ORDER BY year, p.name
LIMIT 10;

// ---------------------------------------------------------------------------
// WITH as HAVING
// ---------------------------------------------------------------------------

// Example 4: Filter on an aggregate. WHERE cannot follow RETURN, so the
// aggregation has to happen in a WITH first.
MATCH (p:Person)-[:ACTED_IN]->(m:Movie)
WITH p, count(m) AS films
WHERE films >= 4
RETURN p.name AS prolific, films
ORDER BY films DESC, p.name;

// Example 5: Several aggregates, filtered together
MATCH (g:Genre)<-[:IN_GENRE]-(m:Movie)
WITH g, count(m) AS films, avg(m.runtime) AS avgRuntime, sum(m.revenue) AS totalRevenue
WHERE films >= 3 AND avgRuntime > 120
RETURN g.name AS genre, films, round(avgRuntime, 1) AS avg_runtime, totalRevenue
ORDER BY films DESC;

// Example 6: Filtering on a computed non-aggregate needs no WITH, but a WITH
// makes it readable when the expression is long
MATCH (m:Movie)
WITH m, m.revenue - m.budget AS profit, 1.0 * m.revenue / m.budget AS multiple
WHERE profit > 100000000 AND multiple > 3
RETURN m.title, profit, round(multiple, 2) AS revenue_multiple
ORDER BY profit DESC;

// ---------------------------------------------------------------------------
// Implicit grouping
// ---------------------------------------------------------------------------
// There is no GROUP BY in Cypher. Every non-aggregating expression in a WITH
// or RETURN that also contains an aggregate becomes a grouping key.

// Example 7: g is the grouping key; count(m) aggregates within each group
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
RETURN g.name AS genre, count(m) AS films
ORDER BY films DESC;

// Example 8: Two grouping keys
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
RETURN g.name AS genre, m.released AS year, count(m) AS films
ORDER BY genre, year;

// Example 9: A subtle one - grouping by a node groups by identity, while
// grouping by a property groups by value. Different results if two nodes
// share a property value.
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
WITH g, count(m) AS films
RETURN g.name, films ORDER BY films DESC;

// Example 10: Accidental grouping. Adding m.title here makes the count 1 per
// row, because title becomes part of the grouping key.
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
RETURN g.name AS genre, m.title AS title, count(*) AS always_one
ORDER BY genre, title
LIMIT 10;

// ---------------------------------------------------------------------------
// Chaining WITH
// ---------------------------------------------------------------------------

// Example 11: Multi-stage aggregation - per-genre averages, then the overall
// best genre per decade
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
WITH g, m.released / 10 * 10 AS decade, avg(m.revenue) AS avgRevenue
WITH decade, g, avgRevenue
ORDER BY decade, avgRevenue DESC
WITH decade, collect({genre: g.name, revenue: round(avgRevenue)})[0] AS best
RETURN decade, best.genre AS top_genre, best.revenue AS avg_revenue
ORDER BY decade;

// Example 12: Aggregate, then re-expand. The WITH boundary is what lets you
// go back to the graph with the aggregated set.
MATCH (u:User)-[r:RATED]->(m:Movie)
WITH m, avg(r.stars) AS rating, count(r) AS votes
WHERE votes >= 3 AND rating >= 4.0
MATCH (m)<-[:ACTED_IN]-(p:Person)
RETURN p.name AS actor,
       count(DISTINCT m) AS well_rated_films,
       round(avg(rating), 2) AS avg_rating
ORDER BY well_rated_films DESC, avg_rating DESC, actor
LIMIT 10;

// ---------------------------------------------------------------------------
// ORDER BY / SKIP / LIMIT inside WITH
// ---------------------------------------------------------------------------

// Example 13: Top-N per group. Sort inside a WITH, collect, then slice.
MATCH (g:Genre)<-[:IN_GENRE]-(m:Movie)
WITH g, m
ORDER BY m.revenue DESC
WITH g, collect(m.title)[0..3] AS topThree
RETURN g.name AS genre, topThree
ORDER BY genre;

// Example 14: LIMIT mid-query - take the top 3 movies, then expand only those
MATCH (m:Movie)
WITH m ORDER BY m.revenue DESC LIMIT 3
MATCH (m)<-[:ACTED_IN]-(p:Person)
RETURN m.title, m.revenue, collect(p.name) AS cast
ORDER BY m.revenue DESC;

// Example 15: This is genuinely different from a LIMIT at the end - the
// expansion only touches 3 movies instead of all 18.
PROFILE
MATCH (m:Movie)
WITH m ORDER BY m.revenue DESC LIMIT 3
MATCH (m)<-[:ACTED_IN]-(p:Person)
RETURN m.title, count(p);

PROFILE
MATCH (m:Movie)<-[:ACTED_IN]-(p:Person)
WITH m, count(p) AS c
ORDER BY m.revenue DESC LIMIT 3
RETURN m.title, c;

// ---------------------------------------------------------------------------
// WITH * and DISTINCT
// ---------------------------------------------------------------------------

// Example 16: WITH * carries everything currently in scope
MATCH (p:Person)-[:ACTED_IN]->(m:Movie)
WITH *, m.released AS year
WHERE year = 1999
RETURN p.name, m.title, year;

// Example 17: WITH DISTINCT deduplicates the projected rows
MATCH (p:Person)-[:ACTED_IN]->(:Movie)-[:IN_GENRE]->(g:Genre)
WITH DISTINCT p, g
RETURN p.name AS actor, collect(g.name) AS genres
ORDER BY actor
LIMIT 10;

// Example 18: Without DISTINCT the same actor/genre pair repeats once per film
MATCH (p:Person)-[:ACTED_IN]->(:Movie)-[:IN_GENRE]->(g:Genre)
WITH p, g
RETURN p.name AS actor, collect(g.name) AS genres_with_duplicates
ORDER BY actor
LIMIT 5;

// ---------------------------------------------------------------------------
// WITH separating reads and writes
// ---------------------------------------------------------------------------

// Example 19: A WITH is required between a write clause and a following read.
// Uncomment the CREATE version to see the pattern (it is commented out so
// this file stays read-only):
//
//   MATCH (p:Person {name: 'Keanu Reeves'})
//   CREATE (m:Movie {title: 'New Film'})
//   WITH p, m
//   MATCH (g:Genre {name: 'Action'})
//   CREATE (m)-[:IN_GENRE]->(g);

// Example 20: WITH also forces evaluation order, which matters when a later
// clause must see the result of an earlier aggregate rather than the raw rows.
MATCH (m:Movie)
WITH avg(m.revenue) AS avgRevenue
MATCH (m:Movie)
WHERE m.revenue > avgRevenue
RETURN m.title, m.revenue, round(avgRevenue) AS average
ORDER BY m.revenue DESC;

// ---------------------------------------------------------------------------
// Common mistakes
// ---------------------------------------------------------------------------

// Example 21: Aggregating too early collapses rows you still needed
MATCH (p:Person)-[:ACTED_IN]->(m:Movie)
WITH p, count(m) AS films          // m is gone here
RETURN p.name, films
ORDER BY films DESC
LIMIT 5;

// If you need both the count and the films, collect them:
MATCH (p:Person)-[:ACTED_IN]->(m:Movie)
WITH p, count(m) AS films, collect(m.title) AS titles
RETURN p.name, films, titles
ORDER BY films DESC
LIMIT 5;

// Example 22: An alias defined in WITH shadows the original. This is legal
// and occasionally confusing.
MATCH (m:Movie)
WITH m.title AS m
RETURN m ORDER BY m LIMIT 3;

// Example 23: Ordering in a WITH is not preserved through a later aggregation
// unless the aggregation is order-sensitive (collect is). This works:
MATCH (g:Genre)<-[:IN_GENRE]-(m:Movie)
WITH g, m ORDER BY m.released
WITH g, collect(m.title) AS chronological
RETURN g.name, chronological
ORDER BY g.name;
