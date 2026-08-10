// Aggregation
// count, sum, avg, min, max, collect, percentiles, and the implicit grouping
// that replaces GROUP BY.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// Implicit grouping - there is no GROUP BY
// ---------------------------------------------------------------------------
// In a RETURN or WITH containing an aggregate, every non-aggregating
// expression automatically becomes a grouping key.

// Example 1: g.name is the grouping key
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
RETURN g.name AS genre, count(m) AS films
ORDER BY films DESC;

// Example 2: Two grouping keys
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
RETURN g.name AS genre, m.released AS year, count(*) AS films
ORDER BY genre, year;

// Example 3: No grouping key at all - the whole result is one group
MATCH (m:Movie)
RETURN count(m) AS films,
       avg(m.runtime) AS avg_runtime,
       sum(m.revenue) AS total_revenue;

// ---------------------------------------------------------------------------
// count
// ---------------------------------------------------------------------------

// Example 4: count(*) counts rows; count(expr) skips nulls
MATCH (m:Movie)
RETURN count(*) AS rows,
       count(m) AS non_null_nodes,
       count(m.tagline) AS non_null_taglines;

// Example 5: count(DISTINCT ...) deduplicates before counting
MATCH (p:Person)-[:ACTED_IN]->(m:Movie)-[:IN_GENRE]->(g:Genre)
RETURN p.name AS actor,
       count(*) AS rows,
       count(DISTINCT m) AS films,
       count(DISTINCT g) AS genres
ORDER BY films DESC, actor
LIMIT 10;

// Example 6: Counting a label is answered from store statistics - O(1)
MATCH (m:Movie) RETURN count(m) AS movies;

// Example 7: Counting a pattern with COUNT {} avoids expanding into rows
MATCH (m:Movie)
RETURN m.title,
       COUNT { (m)<-[:ACTED_IN]-() } AS cast_size,
       COUNT { (m)<-[:RATED]-() }    AS ratings
ORDER BY cast_size DESC, m.title
LIMIT 10;

// ---------------------------------------------------------------------------
// sum, avg, min, max
// ---------------------------------------------------------------------------

// Example 8: The numeric aggregates together
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
RETURN g.name AS genre,
       count(m) AS films,
       sum(m.revenue) AS total_revenue,
       round(avg(m.revenue)) AS avg_revenue,
       min(m.released) AS earliest,
       max(m.released) AS latest
ORDER BY total_revenue DESC;

// Example 9: min/max work on strings and temporal values too
MATCH (u:User)
RETURN min(u.name) AS first_alphabetically,
       max(u.name) AS last_alphabetically,
       min(u.joined) AS earliest_join,
       max(u.joined) AS latest_join;

// Example 10: All aggregates skip nulls. avg over no non-null values is null,
// but sum over none is 0.
MATCH (m:Movie)
RETURN count(m.tagline) AS taglines_present,
       count(*) AS total_movies;

// Example 11: Weighted average - compute the numerator and denominator
// separately rather than averaging averages
MATCH (u:User)-[r:RATED]->(m:Movie)-[:IN_GENRE]->(g:Genre)
RETURN g.name AS genre,
       count(r) AS votes,
       round(1.0 * sum(r.stars) / count(r), 3) AS weighted_avg,
       round(avg(r.stars), 3) AS plain_avg
ORDER BY votes DESC;

// ---------------------------------------------------------------------------
// collect
// ---------------------------------------------------------------------------

// Example 12: Gather values into a list
MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(p:Person)
RETURN m.title, collect(p.name) AS cast;

// Example 13: collect skips nulls - a movie with no director yields [] not [null]
MATCH (m:Movie)
OPTIONAL MATCH (m)<-[:DIRECTED]-(d:Person)
RETURN m.title, collect(d.name) AS directors
ORDER BY m.title
LIMIT 8;

// Example 14: collect(DISTINCT ...) deduplicates
MATCH (p:Person)-[:ACTED_IN]->(:Movie)-[:IN_GENRE]->(g:Genre)
RETURN p.name AS actor, collect(DISTINCT g.name) AS genres
ORDER BY actor
LIMIT 10;

// Example 15: collect maps to build nested results
MATCH (m:Movie {title: 'Apollo 13'})<-[r:ACTED_IN]-(p:Person)
RETURN m.title,
       collect({name: p.name, roles: r.roles, billing: r.billing}) AS cast;

// Example 16: collect whole nodes, then work with the list
MATCH (g:Genre {name: 'Sci-Fi'})<-[:IN_GENRE]-(m:Movie)
WITH collect(m) AS films
RETURN size(films) AS count,
       [f IN films WHERE f.released > 2000 | f.title] AS modern,
       reduce(total = 0, f IN films | total + f.revenue) AS combined_revenue;

// Example 17: collect respects a preceding ORDER BY - this is how you get an
// ordered list out of an aggregate
MATCH (g:Genre {name: 'Action'})<-[:IN_GENRE]-(m:Movie)
WITH g, m ORDER BY m.released
RETURN g.name, collect(m.title) AS chronological;

// Example 18: Top-N per group - order, collect, slice
MATCH (g:Genre)<-[:IN_GENRE]-(m:Movie)
WITH g, m ORDER BY m.revenue DESC
WITH g, collect({title: m.title, revenue: m.revenue})[0..3] AS top3
RETURN g.name AS genre, top3
ORDER BY genre;

