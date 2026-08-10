// Relationships
// Direction, types, properties, and degree - the parts of the model SQL has no
// direct equivalent for.
//
// Requires: 00-setup/SampleDataset.cypher
// Writes: creates and removes :Demo nodes; the sample graph is untouched.

// ---------------------------------------------------------------------------
// Relationship syntax
// ---------------------------------------------------------------------------
//   (a)-->(b)                  any type, a to b
//   (a)<--(b)                  any type, b to a
//   (a)--(b)                   any type, either direction
//   (a)-[r]->(b)               bound to r
//   (a)-[:ACTED_IN]->(b)       a specific type
//   (a)-[:ACTED_IN|DIRECTED]->(b)   either type
//   (a)-[r:ACTED_IN {billing: 1}]->(b)   with an inline property predicate
//   (a)-[:KNOWS*1..3]->(b)     variable length - see 03-matching

// Example 1: Follow a relationship in its stored direction
MATCH (p:Person)-[:DIRECTED]->(m:Movie {title: 'The Matrix'})
RETURN p.name AS director;

// Example 2: Follow it backwards. Same relationships, read right-to-left.
MATCH (m:Movie {title: 'The Matrix'})<-[:DIRECTED]-(p:Person)
RETURN p.name AS director;

// Example 3: Bind the relationship to inspect it
MATCH (p:Person {name: 'Keanu Reeves'})-[r:ACTED_IN]->(m:Movie)
RETURN m.title AS movie, type(r) AS type, r.roles AS roles, r.billing AS billing
ORDER BY m.title;

// ---------------------------------------------------------------------------
// Direction
// ---------------------------------------------------------------------------
// Every relationship is stored with a direction. Traversing it in either
// direction costs the same, so direction is a modelling decision about
// meaning, not performance.

// Example 4: Direction matters. A Person ACTED_IN a Movie, never the reverse -
// so this returns nothing.
MATCH (p:Person)<-[:ACTED_IN]-(m:Movie)
RETURN count(*) AS wrong_direction_matches;

// Example 5: Undirected match - traverse either way. Useful when the
// relationship is genuinely symmetric, or when you do not care.
MATCH (a:User)-[:FOLLOWS]-(b:User)
WHERE a.name = 'alice'
RETURN b.name AS connected_either_way
ORDER BY b.name;

// Example 6: The directed version of the same question is smaller
MATCH (a:User {name: 'alice'})-[:FOLLOWS]->(b:User)
RETURN b.name AS alice_follows ORDER BY b.name;

MATCH (a:User {name: 'alice'})<-[:FOLLOWS]-(b:User)
RETURN b.name AS follows_alice ORDER BY b.name;

// Example 7: Mutual follows - the pattern appears twice, once each way
MATCH (a:User)-[:FOLLOWS]->(b:User)-[:FOLLOWS]->(a)
WHERE a.name < b.name          // avoid returning each pair twice
RETURN a.name AS user_a, b.name AS user_b;

// ---------------------------------------------------------------------------
// Types
// ---------------------------------------------------------------------------
// A relationship has exactly one type, fixed at creation. To "change" a type
// you delete the relationship and create a new one (see 16-data-modeling).

// Example 8: Every type in use, with counts
MATCH ()-[r]->()
RETURN type(r) AS relationship_type, count(*) AS count
ORDER BY count DESC;

// Example 9: Alternatives with |
MATCH (p:Person)-[r:DIRECTED|PRODUCED|WROTE]->(m:Movie {title: 'The Matrix'})
RETURN p.name AS person, type(r) AS contribution
ORDER BY person, contribution;

// Example 10: Any type at all. Cheap here, dangerous on a dense graph.
MATCH (m:Movie {title: 'The Matrix'})-[r]-(other)
RETURN type(r) AS type, labels(other) AS neighbour_labels, count(*) AS count
ORDER BY count DESC;

