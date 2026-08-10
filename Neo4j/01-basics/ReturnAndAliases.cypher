// RETURN, Aliases, and Projections
// Shaping the result set: what comes back, under what name, in what order.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// What you can return
// ---------------------------------------------------------------------------

// Example 1: A whole node. Browser draws it; cypher-shell prints its
// properties and labels.
MATCH (m:Movie {title: 'The Matrix'}) RETURN m;

// Example 2: Individual properties - almost always what you want over the
// wire, since it transfers far less data.
MATCH (m:Movie {title: 'The Matrix'}) RETURN m.title, m.released, m.runtime;

// Example 3: A whole relationship, and a whole path
MATCH (p:Person {name: 'Keanu Reeves'})-[r:ACTED_IN]->(m:Movie {title: 'The Matrix'})
RETURN r;

MATCH path = (p:Person {name: 'Keanu Reeves'})-[:ACTED_IN]->(:Movie)
RETURN path LIMIT 2;

// Example 4: Literals and expressions - no MATCH required at all
RETURN 1 + 1 AS sum, 'hello' AS greeting, [1, 2, 3] AS list, {a: 1} AS map;

// Example 5: A computed column
MATCH (m:Movie)
RETURN m.title AS title,
       m.revenue - m.budget AS profit,
       round(100.0 * (m.revenue - m.budget) / m.budget, 1) AS roi_percent
ORDER BY profit DESC
LIMIT 5;

// ---------------------------------------------------------------------------
// Aliases
// ---------------------------------------------------------------------------

// Example 6: Without an alias, the column is named after the expression
MATCH (m:Movie {title: 'Speed'}) RETURN m.released;

// Example 7: With AS, you control the column name
MATCH (m:Movie {title: 'Speed'}) RETURN m.released AS year_released;

// Example 8: Backticks allow spaces and punctuation in a column name
MATCH (m:Movie {title: 'Speed'})
RETURN m.title AS `Film Title`, m.released AS `Year Released`;

// Example 9: An alias defined in WITH is usable downstream; one defined in
// RETURN is not, because RETURN is the last thing that happens.
MATCH (m:Movie)
WITH m, m.revenue - m.budget AS profit
WHERE profit > 200000000
RETURN m.title AS title, profit
ORDER BY profit DESC;

// ---------------------------------------------------------------------------
// DISTINCT
// ---------------------------------------------------------------------------

// Example 10: Without DISTINCT, one row per matched path - actors appear once
// per Sci-Fi film.
MATCH (p:Person)-[:ACTED_IN]->(:Movie)-[:IN_GENRE]->(:Genre {name: 'Sci-Fi'})
RETURN p.name AS actor
ORDER BY actor;

// Example 11: DISTINCT deduplicates the whole returned row
MATCH (p:Person)-[:ACTED_IN]->(:Movie)-[:IN_GENRE]->(:Genre {name: 'Sci-Fi'})
RETURN DISTINCT p.name AS actor
ORDER BY actor;

// Example 12: DISTINCT applies to every returned column together, so adding a
// column that varies brings the duplicates back.
MATCH (p:Person)-[:ACTED_IN]->(m:Movie)-[:IN_GENRE]->(:Genre {name: 'Sci-Fi'})
RETURN DISTINCT p.name AS actor, m.title AS film
ORDER BY actor, film;

// Example 13: DISTINCT inside an aggregate is different - it deduplicates the
// values fed to that one function.
MATCH (p:Person)-[:ACTED_IN]->(m:Movie)-[:IN_GENRE]->(g:Genre)
RETURN p.name AS actor,
       count(m)          AS rows,
       count(DISTINCT m) AS distinct_films,
       collect(DISTINCT g.name) AS genres
ORDER BY distinct_films DESC, actor
LIMIT 5;

// ---------------------------------------------------------------------------
// Maps and lists as return values
// ---------------------------------------------------------------------------
// A map cannot be *stored* as a property, but it can certainly be *returned* -
// this is how drivers get nested JSON-shaped results out of Cypher.

// Example 14: Build a map literal
MATCH (m:Movie {title: 'Cloud Atlas'})
RETURN {title: m.title, year: m.released, minutes: m.runtime} AS movie;

// Example 15: Map projection - a compact syntax for "these keys off this node"
MATCH (m:Movie {title: 'Cloud Atlas'})
RETURN m {.title, .released, .runtime} AS movie;

// Example 16: Map projection with extra computed keys, and .* for everything
MATCH (m:Movie {title: 'Cloud Atlas'})
RETURN m {
  .title,
  .released,
  profit: m.revenue - m.budget,
  hours: round(m.runtime / 60.0, 2)
} AS movie;

MATCH (m:Movie {title: 'Speed'})
RETURN m {.*} AS everything;

// Example 17: Nested projections - the shape a REST API would return
MATCH (m:Movie {title: 'The Matrix'})
RETURN m {
  .title,
  .released,
  genres: [(m)-[:IN_GENRE]->(g:Genre) | g.name],
  cast: [(p:Person)-[r:ACTED_IN]->(m) | p {.name, roles: r.roles, billing: r.billing}],
  directors: [(p:Person)-[:DIRECTED]->(m) | p.name]
} AS movie;

// Example 18: The same idea one level deeper
MATCH (s:Studio {name: 'Warner Bros.'})
RETURN s {
  .name,
  .country,
  films: [(m:Movie)-[:PRODUCED_BY]->(s) | m {
    .title,
    .released,
    genres: [(m)-[:IN_GENRE]->(g:Genre) | g.name]
  }]
} AS studio;

// ---------------------------------------------------------------------------
// ORDER BY, SKIP, LIMIT
// ---------------------------------------------------------------------------
// Covered fully in 05-clauses; the essentials here because you need them
// immediately.

// Example 19: Sort ascending (default) and descending
MATCH (m:Movie) RETURN m.title, m.released ORDER BY m.released DESC LIMIT 5;

// Example 20: Multiple sort keys, mixed directions
MATCH (m:Movie)
RETURN m.title AS title, m.released AS year, m.runtime AS minutes
ORDER BY year DESC, minutes ASC
LIMIT 8;

// Example 21: Sort by an expression, including one not returned
MATCH (m:Movie)
RETURN m.title AS title
ORDER BY m.revenue - m.budget DESC
LIMIT 5;

// Example 22: Nulls sort last ascending, first descending
MATCH (m:Movie)
RETURN m.title AS title, m.tagline AS tagline
ORDER BY m.tagline ASC
LIMIT 5;

// Example 23: Pagination
MATCH (m:Movie) RETURN m.title ORDER BY m.title SKIP 0 LIMIT 5;
MATCH (m:Movie) RETURN m.title ORDER BY m.title SKIP 5 LIMIT 5;

// ---------------------------------------------------------------------------
// RETURN * and no return at all
// ---------------------------------------------------------------------------

// Example 24: RETURN * returns every variable currently in scope. Convenient
// while exploring, too broad for application code.
MATCH (p:Person {name: 'Meg Ryan'})-[r:ACTED_IN]->(m:Movie)
RETURN *;

// Example 25: A query need not return anything. FINISH (Neo4j 5.x) ends a
// query with no result - useful for write-only statements where RETURN would
// force the caller to consume rows.
MATCH (m:Movie {title: 'The Matrix'})
FINISH;