// ---------------------------------------------------------------------------
// Statistical aggregates
// ---------------------------------------------------------------------------

// Example 19: Standard deviation. stDev is the sample form (n-1), stDevP the
// population form (n).
MATCH (m:Movie)
RETURN round(avg(m.runtime), 2) AS mean_runtime,
       round(stDev(m.runtime), 2) AS sample_stddev,
       round(stDevP(m.runtime), 2) AS population_stddev;

// Example 20: Percentiles. percentileDisc returns an actual value from the
// data; percentileCont interpolates between the two nearest.
MATCH (m:Movie)
RETURN percentileDisc(m.runtime, 0.5)  AS median_discrete,
       percentileCont(m.runtime, 0.5)  AS median_continuous,
       percentileDisc(m.runtime, 0.9)  AS p90,
       percentileCont(m.runtime, 0.95) AS p95;

// Example 21: Percentiles per group
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
RETURN g.name AS genre,
       count(m) AS films,
       percentileDisc(m.revenue, 0.5) AS median_revenue
ORDER BY median_revenue DESC;

// ---------------------------------------------------------------------------
// Conditional aggregation
// ---------------------------------------------------------------------------
// Cypher has no FILTER clause; put a CASE inside the aggregate instead.

// Example 22: Count only the rows meeting a condition
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
RETURN g.name AS genre,
       count(*) AS total,
       count(CASE WHEN m.released >= 2000 THEN 1 END) AS since_2000,
       sum(CASE WHEN m.revenue > m.budget THEN 1 ELSE 0 END) AS profitable,
       round(100.0 * sum(CASE WHEN m.revenue > m.budget THEN 1 ELSE 0 END) / count(*), 1)
         AS profitable_pct
ORDER BY total DESC;

// Example 23: Pivot - one column per category
MATCH (u:User)-[r:RATED]->(:Movie)
RETURN u.name AS user,
       count(CASE WHEN r.stars = 5 THEN 1 END) AS five,
       count(CASE WHEN r.stars = 4 THEN 1 END) AS four,
       count(CASE WHEN r.stars = 3 THEN 1 END) AS three,
       count(CASE WHEN r.stars <= 2 THEN 1 END) AS two_or_less
ORDER BY user;

// Example 24: Conditional collect
MATCH (p:Person)-[:ACTED_IN]->(m:Movie)
RETURN p.name AS actor,
       collect(CASE WHEN m.released < 2000 THEN m.title END) AS pre_2000,
       collect(CASE WHEN m.released >= 2000 THEN m.title END) AS post_2000
ORDER BY actor
LIMIT 8;

// ---------------------------------------------------------------------------
// Multiple aggregation levels
// ---------------------------------------------------------------------------

// Example 25: Aggregate, then aggregate the aggregate
MATCH (u:User)-[r:RATED]->(m:Movie)
WITH m, avg(r.stars) AS movieAvg, count(r) AS votes
WHERE votes >= 3
RETURN count(m) AS well_voted_films,
       round(avg(movieAvg), 3) AS avg_of_averages,
       round(min(movieAvg), 2) AS worst,
       round(max(movieAvg), 2) AS best;

// Example 26: Percentage of a total - compute the total first, then divide
MATCH (m:Movie)
WITH sum(m.revenue) AS grandTotal
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
WITH g, sum(m.revenue) AS genreRevenue, grandTotal
RETURN g.name AS genre,
       genreRevenue,
       round(100.0 * genreRevenue / grandTotal, 2) AS pct_of_total
ORDER BY genreRevenue DESC;

// Note the total exceeds 100% because a film belongs to several genres.

// Example 27: Running totals - collect ordered, then reduce over prefixes
MATCH (m:Movie)
WITH m ORDER BY m.released
WITH collect({year: m.released, revenue: m.revenue}) AS rows
UNWIND range(0, size(rows) - 1) AS i
RETURN rows[i].year AS year,
       rows[i].revenue AS revenue,
       reduce(s = 0, j IN range(0, i) | s + rows[j].revenue) AS running_total
ORDER BY year
LIMIT 10;

// Cypher has no window functions. For real analytics workloads, either shape
// the query like the above, use APOC, or push the calculation to the client.

// ---------------------------------------------------------------------------
// Aggregation gotchas
// ---------------------------------------------------------------------------

// Example 28: Adding a column silently changes the grouping. Here count is
// always 1 because m.title joins the grouping key.
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
RETURN g.name, m.title, count(*) AS always_one
ORDER BY g.name, m.title
LIMIT 5;

// Example 29: Double counting through two expansions. 4 actors x 2 genres
// makes count(*) = 8 rather than 4 and 2.
MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(p:Person)
MATCH (m)-[:IN_GENRE]->(g:Genre)
RETURN count(*) AS inflated,
       count(DISTINCT p) AS actors,
       count(DISTINCT g) AS genres;

// Example 30: An aggregate over an OPTIONAL MATCH that found nothing still
// produces a row, with count 0 - which is the whole point of using it.
MATCH (m:Movie {title: 'The Matrix Revolutions'})
OPTIONAL MATCH (m)<-[r:RATED]-(:User)
RETURN m.title, count(r) AS ratings, avg(r.stars) AS avg_stars;