// Example 11: All the ways two specific nodes are connected. Lana Wachowski
// both directed and wrote The Matrix, so one undirected pattern between the
// same two nodes returns a row per relationship, not a single row.
MATCH (p:Person {name: 'Lana Wachowski'})-[r]-(m:Movie {title: 'The Matrix'})
RETURN type(r) AS relationship
ORDER BY relationship;

// ---------------------------------------------------------------------------
// Relationship properties
// ---------------------------------------------------------------------------
// Properties on relationships are what make a property graph more than an
// adjacency list: they qualify the connection itself.

// Example 12: Filter on a relationship property
MATCH (p:Person)-[r:ACTED_IN]->(m:Movie)
WHERE r.billing = 1
RETURN m.title AS movie, p.name AS lead_actor
ORDER BY movie;

// Example 13: Inline predicate form of the same filter
MATCH (p:Person)-[:ACTED_IN {billing: 1}]->(m:Movie {title: 'Apollo 13'})
RETURN p.name AS lead;

// Example 14: Aggregate over a relationship property
MATCH (u:User)-[r:RATED]->(m:Movie)
RETURN m.title AS movie,
       count(r) AS ratings,
       round(avg(r.stars), 2) AS avg_stars
ORDER BY avg_stars DESC, ratings DESC
LIMIT 10;

// Example 15: A relationship property holding a list
MATCH (p:Person)-[r:ACTED_IN]->(m:Movie)
WHERE size(r.roles) > 1
RETURN p.name AS actor, m.title AS movie, r.roles AS multiple_roles;

// ---------------------------------------------------------------------------
// Degree - how many relationships a node has
// ---------------------------------------------------------------------------
// Degree is stored, so COUNT {} over a simple pattern does not traverse.

// Example 16: Out-degree, in-degree, total degree
MATCH (p:Person {name: 'Keanu Reeves'})
RETURN COUNT { (p)-->() }  AS out_degree,
       COUNT { (p)<--() }  AS in_degree,
       COUNT { (p)--()  }  AS total_degree;

// Example 17: Degree restricted to a type - the usual "how many films?"
MATCH (p:Person)
RETURN p.name AS person, COUNT { (p)-[:ACTED_IN]->(:Movie) } AS films
ORDER BY films DESC, person
LIMIT 10;

// Example 18: The most connected nodes in the whole graph
MATCH (n)
WITH n, COUNT { (n)--() } AS degree
RETURN coalesce(n.name, n.title) AS node, labels(n) AS labels, degree
ORDER BY degree DESC
LIMIT 10;

// ---------------------------------------------------------------------------
// startNode, endNode, and self-relationships
// ---------------------------------------------------------------------------

// Example 19: Recover the endpoints from a bound relationship
MATCH ()-[r:RATED]->()
RETURN startNode(r).name AS user, endNode(r).title AS movie, r.stars AS stars
ORDER BY stars DESC, user
LIMIT 5;

// Example 20: A node may relate to itself. Nothing prevents it; model
// deliberately - here a scratch node that references itself.
CREATE (a:Demo {name: 'Self Referencing'})
CREATE (a)-[:MENTORS]->(a)
RETURN a.name AS node;

MATCH (a:Demo)-[r:MENTORS]->(b:Demo)
RETURN a = b AS is_a_self_loop;

// Example 21: Two nodes can have any number of relationships between them,
// including several of the same type. Neo4j does not deduplicate.
MATCH (x:Demo {name: 'Self Referencing'})
CREATE (y:Demo {name: 'Other'})
CREATE (x)-[:MENTORS {year: 2020}]->(y)
CREATE (x)-[:MENTORS {year: 2024}]->(y);

MATCH (:Demo {name: 'Self Referencing'})-[r:MENTORS]->(:Demo {name: 'Other'})
RETURN count(r) AS parallel_relationships, collect(r.year) AS years;

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
MATCH (n:Demo) DETACH DELETE n;

MATCH (n:Demo) RETURN count(n) AS demo_nodes_remaining;
