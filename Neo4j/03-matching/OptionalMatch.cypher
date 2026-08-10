// OPTIONAL MATCH
// The graph equivalent of a LEFT OUTER JOIN: keep the row even when the
// pattern does not match, filling the unmatched variables with null.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// The basic behaviour
// ---------------------------------------------------------------------------

// Example 1: Plain MATCH drops rows with no match. People who never directed
// simply vanish from this result.
MATCH (p:Person)-[:DIRECTED]->(m:Movie)
RETURN p.name AS person, m.title AS directed
ORDER BY person
LIMIT 10;

// Example 2: OPTIONAL MATCH keeps every Person, with null where there is no
// directing credit.
MATCH (p:Person)
OPTIONAL MATCH (p)-[:DIRECTED]->(m:Movie)
RETURN p.name AS person, m.title AS directed
ORDER BY person
LIMIT 10;

// Example 3: A row per Person, with a list that may be empty
MATCH (p:Person)
OPTIONAL MATCH (p)-[:DIRECTED]->(m:Movie)
RETURN p.name AS person, collect(m.title) AS directed
ORDER BY person
LIMIT 10;

// Note collect() skips nulls, so a person who directed nothing gets [] rather
// than [null]. That is usually what you want.

// ---------------------------------------------------------------------------
// Several optional expansions
// ---------------------------------------------------------------------------

// Example 4: A full profile per person, whatever roles they happen to have
MATCH (p:Person)
OPTIONAL MATCH (p)-[:ACTED_IN]->(acted:Movie)
OPTIONAL MATCH (p)-[:DIRECTED]->(directed:Movie)
OPTIONAL MATCH (p)-[:WROTE]->(wrote:Movie)
RETURN p.name AS person,
       count(DISTINCT acted)    AS acted_in,
       count(DISTINCT directed) AS directed,
       count(DISTINCT wrote)    AS wrote
ORDER BY acted_in DESC, person
LIMIT 15;

// Example 5: Careful - several OPTIONAL MATCHes still multiply rows. Lana
// Wachowski both directed and wrote several films, so the two expansions
// produce (directed x wrote) rows, not (directed + wrote).
MATCH (p:Person {name: 'Lana Wachowski'})
OPTIONAL MATCH (p)-[:DIRECTED]->(d:Movie)
OPTIONAL MATCH (p)-[:WROTE]->(w:Movie)
RETURN count(*) AS multiplied_rows;

// Example 6: Aggregate between them with WITH to keep the counts honest
MATCH (p:Person {name: 'Lana Wachowski'})
OPTIONAL MATCH (p)-[:DIRECTED]->(d:Movie)
WITH p, collect(DISTINCT d.title) AS directed
OPTIONAL MATCH (p)-[:WROTE]->(w:Movie)
RETURN p.name, directed, collect(DISTINCT w.title) AS wrote;

// Example 7: Or sidestep the problem entirely with pattern comprehensions
MATCH (p:Person {name: 'Lana Wachowski'})
RETURN p.name,
       [(p)-[:DIRECTED]->(m:Movie) | m.title] AS directed,
       [(p)-[:WROTE]->(m:Movie)    | m.title] AS wrote,
       [(p)-[:PRODUCED]->(m:Movie) | m.title] AS produced;

// ---------------------------------------------------------------------------
// WHERE inside OPTIONAL MATCH
// ---------------------------------------------------------------------------
// This is the subtlety that trips everyone up. A WHERE attached to an
// OPTIONAL MATCH is part of the optional pattern: it decides what counts as a
// match. A WHERE in a later clause filters the rows AFTER the optional match,
// and will therefore remove the null rows you were trying to keep.

// Example 8: WHERE inside - keeps every movie, showing only high ratings
MATCH (m:Movie)
OPTIONAL MATCH (u:User)-[r:RATED]->(m)
WHERE r.stars = 5
RETURN m.title AS movie, collect(u.name) AS five_star_raters
ORDER BY movie;

// Example 9: WHERE after - silently turns the OPTIONAL MATCH back into a
// plain MATCH, because rows where r is null fail `r.stars = 5`.
MATCH (m:Movie)
OPTIONAL MATCH (u:User)-[r:RATED]->(m)
WITH m, u, r
WHERE r.stars = 5
RETURN m.title AS movie, collect(u.name) AS five_star_raters
ORDER BY movie;

// Compare the row counts of the two above - Example 8 returns every movie,
// Example 9 only those with a five-star rating.

