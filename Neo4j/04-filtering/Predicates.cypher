// Predicate Functions
// ALL, ANY, NONE, SINGLE, and the pattern predicates that replace them when
// the thing you are testing is a shape rather than a list.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// List predicates
// ---------------------------------------------------------------------------
//   ALL(x IN list WHERE predicate)      every element satisfies it
//   ANY(x IN list WHERE predicate)      at least one does
//   NONE(x IN list WHERE predicate)     no element does
//   SINGLE(x IN list WHERE predicate)   exactly one does

// Example 1: ALL over a literal list
RETURN ALL(x IN [2, 4, 6, 8] WHERE x % 2 = 0) AS all_even,
       ALL(x IN [2, 4, 5, 8] WHERE x % 2 = 0) AS not_all_even;

// Example 2: ANY, NONE, SINGLE
RETURN ANY(x IN [1, 2, 3] WHERE x > 2)    AS any_above_two,
       NONE(x IN [1, 2, 3] WHERE x > 5)   AS none_above_five,
       SINGLE(x IN [1, 2, 3] WHERE x > 2) AS exactly_one_above_two,
       SINGLE(x IN [1, 2, 3] WHERE x > 1) AS not_exactly_one;

// Example 3: ALL over an empty list is true (vacuously); ANY is false
RETURN ALL(x IN [] WHERE x > 0) AS vacuously_true,
       ANY(x IN [] WHERE x > 0) AS nothing_matches,
       NONE(x IN [] WHERE x > 0) AS also_true;

// ---------------------------------------------------------------------------
// Over list properties
// ---------------------------------------------------------------------------

// Example 4: ANY over a list property - actors with a role containing 'Agent'
MATCH (p:Person)-[r:ACTED_IN]->(m:Movie)
WHERE ANY(role IN r.roles WHERE role CONTAINS 'Agent')
RETURN p.name, m.title, r.roles;

// Example 5: NONE - actors whose roles never include a title
MATCH (p:Person)-[r:ACTED_IN]->(m:Movie)
WHERE NONE(role IN r.roles WHERE role STARTS WITH 'Dr.' OR role STARTS WITH 'Lt.')
RETURN p.name, m.title, r.roles
ORDER BY p.name, m.title
LIMIT 10;

// Example 6: SINGLE - exactly one role in the film
MATCH (p:Person)-[r:ACTED_IN]->(m:Movie)
WHERE SINGLE(role IN r.roles WHERE true)
RETURN count(*) AS single_role_credits;

// Simpler as size(r.roles) = 1, but SINGLE generalizes to any predicate.

// ---------------------------------------------------------------------------
// Over collected lists
// ---------------------------------------------------------------------------

// Example 7: Genres where every film was profitable
MATCH (g:Genre)<-[:IN_GENRE]-(m:Movie)
WITH g, collect(m) AS films
WHERE ALL(f IN films WHERE f.revenue > f.budget)
RETURN g.name AS genre, size(films) AS films,
       [f IN films | f.title] AS titles
ORDER BY genre;

// Example 8: Users who rated everything they watched at 4 or above
MATCH (u:User)-[r:RATED]->(:Movie)
WITH u, collect(r.stars) AS allStars
WHERE ALL(s IN allStars WHERE s >= 4)
RETURN u.name AS generous_rater, allStars;

// Example 9: Actors who never appeared in a pre-1995 film
MATCH (p:Person)-[:ACTED_IN]->(m:Movie)
WITH p, collect(m.released) AS years
WHERE NONE(y IN years WHERE y < 1995)
RETURN p.name AS modern_only, years
ORDER BY p.name;

// ---------------------------------------------------------------------------
// Over path elements
// ---------------------------------------------------------------------------

// Example 10: Every relationship along a path satisfies a condition
MATCH p = (a:User {name: 'alice'})-[r:FOLLOWS*1..3]->(b:User)
WHERE ALL(f IN r WHERE f.since >= date('2023-01-01'))
RETURN [n IN nodes(p) | n.name] AS route, length(p) AS hops
ORDER BY hops, route;

// Example 11: No node on the path has a given property value
MATCH p = (a:User {name: 'alice'})-[:FOLLOWS*1..4]->(b:User)
WHERE NONE(n IN nodes(p) WHERE n.name = 'erin')
RETURN [n IN nodes(p) | n.name] AS avoids_erin, length(p) AS hops
ORDER BY hops
LIMIT 10;

// Example 12: The path visits no node twice - "simple path"
MATCH p = (a:User {name: 'alice'})-[:FOLLOWS*1..4]->(b:User)
WHERE size(nodes(p)) = size(apoc.coll.toSet(nodes(p)))
RETURN [n IN nodes(p) | n.name] AS simple_path, length(p) AS hops
ORDER BY hops
LIMIT 10;

