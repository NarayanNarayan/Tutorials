// The Property Graph Model
// Your first look at how Neo4j stores data and how that differs from tables.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only: this file does not modify the graph.

// ---------------------------------------------------------------------------
// The four building blocks
// ---------------------------------------------------------------------------
//   NODE          an entity                      (p:Person {name: 'Keanu Reeves'})
//   LABEL         a node's type; zero or more    :Person, :Movie, :Person:Director
//   RELATIONSHIP  a typed, directed connection   -[:ACTED_IN {roles: ['Neo']}]->
//   PROPERTY      a key/value pair on either     name: 'Keanu Reeves'
//
// Relationships always have exactly one type, exactly one direction, and
// exactly two endpoints. There are no dangling relationships: you cannot
// delete a node that still has one.

// Example 1: Look at a single node
MATCH (p:Person {name: 'Keanu Reeves'})
RETURN p;

// Example 2: The same node, decomposed into its parts
MATCH (p:Person {name: 'Keanu Reeves'})
RETURN elementId(p) AS internal_id,
       labels(p)    AS labels,
       properties(p) AS properties,
       keys(p)      AS property_keys;

// Example 3: A relationship and both of its endpoints
MATCH (p:Person {name: 'Keanu Reeves'})-[r:ACTED_IN]->(m:Movie {title: 'The Matrix'})
RETURN p.name        AS from_node,
       type(r)       AS relationship_type,
       properties(r) AS relationship_properties,
       m.title       AS to_node;

// ---------------------------------------------------------------------------
// Why a graph instead of tables
// ---------------------------------------------------------------------------
// In SQL, "which actors worked with Keanu Reeves?" is a self-join through a
// junction table. In Cypher it is the shape of the question, drawn:

// Example 4: Co-actors - one pattern, no joins
MATCH (keanu:Person {name: 'Keanu Reeves'})-[:ACTED_IN]->(m:Movie)<-[:ACTED_IN]-(coactor:Person)
RETURN coactor.name AS coactor, collect(m.title) AS shared_movies
ORDER BY size(shared_movies) DESC, coactor;

// Example 5: The part SQL struggles with - variable-depth traversal.
// "How is Keanu connected to Tom Hanks through shared films?" The number of
// hops is not known in advance, so a SQL query would need a recursive CTE.
MATCH path = shortestPath(
  (keanu:Person {name: 'Keanu Reeves'})-[:ACTED_IN*..8]-(hanks:Person {name: 'Tom Hanks'})
)
RETURN [n IN nodes(path) | coalesce(n.name, n.title)] AS hops,
       length(path) AS relationships_traversed;

// ---------------------------------------------------------------------------
// Reading the schema
// ---------------------------------------------------------------------------

// Example 6: What labels exist?
CALL db.labels() YIELD label
RETURN label ORDER BY label;

// Example 7: What relationship types exist?
CALL db.relationshipTypes() YIELD relationshipType
RETURN relationshipType ORDER BY relationshipType;

// Example 8: What property keys exist anywhere in the store?
CALL db.propertyKeys() YIELD propertyKey
RETURN propertyKey ORDER BY propertyKey;

// Example 9: The inferred schema - which labels connect to which, by what type.
// This is sampled metadata, not a declared schema: Neo4j is schema-optional.
CALL db.schema.visualization();

// Example 10: A tabular version of the same idea - actual counts per pattern
MATCH (a)-[r]->(b)
RETURN labels(a) AS from_labels, type(r) AS rel_type, labels(b) AS to_labels,
       count(*) AS count
ORDER BY count DESC;

// ---------------------------------------------------------------------------
// Counting things
// ---------------------------------------------------------------------------

// Example 11: Total nodes and relationships
MATCH (n) RETURN count(n) AS total_nodes;

MATCH ()-[r]->() RETURN count(r) AS total_relationships;

// Example 12: Nodes per label. Note a node with two labels is counted twice
// here, because labels(n) returns a list and we group by the whole list.
MATCH (n)
RETURN labels(n) AS labels, count(*) AS count
ORDER BY count DESC;

// Example 13: Counting a single label is answered from store statistics
// rather than by scanning - this is O(1) no matter how large the label is.
MATCH (m:Movie) RETURN count(m) AS movies;

// ---------------------------------------------------------------------------
// Anatomy of a Cypher query
// ---------------------------------------------------------------------------
// Clauses execute top to bottom, each one feeding rows to the next:
//
//   MATCH   (m:Movie)-[:IN_GENRE]->(g:Genre)   find the pattern
//   WHERE   m.released >= 2000                 filter the rows
//   WITH    g, count(m) AS films               aggregate and pipe onward
//   WHERE   films >= 2                         filter the aggregate
//   RETURN  g.name, films                      project the result
//   ORDER BY films DESC                        sort
//   LIMIT   5                                  truncate

// Example 14: That query, run
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
WHERE m.released >= 2000
WITH g, count(m) AS films
WHERE films >= 2
RETURN g.name AS genre, films
ORDER BY films DESC, genre
LIMIT 5;

// ---------------------------------------------------------------------------
// Case sensitivity and style
// ---------------------------------------------------------------------------
// - Clause keywords (MATCH, RETURN) are case-insensitive; UPPERCASE by convention
// - Labels are case-sensitive:            :Movie is not :movie
// - Relationship types are case-sensitive: :ACTED_IN is not :acted_in
// - Property keys are case-sensitive:      m.title is not m.Title
//
// Conventions used throughout this tutorial and by the Neo4j community:
//   Labels           UpperCamelCase       :Person, :MovieTheatre
//   Relationships    UPPER_SNAKE_CASE     :ACTED_IN, :PRODUCED_BY
//   Properties       lowerCamelCase       name, releasedYear
//   Variables        short and lowercase  p, m, coactor

// Example 15: A property key that does not exist returns null, not an error.
// This is the single most common source of silently-empty results.
MATCH (m:Movie {title: 'The Matrix'})
RETURN m.title AS correct, m.Title AS wrong_case, m.nonexistent AS missing;
