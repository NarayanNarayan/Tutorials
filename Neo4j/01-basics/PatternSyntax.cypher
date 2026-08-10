// Pattern Syntax
// Patterns are the heart of Cypher: ASCII art that describes a shape in the
// graph. This file is a systematic tour of what you can draw.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// Chaining
// ---------------------------------------------------------------------------

// Example 1: A path of two hops written as one pattern. The middle node is
// shared between both relationships.
MATCH (actor:Person)-[:ACTED_IN]->(m:Movie)-[:IN_GENRE]->(g:Genre {name: 'Sci-Fi'})
RETURN DISTINCT actor.name AS scifi_actor
ORDER BY scifi_actor;

// Example 2: The same thing as two comma-separated patterns. Equivalent - the
// shared variable m joins them.
MATCH (actor:Person)-[:ACTED_IN]->(m:Movie), (m)-[:IN_GENRE]->(g:Genre {name: 'Sci-Fi'})
RETURN DISTINCT actor.name AS scifi_actor
ORDER BY scifi_actor;

// Example 3: Patterns with no shared variable produce a cartesian product.
// Usually a mistake; Neo4j warns about it in the plan.
MATCH (p:Person {name: 'Keanu Reeves'}), (m:Movie {title: 'The Matrix'})
RETURN p.name, m.title;

// Example 4: A longer chain - actor to co-actor to their other films
MATCH (keanu:Person {name: 'Keanu Reeves'})-[:ACTED_IN]->(:Movie)
      <-[:ACTED_IN]-(coactor:Person)-[:ACTED_IN]->(other:Movie)
WHERE NOT (keanu)-[:ACTED_IN]->(other)
RETURN coactor.name AS coactor, collect(DISTINCT other.title) AS their_other_films
ORDER BY coactor;

// ---------------------------------------------------------------------------
// Anonymous nodes and relationships
// ---------------------------------------------------------------------------

// Example 5: Bind only what you need. The middle node is not returned, so it
// does not need a variable.
MATCH (p:Person)-[:ACTED_IN]->(:Movie)-[:PRODUCED_BY]->(s:Studio {name: 'Warner Bros.'})
RETURN DISTINCT p.name AS warner_actor
ORDER BY warner_actor;

// Example 6: An anonymous relationship of any type
MATCH (p:Person {name: 'Nora Ephron'})-->(m:Movie)
RETURN m.title AS connected_movie;

// ---------------------------------------------------------------------------
// Reusing variables and node uniqueness
// ---------------------------------------------------------------------------

// Example 7: Cypher guarantees RELATIONSHIP uniqueness within a single MATCH:
// the same relationship is never traversed twice in one pattern. That is why
// this does NOT return each person paired with themselves through one film.
MATCH (a:Person)-[:ACTED_IN]->(m:Movie)<-[:ACTED_IN]-(b:Person)
WHERE a.name = 'Keanu Reeves'
RETURN DISTINCT b.name AS other_actor
ORDER BY other_actor;

// Example 8: NODE uniqueness is NOT guaranteed - a and b above could be the
// same person if they had two ACTED_IN relationships to one film. Exclude the
// node explicitly when it matters.
MATCH (a:Person)-[:ACTED_IN]->(m:Movie)<-[:ACTED_IN]-(b:Person)
WHERE a.name = 'Keanu Reeves' AND a <> b
RETURN DISTINCT b.name AS definitely_someone_else
ORDER BY definitely_someone_else;

// Example 9: Referring back to an already-bound variable closes a loop in the
// pattern. Here: users who follow each other.
MATCH (a:User)-[:FOLLOWS]->(b:User)-[:FOLLOWS]->(a)
RETURN a.name, b.name;

// Example 10: A triangle - three users who all follow onward in a cycle
MATCH (a:User)-[:FOLLOWS]->(b:User)-[:FOLLOWS]->(c:User)-[:FOLLOWS]->(a)
RETURN a.name AS a, b.name AS b, c.name AS c;

// ---------------------------------------------------------------------------
// Path variables
// ---------------------------------------------------------------------------

// Example 11: Bind the whole path with `p = ...`
MATCH p = (:Person {name: 'Keanu Reeves'})-[:ACTED_IN]->(:Movie)
RETURN p LIMIT 3;

// Example 12: Take the path apart
MATCH p = (:Person {name: 'Tom Hanks'})-[:ACTED_IN]->(:Movie)-[:IN_GENRE]->(:Genre)
RETURN length(p)              AS hops,
       [n IN nodes(p) | coalesce(n.name, n.title)]         AS node_chain,
       [r IN relationships(p) | type(r)]                   AS rel_chain
