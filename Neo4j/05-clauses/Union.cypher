// UNION and UNION ALL
// Combining the results of several queries into one result set.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// The rules
// ---------------------------------------------------------------------------
// 1. Every branch must return the SAME column names, in the same order
// 2. UNION removes duplicate rows; UNION ALL keeps them
// 3. ORDER BY / SKIP / LIMIT apply to the combined result and must come last
// 4. Column types need not match across branches, but usually should

// Example 1: Two branches, distinct results
MATCH (p:Person)-[:DIRECTED]->(:Movie)
RETURN p.name AS name, 'director' AS role
UNION
MATCH (p:Person)-[:WROTE]->(:Movie)
RETURN p.name AS name, 'writer' AS role;

// Example 2: UNION ALL keeps duplicates - a person who directed three films
// appears three times
MATCH (p:Person)-[:DIRECTED]->(:Movie)
RETURN p.name AS name, 'director' AS role
UNION ALL
MATCH (p:Person)-[:WROTE]->(:Movie)
RETURN p.name AS name, 'writer' AS role;

// Example 3: UNION deduplicates whole ROWS, not individual columns. Because
// `role` differs, someone who both directed and wrote appears twice.
MATCH (p:Person)-[:DIRECTED]->(:Movie)
RETURN DISTINCT p.name AS name, 'director' AS role
UNION
MATCH (p:Person)-[:WROTE]->(:Movie)
RETURN DISTINCT p.name AS name, 'writer' AS role;

// Example 4: Drop the differing column and UNION collapses them into one row
MATCH (p:Person)-[:DIRECTED]->(:Movie)
RETURN p.name AS name
UNION
MATCH (p:Person)-[:WROTE]->(:Movie)
RETURN p.name AS name;

// ---------------------------------------------------------------------------
// Mismatched columns are an error
// ---------------------------------------------------------------------------

// Example 5: Different column names fail. Uncomment to see the error.
// MATCH (p:Person) RETURN p.name AS name
// UNION
// MATCH (m:Movie) RETURN m.title AS title;

// Example 6: Alias both sides to the same name and it works
MATCH (p:Person) RETURN p.name AS label, 'Person' AS type
UNION
MATCH (m:Movie) RETURN m.title AS label, 'Movie' AS type
ORDER BY type, label
LIMIT 15;

// ---------------------------------------------------------------------------
// Heterogeneous searches - the main use case
// ---------------------------------------------------------------------------

// Example 7: Search across labels that share no property name
MATCH (p:Person) WHERE p.name CONTAINS 'Tom'
RETURN p.name AS result, 'Person' AS kind, elementId(p) AS id
UNION
MATCH (m:Movie) WHERE m.title CONTAINS 'Top'
RETURN m.title AS result, 'Movie' AS kind, elementId(m) AS id
UNION
MATCH (s:Studio) WHERE s.name CONTAINS 'Fox'
RETURN s.name AS result, 'Studio' AS kind, elementId(s) AS id
ORDER BY kind, result;

// Example 8: The union of two different traversal shapes
MATCH (:Person {name: 'Keanu Reeves'})-[:ACTED_IN]->(m:Movie)
RETURN m.title AS movie, 'acted in' AS connection
UNION
MATCH (:Person {name: 'Keanu Reeves'})-[:ACTED_IN]->(:Movie)<-[:ACTED_IN]-(:Person)-[:ACTED_IN]->(m:Movie)
RETURN m.title AS movie, 'co-actor also in' AS connection
ORDER BY connection, movie;

// ---------------------------------------------------------------------------
// ORDER BY, SKIP, LIMIT with UNION
// ---------------------------------------------------------------------------

// Example 9: A trailing ORDER BY applies to the whole combined result
MATCH (m:Movie) WHERE m.released < 1995 RETURN m.title AS title, m.released AS year
UNION
MATCH (m:Movie) WHERE m.released > 2010 RETURN m.title AS title, m.released AS year
ORDER BY year, title;

// Example 10: To limit each branch separately, put the LIMIT inside the branch
CALL {
  MATCH (m:Movie) WHERE m.released < 1995
  RETURN m.title AS title, m.released AS year
  ORDER BY m.revenue DESC LIMIT 3
}
RETURN title, year, 'classic' AS era
UNION
CALL {
  MATCH (m:Movie) WHERE m.released > 2010
  RETURN m.title AS title, m.released AS year
  ORDER BY m.revenue DESC LIMIT 3
}
RETURN title, year, 'modern' AS era;

// ---------------------------------------------------------------------------
// UNION with writes
// ---------------------------------------------------------------------------
// A UNION branch may write, but every branch must be of the same kind - you
// cannot mix a read-only branch with a writing one. In practice, prefer a
// CALL subquery over a writing UNION; it composes far better.

// ---------------------------------------------------------------------------
// Alternatives to UNION
// ---------------------------------------------------------------------------

// Example 11: Alternative relationship types replace many simple UNIONs
MATCH (p:Person)-[r:DIRECTED|WROTE|PRODUCED]->(m:Movie)
RETURN p.name AS name, type(r) AS role, m.title AS movie
ORDER BY name, movie, role
LIMIT 15;

// Example 12: Label expressions replace a UNION across labels
MATCH (n:Movie|Genre)
RETURN labels(n) AS labels, coalesce(n.title, n.name) AS label
ORDER BY label
LIMIT 10;

// Example 13: A CASE replaces a UNION whose branches differ only in a value
MATCH (m:Movie)
RETURN m.title,
       CASE
         WHEN m.released < 1995 THEN 'classic'
         WHEN m.released > 2010 THEN 'modern'
         ELSE 'nineties-noughties'
       END AS era
ORDER BY m.released;

// Example 14: A CALL subquery replaces a UNION when the branches need to run
// per input row - UNION cannot do that at all
UNWIND ['Keanu Reeves', 'Tom Hanks'] AS actorName
CALL (actorName) {
  MATCH (p:Person {name: actorName})-[:ACTED_IN]->(m:Movie)
  RETURN count(m) AS films
}
RETURN actorName, films;

// If your server predates Neo4j 5.23, use the older importing-WITH form:
//   CALL { WITH actorName MATCH ... RETURN count(m) AS films }

// ---------------------------------------------------------------------------
// Performance
// ---------------------------------------------------------------------------
// Each branch is planned and executed independently, then the results are
// concatenated. UNION additionally hashes every row to deduplicate, so:
//   - prefer UNION ALL when you know the branches cannot overlap
//   - prefer relationship-type alternation or a label expression when the
//     branches differ only in the type or label being matched

// Example 15: Compare the plans
EXPLAIN
MATCH (p:Person)-[:DIRECTED]->(m:Movie) RETURN p.name AS name
UNION
MATCH (p:Person)-[:WROTE]->(m:Movie) RETURN p.name AS name;

EXPLAIN
MATCH (p:Person)-[:DIRECTED|WROTE]->(m:Movie) RETURN DISTINCT p.name AS name;
