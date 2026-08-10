// CREATE
// Unconditional insertion of nodes and relationships.
//
// Writes: everything created here carries the :Demo label and is deleted at
// the end of the file. The sample graph is untouched.

// ---------------------------------------------------------------------------
// Creating nodes
// ---------------------------------------------------------------------------

// Example 1: One node, one label, no properties
CREATE (:Demo);

// Example 2: With properties, and returning what was created
CREATE (p:Demo:Scientist {name: 'Ada Lovelace', born: 1815})
RETURN p;

// Example 3: Several nodes in one statement. Commas separate patterns.
CREATE (:Demo:Scientist {name: 'Alan Turing', born: 1912}),
       (:Demo:Scientist {name: 'Grace Hopper', born: 1906}),
       (:Demo:Scientist {name: 'Edsger Dijkstra', born: 1930});

// Example 4: CREATE always creates. Run this twice and you get two nodes -
// this is the crucial difference from MERGE.
CREATE (:Demo:Scientist {name: 'Duplicate Me'});
CREATE (:Demo:Scientist {name: 'Duplicate Me'});

MATCH (p:Demo {name: 'Duplicate Me'}) RETURN count(p) AS how_many;

// Example 5: Properties from a map parameter. In cypher-shell:
//   :param props => {name: 'From Param', born: 2000}
//   CREATE (p:Demo:Scientist) SET p = $props RETURN p;
// Inline equivalent:
WITH {name: 'From Map', born: 2000} AS props
CREATE (p:Demo:Scientist)
SET p = props
RETURN p.name AS name, p.born AS born;

// Example 6: Bulk creation from a list - the standard import shape
UNWIND [
  {name: 'Barbara Liskov',  born: 1939},
  {name: 'Donald Knuth',    born: 1938},
  {name: 'Frances Allen',   born: 1932},
  {name: 'Tony Hoare',      born: 1934}
] AS row
CREATE (p:Demo:Scientist {name: row.name, born: row.born})
RETURN count(p) AS created;

// ---------------------------------------------------------------------------
// Creating relationships
// ---------------------------------------------------------------------------

// Example 7: Relationship between two nodes matched first. This is the normal
// shape: MATCH the endpoints, CREATE the relationship.
MATCH (a:Demo {name: 'Ada Lovelace'}), (b:Demo {name: 'Alan Turing'})
CREATE (a)-[r:INFLUENCED {field: 'computing'}]->(b)
RETURN a.name, type(r), b.name;

// Example 8: Nodes and relationship in a single CREATE
CREATE (a:Demo:Scientist {name: 'Claude Shannon', born: 1916})
       -[:INFLUENCED {field: 'information theory'}]->
       (b:Demo:Scientist {name: 'Information Theory', born: 1948});

// Example 9: A whole chain at once. Every node here is new.
CREATE (n1:Demo:Concept {name: 'Lambda Calculus'})
       -[:LEADS_TO]->(n2:Demo:Concept {name: 'Functional Programming'})
       -[:LEADS_TO]->(n3:Demo:Concept {name: 'Haskell'})
RETURN n1.name, n2.name, n3.name;

// Example 10: DANGER - CREATE with an unmatched endpoint creates a NEW node.
// This does not attach to the existing Ada Lovelace; it makes a second one.
CREATE (:Demo:Scientist {name: 'Ada Lovelace'})-[:WROTE]->(:Demo:Work {name: 'Note G'});

MATCH (p:Demo {name: 'Ada Lovelace'})
RETURN count(p) AS ada_nodes_now;  // 2 - this is the classic CREATE mistake

// Example 11: The correct form - MATCH what exists, CREATE only what is new
MATCH (a:Demo:Scientist {name: 'Alan Turing'})
CREATE (a)-[:WROTE]->(:Demo:Work {name: 'On Computable Numbers'})
RETURN a.name AS author;

// ---------------------------------------------------------------------------
// Multiple relationships and fan-out
// ---------------------------------------------------------------------------

// Example 12: One MATCH, many CREATEs - a row per matched combination
MATCH (a:Demo:Scientist {name: 'Grace Hopper'})
UNWIND ['COBOL', 'FLOW-MATIC', 'A-0 System'] AS langName
CREATE (a)-[:CREATED]->(:Demo:Language {name: langName})
RETURN a.name AS person, collect(langName) AS languages;

// Example 13: Connect every node in one set to every node in another. Be
// careful - this is a cartesian product and grows multiplicatively.
MATCH (p:Demo:Scientist) WHERE p.born < 1920
MATCH (c:Demo:Concept {name: 'Lambda Calculus'})
CREATE (p)-[:STUDIED]->(c)
RETURN count(*) AS relationships_created;

// ---------------------------------------------------------------------------
// What CREATE returns
// ---------------------------------------------------------------------------

// Example 14: Without RETURN, only the statistics come back (nodes created,
// properties set, and so on). With RETURN you get the new entities.
CREATE (p:Demo:Scientist {name: 'Returned Node'})
RETURN elementId(p) AS new_element_id, p.name AS name;

// Example 15: CREATE inside a WITH pipeline. Note that a CREATE cannot be
// followed directly by another MATCH without a WITH in between.
MATCH (p:Demo:Scientist {name: 'Donald Knuth'})
CREATE (b:Demo:Work {name: 'The Art of Computer Programming', volumes: 4})
WITH p, b
CREATE (p)-[:WROTE {started: 1962}]->(b)
RETURN p.name AS author, b.name AS work, b.volumes AS volumes;

// ---------------------------------------------------------------------------
// Performance notes
// ---------------------------------------------------------------------------
// - CREATE is the fastest write: no lookup, no locking of existing rows
// - For large loads, batch with UNWIND (Example 6) rather than one statement
//   per row; a round trip per node is what makes naive imports slow
// - Above roughly 10k-50k writes, split into batches with
//   `CALL { ... } IN TRANSACTIONS` (see 11-transactions) so the transaction
//   state does not exhaust the heap
// - Create constraints BEFORE a bulk load so lookups are indexed, but be aware
//   that constraint checking costs time on every write

// Example 16: The batched-load shape, in miniature
UNWIND range(1, 100) AS i
CREATE (:Demo:Batch {seq: i, label: 'item-' + toString(i)});

MATCH (b:Demo:Batch) RETURN count(b) AS batch_nodes, min(b.seq) AS lo, max(b.seq) AS hi;

// ---------------------------------------------------------------------------
// Inspect what we built
// ---------------------------------------------------------------------------
MATCH (n:Demo)
RETURN labels(n) AS labels, count(*) AS nodes
ORDER BY nodes DESC;

MATCH (:Demo)-[r]->(:Demo)
RETURN type(r) AS rel_type, count(*) AS count
ORDER BY count DESC;

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
MATCH (n:Demo) DETACH DELETE n;

MATCH (n:Demo) RETURN count(n) AS demo_nodes_remaining;
