// Refactoring a Graph Model
// Changing the shape of a live graph: extracting properties into nodes,
// collapsing nodes back into properties, renaming labels and types, inverting
// direction, deduplicating, and doing all of it at scale without a maintenance
// window.
//
// Requires: APOC. Verify with: RETURN apoc.version();
// Writes: scratch nodes carry the :Demo label and are deleted at the end.
//
// The first model is always wrong somewhere. That is fine - a graph has no
// table DDL, so refactoring is a query, not a migration script.

RETURN apoc.version() AS apoc_version;

// ---------------------------------------------------------------------------
// Refactor 1: extract a property into a node
// ---------------------------------------------------------------------------
// The most common refactor by far. A property becomes something you want to
// traverse to, share, or attach data to.

CREATE (:Demo:Employee {name: 'Ana',   department: 'Engineering', city: 'Berlin'}),
       (:Demo:Employee {name: 'Ben',   department: 'Engineering', city: 'Berlin'}),
       (:Demo:Employee {name: 'Cleo',  department: 'Sales',       city: 'Lisbon'}),
       (:Demo:Employee {name: 'Dara',  department: 'Sales',       city: 'Berlin'}),
       (:Demo:Employee {name: 'Eli',   department: 'Finance',     city: 'Lisbon'});

// Example 1: the manual version - MERGE the new node, connect, drop the
// property. MERGE is what deduplicates: three Engineering employees produce
// one :Department node.
MATCH (e:Demo:Employee)
MERGE (d:Demo:Department {name: e.department})
CREATE (e)-[:IN_DEPARTMENT]->(d);

MATCH (e:Demo:Employee) REMOVE e.department;

MATCH (d:Demo:Department)<-[:IN_DEPARTMENT]-(e:Demo:Employee)
RETURN d.name AS department, collect(e.name) AS employees
ORDER BY department;

// Example 2: the same refactor with apoc.refactor.categorize, which does
// MERGE + connect + remove in one pass. It *requires* a uniqueness constraint
// on the target key, and it commits in batches.
CREATE CONSTRAINT demo_city_name IF NOT EXISTS
FOR (c:DemoCity) REQUIRE c.name IS UNIQUE;

CALL apoc.refactor.categorize('city', 'LIVES_IN', true, 'DemoCity', 'name', [], 1);

MATCH (c:DemoCity)<-[:LIVES_IN]-(e:Demo:Employee)
RETURN c.name AS city, collect(e.name) AS employees
ORDER BY city;

// The property is gone from the source nodes.
MATCH (e:Demo:Employee)
RETURN e.name AS name, e.city AS city_property_now
ORDER BY name
LIMIT 3;

// ---------------------------------------------------------------------------
// Refactor 2: extract a relationship into a node (reification)
// ---------------------------------------------------------------------------
// When a relationship grows properties that other things need to reference.
// apoc.refactor.extractNode replaces each relationship with a node plus two
// relationships, copying the relationship's properties onto the new node.

CREATE (a:Demo:Author {name: 'Wren'})
CREATE (b:Demo:Book {title: 'Graphs All The Way Down'})
CREATE (a)-[:WROTE {year: 2023, royaltyPct: 12.5}]->(b);

// Example 3: -[:WROTE {year}]-> becomes (:Authorship {year})
//
// Mind the argument order - it is named from the *new node's* point of view,
// which is the reverse of how people usually read it:
//   extractNode(rels, labels, outType, inType)
//     outType -> the relationship FROM the new node TO the original end node
//     inType  -> the relationship FROM the original start node TO the new node
// So this call produces:
//   (author)-[:HAS_AUTHORSHIP]->(authorship)-[:OF_BOOK]->(book)
MATCH (:Demo:Author)-[r:WROTE]->(:Demo:Book)
CALL apoc.refactor.extractNode(r, ['Demo', 'Authorship'], 'OF_BOOK', 'HAS_AUTHORSHIP')
YIELD input, output
RETURN input AS old_rel_id, labels(output) AS new_labels, properties(output) AS carried_over;

MATCH (a:Demo:Author)-[:HAS_AUTHORSHIP]->(x:Demo:Authorship)-[:OF_BOOK]->(b:Demo:Book)
RETURN a.name AS author, x.year AS year, x.royaltyPct AS royalty, b.title AS book;

// Now the reified node can carry further connections.
MATCH (x:Demo:Authorship)
CREATE (x)-[:PAID_TO]->(:Demo:Account {iban: 'DE00 1234'});