// Example 10: If you must filter after, allow for null explicitly
MATCH (m:Movie)
OPTIONAL MATCH (u:User)-[r:RATED]->(m)
WITH m, u, r
WHERE r IS NULL OR r.stars = 5
RETURN m.title AS movie, collect(u.name) AS five_star_raters
ORDER BY movie;

// ---------------------------------------------------------------------------
// Finding what is missing
// ---------------------------------------------------------------------------

// Example 11: Anti-join - movies nobody has rated
MATCH (m:Movie)
OPTIONAL MATCH (:User)-[r:RATED]->(m)
WITH m, count(r) AS ratings
WHERE ratings = 0
RETURN m.title AS unrated_movie
ORDER BY unrated_movie;

// Example 12: The same question with NOT EXISTS - usually clearer and faster,
// because it can stop at the first match instead of counting them all.
MATCH (m:Movie)
WHERE NOT EXISTS { (:User)-[:RATED]->(m) }
RETURN m.title AS unrated_movie
ORDER BY unrated_movie;

// Example 13: The pattern-predicate shorthand for the same thing
MATCH (m:Movie)
WHERE NOT (:User)-[:RATED]->(m)
RETURN m.title AS unrated_movie
ORDER BY unrated_movie;

// Example 14: People with no relationships at all in either direction. The
// sample graph is fully connected, so this correctly returns nothing - run it
// against your own data to find orphans.
MATCH (p:Person)
WHERE COUNT { (p)--() } = 0
RETURN p.name AS isolated_person;

// ---------------------------------------------------------------------------
// Optional chains
// ---------------------------------------------------------------------------

// Example 15: If the first optional hop fails, everything downstream of it is
// null too - the chain does not restart.
MATCH (u:User)
OPTIONAL MATCH (u)-[:RATED]->(m:Movie)-[:IN_GENRE]->(g:Genre)
RETURN u.name AS user, count(DISTINCT g) AS genres_touched
ORDER BY genres_touched DESC, user;

// Example 16: Two independent optional hops instead of one chain
MATCH (m:Movie {title: "Something's Gotta Give"})
OPTIONAL MATCH (m)<-[:ACTED_IN]-(actor:Person)
OPTIONAL MATCH (m)-[:PRODUCED_BY]->(studio:Studio)
RETURN m.title,
       collect(DISTINCT actor.name) AS cast,
       collect(DISTINCT studio.name) AS studios,
       m.tagline AS tagline;   // null - this movie deliberately has none

// ---------------------------------------------------------------------------
// Reporting shapes
// ---------------------------------------------------------------------------

// Example 17: A left-join style report - every genre, even ones with no
// recent films.
MATCH (g:Genre)
OPTIONAL MATCH (m:Movie)-[:IN_GENRE]->(g)
WHERE m.released >= 2010
RETURN g.name AS genre,
       count(m) AS films_since_2010,
       collect(m.title) AS titles
ORDER BY films_since_2010 DESC, genre;

// Example 18: Coalesce a null into a readable default
MATCH (m:Movie)
OPTIONAL MATCH (m)<-[:DIRECTED]-(d:Person)
RETURN m.title AS movie,
       coalesce(d.name, '(unknown)') AS director,
       coalesce(m.tagline, '(no tagline)') AS tagline
ORDER BY movie
LIMIT 10;

// Example 19: Full outer style - every user and every movie they did or did
// not rate, restricted to a couple of each so the output stays readable.
MATCH (u:User) WHERE u.name IN ['alice', 'heidi']
MATCH (m:Movie) WHERE m.title IN ['The Matrix', 'Cast Away']
OPTIONAL MATCH (u)-[r:RATED]->(m)
RETURN u.name AS user, m.title AS movie, r.stars AS stars
ORDER BY user, movie;

// ---------------------------------------------------------------------------
// Performance
// ---------------------------------------------------------------------------
// OPTIONAL MATCH is implemented as a left outer join and cannot use some of
// the optimizations a plain MATCH can. When you only need to know WHETHER
// something exists, EXISTS {} is cheaper - it short-circuits on the first
// match, while OPTIONAL MATCH materializes every one.

// Example 20: Compare the plans
EXPLAIN
MATCH (m:Movie)
OPTIONAL MATCH (:User)-[r:RATED]->(m)
WITH m, count(r) AS c WHERE c = 0
RETURN m.title;

EXPLAIN
MATCH (m:Movie)
WHERE NOT EXISTS { (:User)-[:RATED]->(m) }
RETURN m.title;
