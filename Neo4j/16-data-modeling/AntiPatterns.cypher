// Modeling Anti-Patterns
// The mistakes that make a graph slow or awkward, each one demonstrated,
// measured, and then fixed.
//
// Requires: 00-setup/SampleDataset.cypher
// Writes: scratch nodes carry the :Demo label and are deleted at the end.

// ---------------------------------------------------------------------------
// Anti-pattern 1: storing a foreign key instead of a relationship
// ---------------------------------------------------------------------------
// The most common mistake in a first graph model, and the easiest to spot:
// a property whose name ends in Id and whose value is another node's key.

CREATE (:Demo:BadOrder {id: 1, customerId: 100}),
       (:Demo:BadOrder {id: 2, customerId: 100}),
       (:Demo:BadOrder {id: 3, customerId: 200});
CREATE (:Demo:BadCustomer {id: 100, name: 'Ada'}),
       (:Demo:BadCustomer {id: 200, name: 'Alan'});

// Example 1: joining on the key means scanning one label and comparing values
// - a relational join executed by a database that is bad at relational joins.
PROFILE
MATCH (o:Demo:BadOrder), (c:Demo:BadCustomer)
WHERE o.customerId = c.id
RETURN c.name AS customer, count(o) AS orders
ORDER BY customer;

// The fix: make the key an edge, then drop the property.
MATCH (o:Demo:BadOrder), (c:Demo:BadCustomer)
WHERE o.customerId = c.id
CREATE (c)-[:PLACED]->(o);

MATCH (o:Demo:BadOrder) REMOVE o.customerId;

// Example 2: the same question as a traversal. Compare the db hits.
PROFILE
MATCH (c:Demo:BadCustomer)-[:PLACED]->(o:Demo:BadOrder)
RETURN c.name AS customer, count(o) AS orders
ORDER BY customer;

// ---------------------------------------------------------------------------
// Anti-pattern 2: the dense node (supernode)
// ---------------------------------------------------------------------------
// A node with a very large degree. Every traversal that touches it has to walk
// its relationship chain, so it becomes a bottleneck for every query passing
// through - even queries that only want a handful of its neighbours.

CREATE (:Demo:Hub {name: 'Everything Category'});

MATCH (hub:Demo:Hub)
UNWIND range(1, 2000) AS i
CREATE (hub)<-[:BELONGS_TO]-(:Demo:Thing {id: i, kind: CASE WHEN i % 100 = 0 THEN 'rare' ELSE 'common' END});

MATCH (hub:Demo:Hub)
RETURN COUNT { (hub)<-[:BELONGS_TO]-() } AS degree;

// Example 3: finding the rare things means touching all 2000 relationships.
PROFILE
MATCH (hub:Demo:Hub)<-[:BELONGS_TO]-(t:Demo:Thing)
WHERE t.kind = 'rare'
RETURN count(t) AS rare_things;

// Fix A: split the relationship type. Type is part of the traversal index, so
// a typed hop skips the other chain entirely rather than filtering it.
MATCH (hub:Demo:Hub)<-[r:BELONGS_TO]-(t:Demo:Thing {kind: 'rare'})
DELETE r
CREATE (hub)<-[:BELONGS_TO_RARE]-(t);

PROFILE
MATCH (hub:Demo:Hub)<-[:BELONGS_TO_RARE]-(t:Demo:Thing)
RETURN count(t) AS rare_things;

// Fix B: anchor at the cheap end. When you cannot change the model, start at
// the indexed, low-degree side and traverse *to* the hub rather than fanning
// out from it. (Fix A already shrank this query, so the win here is small -
// on an unsplit dense node this is the difference that matters.)
CREATE INDEX demo_thing_kind IF NOT EXISTS FOR (t:Demo) ON (t.kind);

PROFILE
MATCH (t:Demo:Thing {kind: 'rare'})-[:BELONGS_TO_RARE]->(hub:Demo:Hub)
RETURN count(t) AS rare_things;