LIMIT 5;

// Example 13: nodes(p) and relationships(p) return lists in path order
MATCH p = (a:User {name: 'alice'})-[:FOLLOWS]->(b:User)-[:FOLLOWS]->(c:User)
RETURN [n IN nodes(p) | n.name] AS chain, length(p) AS hops;

// ---------------------------------------------------------------------------
// Inline predicates vs WHERE
// ---------------------------------------------------------------------------

// Example 14: Inline property maps only express equality
MATCH (m:Movie {released: 1999}) RETURN m.title;

// Example 15: Anything else needs WHERE
MATCH (m:Movie) WHERE m.released >= 1999 AND m.released < 2003
RETURN m.title, m.released ORDER BY m.released, m.title;

// Example 16: A WHERE can also be attached directly inside a pattern's node
// or relationship (Neo4j 5.x), which keeps the filter next to what it filters.
MATCH (m:Movie WHERE m.released >= 2000)-[:IN_GENRE]->(g:Genre WHERE g.name = 'Drama')
RETURN m.title, m.released
ORDER BY m.released, m.title;

// ---------------------------------------------------------------------------
// Patterns as predicates
// ---------------------------------------------------------------------------

// Example 17: A pattern in WHERE tests for existence without binding anything
MATCH (p:Person)
WHERE (p)-[:DIRECTED]->(:Movie) AND (p)-[:ACTED_IN]->(:Movie)
RETURN p.name AS directed_and_acted;

// Example 18: Negated - people who directed but never acted
MATCH (p:Person)
WHERE (p)-[:DIRECTED]->(:Movie) AND NOT (p)-[:ACTED_IN]->(:Movie)
RETURN p.name AS director_only
ORDER BY p.name;

// Example 19: The explicit EXISTS form, which can hold a full subquery
MATCH (p:Person)
WHERE EXISTS { (p)-[:ACTED_IN]->(m:Movie) WHERE m.released < 1995 }
RETURN p.name AS acted_before_1995
ORDER BY p.name;

// Example 20: COUNT {} counts matches of a pattern without a separate MATCH
MATCH (p:Person)
WHERE COUNT { (p)-[:ACTED_IN]->(:Movie) } >= 4
RETURN p.name AS prolific, COUNT { (p)-[:ACTED_IN]->(:Movie) } AS films
ORDER BY films DESC, prolific;

// ---------------------------------------------------------------------------
// Pattern comprehensions
// ---------------------------------------------------------------------------

// Example 21: Collect values from a pattern inline, without an extra MATCH or
// a WITH/collect. Returns a list per row and never drops rows the way an extra
// MATCH would.
MATCH (p:Person {name: 'Keanu Reeves'})
RETURN p.name AS actor,
       [(p)-[:ACTED_IN]->(m:Movie) | m.title] AS films,
       [(p)-[:DIRECTED]->(m:Movie) | m.title] AS directed;

// Example 22: With a filter and a projection
MATCH (p:Person {name: 'Tom Hanks'})
RETURN p.name,
       [(p)-[:ACTED_IN]->(m:Movie) WHERE m.released > 1997
          | m.title + ' (' + toString(m.released) + ')'] AS later_films;

// Example 23: Compare to the MATCH version - a person with no films would
// vanish from these results, but keeps an empty list in a comprehension.
MATCH (p:Person)
WHERE p.name IN ['Keanu Reeves', 'Aaron Sorkin']
RETURN p.name, [(p)-[:ACTED_IN]->(m:Movie) | m.title] AS films;

// ---------------------------------------------------------------------------
// Quick reference
// ---------------------------------------------------------------------------
//   ()                    anonymous node
//   (n)                   bound node
//   (n:Label)             labelled
//   (n:A:B)               both labels
//   (n:A|B)               either label (label expression)
//   (n:A&!B)              A and not B
//   (n {k: v})            inline equality predicate
//   (n WHERE n.k > 1)     inline predicate expression
//   -->  <--  --          any relationship, directed or not
//   -[r]->                bound relationship
//   -[:TYPE]->            typed
//   -[:A|B]->             either type
//   -[r:TYPE {k: v}]->    typed, bound, with a predicate
//   -[:TYPE*1..3]->       variable length (03-matching)
//   -[:TYPE]->{1,3}       quantified path pattern (03-matching)
//   p = (a)-->(b)         bind the path
//   [(a)-->(b) | b.x]     pattern comprehension
//   EXISTS { ... }        pattern predicate
//   COUNT { ... }         pattern count