// ---------------------------------------------------------------------------
// Refactor 3: collapse a node back into a relationship
// ---------------------------------------------------------------------------
// The inverse. Use it when reification turned out to be overkill - the extra
// hop costs more than the flexibility is worth.

// Example 4: collapse the Authorship node back into a relationship. Its
// properties move onto the new relationship. Remove the extra connection
// first, since collapsing expects exactly one in and one out.
MATCH (x:Demo:Authorship)-[p:PAID_TO]->(acct:Demo:Account)
DELETE p, acct;

MATCH (x:Demo:Authorship)
CALL apoc.refactor.collapseNode(x, 'WROTE')
YIELD output
RETURN type(output) AS rel_type, properties(output) AS properties;

MATCH (a:Demo:Author)-[r:WROTE]->(b:Demo:Book)
RETURN a.name AS author, r.year AS year, r.royaltyPct AS royalty, b.title AS book;

// ---------------------------------------------------------------------------
// Refactor 4: renaming
// ---------------------------------------------------------------------------
// There is no ALTER TABLE RENAME. APOC does these in batches.

CREATE (:Demo:Staff {fullName: 'Old Model Person'})-[:EMPLOYED_BY]->(:Demo:Firm {name: 'Legacy Ltd'});

// Example 5: rename a label across every node that has it.
CALL apoc.refactor.rename.label('Staff', 'Personnel')
YIELD committedOperations
RETURN committedOperations AS nodes_relabelled;

MATCH (n:Demo:Personnel) RETURN labels(n) AS labels, n.fullName AS name;

// Example 6: rename a relationship type.
CALL apoc.refactor.rename.type('EMPLOYED_BY', 'WORKS_FOR')
YIELD committedOperations
RETURN committedOperations AS relationships_retyped;

MATCH (:Demo:Personnel)-[r]->(:Demo:Firm) RETURN type(r) AS new_type;

// Example 7: rename a property.
CALL apoc.refactor.rename.nodeProperty('fullName', 'name')
YIELD committedOperations
RETURN committedOperations AS properties_renamed;

MATCH (n:Demo:Personnel) RETURN n.name AS name, n.fullName AS old_property;

// Restrict any of these to a subset by passing a node/relationship list as the
// third argument:
//   MATCH (n:Staff) WHERE n.region = 'EU' WITH collect(n) AS ns
//   CALL apoc.refactor.rename.label('Staff', 'EuPersonnel', ns) ...

// ---------------------------------------------------------------------------
// Refactor 5: direction and endpoints
// ---------------------------------------------------------------------------

CREATE (m:Demo:Manager {name: 'Nadia'})
CREATE (r1:Demo:Report {name: 'Omar'})
CREATE (r2:Demo:Report {name: 'Petra'})
CREATE (m)-[:REPORTS_TO]->(r1);

// Example 8: that relationship points the wrong way. Invert it in place -
// properties and identity are preserved.
MATCH (:Demo:Manager)-[r:REPORTS_TO]->(:Demo:Report)
CALL apoc.refactor.invert(r) YIELD output
RETURN startNode(output).name AS from, endNode(output).name AS to;

// Example 9: repoint an endpoint - the relationship should have ended at
// Petra all along.
MATCH (:Demo:Report {name: 'Omar'})-[r:REPORTS_TO]->(:Demo:Manager)
MATCH (petra:Demo:Report {name: 'Petra'})
CALL apoc.refactor.from(r, petra) YIELD output
RETURN startNode(output).name AS from, endNode(output).name AS to;

// apoc.refactor.to(rel, node) changes the *end* node the same way.

// Example 10: change one relationship's type without touching the rest.
MATCH (:Demo:Report)-[r:REPORTS_TO]->(:Demo:Manager)
CALL apoc.refactor.setType(r, 'MANAGED_BY') YIELD output
RETURN type(output) AS new_type;

// ---------------------------------------------------------------------------
// Refactor 6: deduplication
// ---------------------------------------------------------------------------
// Imports without a constraint produce duplicates. Merging them keeps one
// node and moves every relationship onto it.

CREATE (:Demo:Brand {name: 'Acme', founded: 1950}),
       (:Demo:Brand {name: 'Acme', country: 'USA'}),
       (:Demo:Brand {name: 'Acme', founded: 1950, ticker: 'ACM'});

CREATE (p:Demo:Item {sku: 'X1'})
WITH p
MATCH (b:Demo:Brand {name: 'Acme'})
CREATE (p)-[:MADE_BY]->(b);