// Example 13: Relating consecutive elements - strictly increasing dates
MATCH p = (a:User {name: 'alice'})-[r:FOLLOWS*2..4]->(b:User)
WHERE ALL(i IN range(0, size(r) - 2) WHERE r[i].since < r[i + 1].since)
RETURN [n IN nodes(p) | n.name] AS increasing_path,
       [f IN r | toString(f.since)] AS dates;

// ---------------------------------------------------------------------------
// Pattern predicates - EXISTS on a shape
// ---------------------------------------------------------------------------
// Testing for the existence of a relationship is not a list problem. Use a
// pattern predicate, which short-circuits at the first match.

// Example 14: Shorthand form - a bare pattern in WHERE
MATCH (p:Person)
WHERE (p)-[:DIRECTED]->(:Movie)
RETURN p.name AS director ORDER BY p.name;

// Example 15: Negated
MATCH (m:Movie)
WHERE NOT (m)-[:PRODUCED_BY]->(:Studio {name: 'Warner Bros.'})
RETURN m.title AS not_warner ORDER BY m.title;

// Example 16: The full EXISTS subquery form, which can hold WHERE, WITH, and
// several patterns
MATCH (p:Person)
WHERE EXISTS {
  MATCH (p)-[:ACTED_IN]->(m:Movie)-[:IN_GENRE]->(:Genre {name: 'Sci-Fi'})
  WHERE m.released >= 2000
}
RETURN p.name AS modern_scifi_actor ORDER BY p.name;

// Example 17: EXISTS with an inner aggregation
MATCH (p:Person)
WHERE EXISTS {
  MATCH (p)-[:ACTED_IN]->(m:Movie)
  WITH p, count(m) AS films
  WHERE films >= 5
}
RETURN p.name AS very_prolific ORDER BY p.name;

// Example 18: Nested EXISTS - actors who worked with someone who directed
MATCH (p:Person)
WHERE EXISTS {
  MATCH (p)-[:ACTED_IN]->(m:Movie)<-[:ACTED_IN]-(other:Person)
  WHERE EXISTS { (other)-[:DIRECTED]->(:Movie) }
}
RETURN p.name AS worked_with_a_director ORDER BY p.name;

// ---------------------------------------------------------------------------
// COUNT subqueries
// ---------------------------------------------------------------------------

// Example 19: COUNT {} - a count without a separate MATCH or aggregation
MATCH (p:Person)
WHERE COUNT { (p)-[:ACTED_IN]->(:Movie) } >= 5
RETURN p.name, COUNT { (p)-[:ACTED_IN]->(:Movie) } AS films
ORDER BY films DESC, p.name;

// Example 20: COUNT with a filtered inner pattern
MATCH (m:Movie)
WHERE COUNT { (:User)-[r:RATED]->(m) WHERE r.stars = 5 } >= 2
RETURN m.title AS at_least_two_five_star_ratings ORDER BY m.title;

// Example 21: COUNT {} = 0 as an anti-join
MATCH (p:Person)
WHERE COUNT { (p)-[:DIRECTED]->(:Movie) } = 0
  AND COUNT { (p)-[:ACTED_IN]->(:Movie) } > 0
RETURN p.name AS actor_who_never_directed ORDER BY p.name;

// ---------------------------------------------------------------------------
// EXISTS vs COUNT vs OPTIONAL MATCH
// ---------------------------------------------------------------------------
//   EXISTS { }        "is there at least one?" - stops at the first match
//   COUNT { }         "how many?" - counts them all
//   OPTIONAL MATCH    "give me them, or null" - materializes every match
//
// Reaching for COUNT when you meant EXISTS is a common and expensive mistake
// on high-degree nodes.

// Example 22: Same answer, very different work
PROFILE
MATCH (m:Movie) WHERE COUNT { (:User)-[:RATED]->(m) } > 0 RETURN count(m);

PROFILE
MATCH (m:Movie) WHERE EXISTS { (:User)-[:RATED]->(m) } RETURN count(m);

// ---------------------------------------------------------------------------
// IS NOT NULL as a property-existence test
// ---------------------------------------------------------------------------
// The exists(n.property) FUNCTION was removed in Neo4j 5. The EXISTS { }
// SUBQUERY remains and is a different thing. For "does this node have this
// property?", use IS NOT NULL.

// Example 23: The modern form
MATCH (m:Movie) WHERE m.tagline IS NOT NULL RETURN count(m) AS has_tagline;

// Example 24: Combining property existence with a pattern predicate
MATCH (p:Person)
WHERE p.born IS NOT NULL
  AND p.born < 1950
  AND EXISTS { (p)-[:ACTED_IN]->(:Movie) }
RETURN p.name, p.born ORDER BY p.born;