// Fix C: introduce intermediate nodes that partition the fan-out. Used for
// genuinely huge degrees - bucket by time, region, or type so no single node
// carries the whole chain.
MATCH (hub:Demo:Hub)<-[:BELONGS_TO|BELONGS_TO_RARE]-(t:Demo:Thing)
WITH hub, t, t.id % 10 AS bucket
MERGE (b:Demo:Bucket {n: bucket})
MERGE (b)-[:IN_HUB]->(hub)
CREATE (b)<-[:IN_BUCKET]-(t);

MATCH (b:Demo:Bucket)
RETURN b.n AS bucket, COUNT { (b)<-[:IN_BUCKET]-() } AS things
ORDER BY bucket
LIMIT 5;

// ---------------------------------------------------------------------------
// Anti-pattern 3: unbounded variable-length paths
// ---------------------------------------------------------------------------
// `-[*]->` on a connected graph explores an enormous number of paths. In the
// sample movie graph, actors are densely connected through films.

// Example 4: bounded. Fast and predictable.
PROFILE
MATCH (p:Person {name: 'Keanu Reeves'})-[:ACTED_IN*1..3]-(other:Person)
RETURN count(DISTINCT other) AS reachable_within_3;

// Example 5: the same query unbounded. It still terminates - Cypher never
// reuses a relationship within one path - but it does far more work for an
// answer nobody asked for. Bound the depth, always.
//   MATCH (p:Person {name: 'Keanu Reeves'})-[:ACTED_IN*]-(other:Person)
//   RETURN count(DISTINCT other);

// Example 6: when you only want the connection, not every path, ask for the
// shortest one instead of enumerating.
PROFILE
MATCH path = shortestPath(
  (a:Person {name: 'Keanu Reeves'})-[:ACTED_IN*..6]-(b:Person {name: 'Tom Hanks'})
)
RETURN [n IN nodes(path) | coalesce(n.name, n.title)] AS hops, length(path) AS degrees;

// ---------------------------------------------------------------------------
// Anti-pattern 4: duplicating symmetric relationships
// ---------------------------------------------------------------------------
// Storing both directions of a symmetric fact doubles writes and storage, and
// every query must then remember to deduplicate.

CREATE (x:Demo:Node {name: 'X'}), (y:Demo:Node {name: 'Y'})
CREATE (x)-[:FRIEND_OF]->(y)
CREATE (y)-[:FRIEND_OF]->(x);

// Example 7: the duplicate shows up as double counting.
MATCH (a:Demo:Node)-[:FRIEND_OF]-(b:Demo:Node)
RETURN count(*) AS rows_from_undirected_match;

// The fix: store one direction, match undirected.
MATCH (y:Demo:Node {name: 'Y'})-[r:FRIEND_OF]->(:Demo:Node {name: 'X'})
DELETE r;

MATCH (a:Demo:Node)-[:FRIEND_OF]-(b:Demo:Node)
RETURN count(*) AS rows_after_fix;

// ---------------------------------------------------------------------------
// Anti-pattern 5: a blob property instead of a graph
// ---------------------------------------------------------------------------
// Serializing structure into a string hides it from the query engine. You
// cannot index it, traverse it, or filter it without parsing every row.

CREATE (:Demo:Recipe {
  name: 'Bad Soup',
  ingredientsJson: '[{"name":"onion","grams":100},{"name":"stock","grams":500}]'
});

// Example 8: answering "which recipes use onion" needs a full scan plus a
// parse, and no index can help.
MATCH (r:Demo:Recipe)
WHERE r.ingredientsJson CONTAINS 'onion'
RETURN r.name AS recipe, 'string match - fragile' AS how;

// The fix: model it.
CREATE (r:Demo:Recipe {name: 'Good Soup'})
WITH r
UNWIND [{name: 'onion', grams: 100}, {name: 'stock', grams: 500}] AS ing
MERGE (i:Demo:Ingredient {name: ing.name})
CREATE (r)-[:USES {grams: ing.grams}]->(i);

MATCH (r:Demo:Recipe)-[u:USES]->(i:Demo:Ingredient {name: 'onion'})
RETURN r.name AS recipe, u.grams AS grams;

// A list of primitives *is* a fine property - roles: ['Neo'] in the sample
// graph. The line is whether the elements need identity of their own.