MATCH (b:Demo:Brand {name: 'Acme'}) RETURN count(b) AS duplicates_before;

// Example 11: merge them. `properties: 'combine'` keeps every distinct value,
// turning conflicting scalars into lists; 'discard' and 'overwrite' are the
// alternatives. mergeRels folds duplicate relationships together too.
MATCH (b:Demo:Brand {name: 'Acme'})
WITH collect(b) AS brands
CALL apoc.refactor.mergeNodes(brands, {properties: 'combine', mergeRels: true})
YIELD node
RETURN properties(node) AS merged_properties;

MATCH (b:Demo:Brand {name: 'Acme'})
RETURN count(b) AS duplicates_after,
       COUNT { (:Demo:Item)-[:MADE_BY]->(b) } AS incoming_relationships;

// Example 12: prevent the recurrence. The constraint is the actual fix - the
// merge only cleans up what already happened.
//   CREATE CONSTRAINT brand_name FOR (b:Brand) REQUIRE b.name IS UNIQUE;

// ---------------------------------------------------------------------------
// Refactoring at scale
// ---------------------------------------------------------------------------
// Every refactor above ran in one transaction. On a real graph that will
// exhaust memory. Batch it.

CREATE (:Demo:Legacy {id: 1, status: 'a'}), (:Demo:Legacy {id: 2, status: 'b'}),
       (:Demo:Legacy {id: 3, status: 'a'}), (:Demo:Legacy {id: 4, status: 'c'}),
       (:Demo:Legacy {id: 5, status: 'b'});

// Example 13: apoc.periodic.iterate - the outer query streams, the inner one
// runs in batches, each its own transaction.
CALL apoc.periodic.iterate(
  'MATCH (n:Demo:Legacy) RETURN n',
  'MERGE (s:Demo:Status {code: n.status}) CREATE (n)-[:HAS_STATUS]->(s) REMOVE n.status',
  {batchSize: 2, parallel: false}
)
YIELD batches, total, committedOperations, failedOperations, errorMessages
RETURN batches, total, committedOperations, failedOperations, errorMessages;

MATCH (s:Demo:Status)<-[:HAS_STATUS]-(n:Demo:Legacy)
RETURN s.code AS status, collect(n.id) AS ids
ORDER BY status;

// parallel: true is much faster but only safe when batches cannot touch the
// same nodes. A MERGE on a shared node (like :Status above) is exactly the
// case where parallel causes deadlocks - leave it false.

// Example 14: CALL IN TRANSACTIONS, the built-in equivalent (no APOC needed).
// Note it cannot run inside an explicit transaction - cypher-shell handles
// this because each statement here is auto-committed.
MATCH (n:Demo:Legacy)
CALL {
  WITH n
  SET n.migrated = true
} IN TRANSACTIONS OF 2 ROWS;

MATCH (n:Demo:Legacy) RETURN count(n) AS migrated_nodes, n.migrated AS flag;

// ---------------------------------------------------------------------------
// A safe refactoring procedure
// ---------------------------------------------------------------------------
//  1. Back it up first (chapter 14) - refactors are not reversible
//  2. Count what you expect to change, before you change it
//  3. Write the new structure alongside the old one; do not delete yet
//  4. Verify the new structure answers the queries correctly
//  5. Migrate the application to the new shape
//  6. Only then drop the old properties or relationships
//  7. Add the constraint that stops the problem recurring
//
// Steps 3-6 mean both shapes exist at once for a while. That is the point:
// it makes the refactor reversible right up until step 6.

// Example 15: step 2, the pre-flight count.
MATCH (e:Demo:Employee)
RETURN count(e) AS nodes_affected,
       count(e.department) AS still_have_old_property;

// ---------------------------------------------------------------------------
// Verify
// ---------------------------------------------------------------------------
MATCH (n:Demo)
RETURN labels(n) AS labels, count(*) AS nodes
ORDER BY nodes DESC;

// ---------------------------------------------------------------------------
// Clean up - DemoCity nodes were created by categorize without the :Demo label
// ---------------------------------------------------------------------------
MATCH (n:Demo) DETACH DELETE n;
MATCH (c:DemoCity) DETACH DELETE c;

DROP CONSTRAINT demo_city_name IF EXISTS;

MATCH (n:Demo) RETURN count(n) AS demo_nodes_remaining;
MATCH (c:DemoCity) RETURN count(c) AS demo_city_nodes_remaining;
