// Nodes and Labels
// How nodes are written, how labels group them, and how labels drive query cost.
//
// Requires: 00-setup/SampleDataset.cypher
// Writes: creates and removes :Demo nodes; the sample graph is untouched.

// ---------------------------------------------------------------------------
// Node syntax
// ---------------------------------------------------------------------------
//   ()                          an anonymous node - matches anything
//   (n)                         bound to the variable n
//   (:Person)                   any node labelled Person
//   (p:Person)                  labelled and bound
//   (p:Person:Director)         two labels; matches nodes having BOTH
//   (p:Person {name: 'Ada'})    an inline property predicate

// Example 1: Anonymous vs bound. Both count the same nodes, but only the
// second can return anything about them.
MATCH (:Movie) RETURN count(*) AS movies;

MATCH (m:Movie) RETURN m.title AS title ORDER BY title LIMIT 5;

// Example 2: No label at all scans every node in the database. Correct, but
// the most expensive thing you can ask for - always label the anchor of a query.
MATCH (n) RETURN count(n) AS every_node_in_the_database;

// Example 3: Inline property predicate. Equivalent to a WHERE clause, and
// planned identically.
MATCH (m:Movie {title: 'The Matrix'}) RETURN m.released;

MATCH (m:Movie) WHERE m.title = 'The Matrix' RETURN m.released;

// Example 4: Several inline properties are ANDed together
MATCH (m:Movie {released: 2003, runtime: 138}) RETURN m.title;

// ---------------------------------------------------------------------------
// Labels
// ---------------------------------------------------------------------------
// A label is a grouping tag, not a class: a node may carry zero labels, one,
// or many, and two nodes with the same label need not have the same properties.

// Example 5: Nodes with no label at all
MATCH (n) WHERE size(labels(n)) = 0 RETURN count(n) AS unlabelled_nodes;

// Example 6: Multiple labels on one node. Create a scratch node to see it.
CREATE (p:Demo:Person:Director {name: 'Demo Director', born: 1970})
RETURN labels(p) AS labels;

// Example 7: Matching on multiple labels requires ALL of them to be present
MATCH (p:Demo:Director) RETURN p.name AS matched_both_labels;

MATCH (p:Demo:Producer) RETURN p.name AS matched_nothing;

// Example 8: Label expressions (Neo4j 5). Combine labels with &, |, !, and ()
MATCH (n:Demo&Director)  RETURN n.name AS conjunction;   // both labels
MATCH (n:Movie|Genre)    RETURN count(n) AS disjunction; // either label
MATCH (n:Demo&!Producer) RETURN n.name AS negation;      // Demo but not Producer
MATCH (n:Demo&(Person|Studio)) RETURN n.name AS grouped;

// Example 9: Add and remove labels with SET and REMOVE
MATCH (p:Demo {name: 'Demo Director'})
SET p:Producer
RETURN labels(p) AS after_set;

MATCH (p:Demo {name: 'Demo Director'})
REMOVE p:Producer, p:Director
RETURN labels(p) AS after_remove;

// Example 10: Test for a label in an expression rather than in a pattern
MATCH (n:Demo)
RETURN n.name AS name,
       n:Person   AS is_person,
       n:Director AS is_director;

// ---------------------------------------------------------------------------
// Why labels matter for performance
// ---------------------------------------------------------------------------
// Neo4j maintains a token lookup index per label, so `MATCH (m:Movie)` visits
// only Movie nodes. Combined with a property index it becomes a direct seek.

// Example 11: Compare the plans. The first does NodeByLabelScan, the second
// does a NodeIndexSeek because :Movie(title) is unique-constrained.
EXPLAIN MATCH (m:Movie) WHERE m.runtime > 130 RETURN m.title;

EXPLAIN MATCH (m:Movie) WHERE m.title = 'The Matrix' RETURN m.released;

// Example 12: And this is what you are trying to avoid - AllNodesScan
EXPLAIN MATCH (n) WHERE n.title = 'The Matrix' RETURN n;

// ---------------------------------------------------------------------------
// Node identity
// ---------------------------------------------------------------------------

// Example 13: elementId() is the internal identifier. It is stable within a
// database but NOT a business key - ids can be reused after deletion, and they
// differ between a database and its backup restored elsewhere. Never store one.
MATCH (m:Movie) RETURN elementId(m) AS element_id, m.title LIMIT 3;

// Example 14: id() is the pre-5.0 numeric form, deprecated in favour of
// elementId(). Shown so you recognize it in older code.
// MATCH (m:Movie) RETURN id(m) LIMIT 1;

// Example 15: Two variables bound to the same node are equal
MATCH (a:Movie {title: 'The Matrix'}), (b:Movie {title: 'The Matrix'})
RETURN a = b AS same_node, elementId(a) = elementId(b) AS same_id;

// ---------------------------------------------------------------------------
// Listing and counting labels
// ---------------------------------------------------------------------------

// Example 16: Every label in the database, whether or not it is in use
CALL db.labels() YIELD label RETURN label ORDER BY label;

// Example 17: Label counts, including nodes carrying more than one label
MATCH (n)
UNWIND labels(n) AS label
RETURN label, count(*) AS nodes
ORDER BY nodes DESC;

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
MATCH (n:Demo) DETACH DELETE n;

MATCH (n:Demo) RETURN count(n) AS demo_nodes_remaining;