// ---------------------------------------------------------------------------
// Anti-pattern 6: MERGE on the full pattern
// ---------------------------------------------------------------------------
// MERGE matches or creates the *entire* pattern. If any part is missing it
// creates all of it - including duplicate end nodes.

// Example 9: the trap. Both nodes get created again because the whole pattern
// did not exist, even though 'Ada' already did.
CREATE (:Demo:Author2 {name: 'Ada'});

MERGE (a:Demo:Author2 {name: 'Ada'})-[:WROTE]->(b:Demo:Book2 {title: 'A Book'});

MATCH (a:Demo:Author2 {name: 'Ada'}) RETURN count(a) AS ada_nodes_after_merge;

// The fix: MERGE each node separately, then MERGE the relationship.
MATCH (a:Demo:Author2) DETACH DELETE a;
MATCH (b:Demo:Book2) DETACH DELETE b;

CREATE (:Demo:Author2 {name: 'Ada'});

MERGE (a:Demo:Author2 {name: 'Ada'})
MERGE (b:Demo:Book2 {title: 'A Book'})
MERGE (a)-[:WROTE]->(b);

MATCH (a:Demo:Author2 {name: 'Ada'}) RETURN count(a) AS ada_nodes_after_fix;

// And the real fix is a uniqueness constraint, which makes the mistake
// impossible rather than merely unlikely.

// ---------------------------------------------------------------------------
// Anti-pattern 7: no constraint on the business key
// ---------------------------------------------------------------------------

// Example 10: without a constraint, nothing stops duplicates - and MERGE is
// also slower, because it has no index to look the key up in.
CREATE (:Demo:Loose {email: 'dup@example.com'}),
       (:Demo:Loose {email: 'dup@example.com'});

MATCH (n:Demo:Loose {email: 'dup@example.com'}) RETURN count(n) AS duplicates;

// Every business key deserves:
//   CREATE CONSTRAINT loose_email FOR (n:Loose) REQUIRE n.email IS UNIQUE;
// which enforces uniqueness *and* creates the backing range index.

// ---------------------------------------------------------------------------
// Anti-pattern 8: over-modeling
// ---------------------------------------------------------------------------
// The opposite failure. Not every attribute deserves a node; each one adds a
// hop to every query that reads it.

// Example 11: absurd but not rare - a node per scalar attribute.
CREATE (p:Demo:Over {id: 1})
CREATE (p)-[:HAS_FIRST_NAME]->(:Demo:FirstName {value: 'Ada'})
CREATE (p)-[:HAS_LAST_NAME]->(:Demo:LastName {value: 'Lovelace'})
CREATE (p)-[:HAS_AGE]->(:Demo:Age {value: 36});

// Reading one person now costs three traversals.
MATCH (p:Demo:Over)-[:HAS_FIRST_NAME]->(f:Demo:FirstName)
MATCH (p)-[:HAS_LAST_NAME]->(l:Demo:LastName)
MATCH (p)-[:HAS_AGE]->(a:Demo:Age)
RETURN f.value AS first, l.value AS last, a.value AS age;

// The same data, modelled sanely - one node, one read.
CREATE (:Demo:Sane {firstName: 'Ada', lastName: 'Lovelace', age: 36});

MATCH (p:Demo:Sane)
RETURN p.firstName AS first, p.lastName AS last, p.age AS age;

// The test remains: will you traverse to it or group by it? 'Age' fails that
// test. 'Department' passes.

// ---------------------------------------------------------------------------
// Anti-pattern 9: unanchored queries
// ---------------------------------------------------------------------------

// Example 12: no label, no indexed property - this scans every node.
PROFILE
MATCH (n) WHERE n.name = 'Keanu Reeves' RETURN count(n) AS found;

// Example 13: anchored on a label plus a constrained property - an index seek.
PROFILE
MATCH (p:Person {name: 'Keanu Reeves'}) RETURN count(p) AS found;

// ---------------------------------------------------------------------------
// Verify
// ---------------------------------------------------------------------------
MATCH (n:Demo)
RETURN count(*) AS demo_nodes_before_cleanup;

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
DROP INDEX demo_thing_kind IF EXISTS;

MATCH (n:Demo) DETACH DELETE n;

MATCH (n:Demo) RETURN count(n) AS demo_nodes_remaining;
