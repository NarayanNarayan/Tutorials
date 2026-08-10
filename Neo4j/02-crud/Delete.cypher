// DELETE and DETACH DELETE
// Removing relationships and nodes, safely and at scale.
//
// Writes: everything here carries the :Demo label and is deleted at the end.

// ---------------------------------------------------------------------------
// Setup
// ---------------------------------------------------------------------------
CREATE (a:Demo:Team {name: 'Platform'}),
       (b:Demo:Team {name: 'Data'}),
       (c:Demo:Team {name: 'Mobile'}),
       (p1:Demo:Engineer {name: 'Ada'}),
       (p2:Demo:Engineer {name: 'Grace'}),
       (p3:Demo:Engineer {name: 'Alan'}),
       (p4:Demo:Engineer {name: 'Barbara'}),
       (p5:Demo:Engineer {name: 'Orphan'}),
       (p1)-[:MEMBER_OF {since: 2020}]->(a),
       (p2)-[:MEMBER_OF {since: 2021}]->(a),
       (p3)-[:MEMBER_OF {since: 2019}]->(b),
       (p4)-[:MEMBER_OF {since: 2022}]->(c),
       (p1)-[:MENTORS]->(p3),
       (p2)-[:MENTORS]->(p4);

MATCH (n:Demo) RETURN labels(n) AS labels, count(*) AS nodes ORDER BY nodes DESC;

// ---------------------------------------------------------------------------
// Deleting relationships
// ---------------------------------------------------------------------------

// Example 1: Delete one specific relationship. Bind it, then DELETE the
// variable - you delete the relationship, not the nodes it connects.
MATCH (:Demo:Engineer {name: 'Ada'})-[r:MENTORS]->(:Demo:Engineer {name: 'Alan'})
DELETE r;

MATCH ()-[r:MENTORS]->() RETURN count(r) AS mentors_remaining;

// Example 2: Delete every relationship of a type
MATCH (:Demo)-[r:MENTORS]->(:Demo)
DELETE r
RETURN count(*) AS deleted;

// Example 3: Deleting a relationship leaves both endpoints in place
MATCH (e:Demo:Engineer)
RETURN count(e) AS engineers_still_here;

// ---------------------------------------------------------------------------
// Deleting nodes
// ---------------------------------------------------------------------------

// Example 4: A node with no relationships deletes cleanly
MATCH (e:Demo:Engineer {name: 'Orphan'})
DELETE e
RETURN 'deleted' AS result;

// Example 5: A node that still has relationships CANNOT be deleted. Uncomment
// to see: "Cannot delete node<...>, because it still has relationships."
// Neo4j refuses rather than leaving a dangling relationship behind.
//
// MATCH (t:Demo:Team {name: 'Platform'}) DELETE t;

// Example 6: DETACH DELETE removes the node's relationships first, then the
// node. This is what you almost always want.
MATCH (t:Demo:Team {name: 'Mobile'})
DETACH DELETE t;

MATCH (t:Demo:Team) RETURN t.name AS remaining_teams ORDER BY t.name;

// Example 7: Barbara's MEMBER_OF relationship went with the team, but Barbara
// herself is untouched - DETACH DELETE only deletes the node you named.
MATCH (e:Demo:Engineer {name: 'Barbara'})
RETURN e.name AS still_here, COUNT { (e)--() } AS degree;

// Example 8: Delete a node and its relationships explicitly, if you want the
// relationship count reflected in the query statistics separately.
MATCH (t:Demo:Team {name: 'Data'})<-[r:MEMBER_OF]-(e:Demo:Engineer)
DELETE r;

MATCH (t:Demo:Team {name: 'Data'})
DELETE t;

// ---------------------------------------------------------------------------
// Deleting many nodes
// ---------------------------------------------------------------------------

// Example 9: Delete everything matching a label
MATCH (e:Demo:Engineer)
DETACH DELETE e
RETURN count(*) AS engineers_deleted;

// Example 10: Delete the entire database contents. Fine for a tutorial-sized
// graph; on a real one it will exhaust the heap.
// MATCH (n) DETACH DELETE n;

// Example 11: The safe version for large graphs - batch it, so each 10000
// nodes commit in their own transaction.
// MATCH (n)
// CALL { WITH n DETACH DELETE n } IN TRANSACTIONS OF 10000 ROWS;

// Example 12: The APOC equivalent, which reports progress and handles retries
// CALL apoc.periodic.iterate(
//   'MATCH (n) RETURN n',
//   'DETACH DELETE n',
//   {batchSize: 10000, parallel: false}
// ) YIELD batches, total, errorMessages
// RETURN batches, total, errorMessages;

// ---------------------------------------------------------------------------
// Conditional and targeted deletion
// ---------------------------------------------------------------------------

// Rebuild a little data to work with
CREATE (t:Demo:Project {name: 'Apollo',  status: 'archived', updated: date('2019-01-01')}),
       (u:Demo:Project {name: 'Gemini',  status: 'active',   updated: date('2024-05-01')}),
       (v:Demo:Project {name: 'Mercury', status: 'archived', updated: date('2018-06-01')}),
       (w:Demo:Task {name: 'Task A'}), (x:Demo:Task {name: 'Task B'}),
       (y:Demo:Task {name: 'Task C - unassigned'}),
       (w)-[:BELONGS_TO]->(t), (x)-[:BELONGS_TO]->(u);

// Example 13: Delete by predicate
MATCH (p:Demo:Project)
WHERE p.status = 'archived' AND p.updated < date('2019-01-01')
DETACH DELETE p
RETURN count(*) AS deleted;

// Example 14: Delete orphans - nodes with no relationships at all
MATCH (n:Demo)
WHERE COUNT { (n)--() } = 0
DELETE n
RETURN count(*) AS orphans_deleted;

// Example 15: Cascade - delete a project and everything that belongs to it
MATCH (p:Demo:Project {name: 'Apollo'})
OPTIONAL MATCH (t:Demo:Task)-[:BELONGS_TO]->(p)
DETACH DELETE t, p
RETURN 'cascade complete' AS result;

// Note the OPTIONAL MATCH: with a plain MATCH, a project with zero tasks would
// produce no rows and the project itself would survive.

// ---------------------------------------------------------------------------
// Gotchas
// ---------------------------------------------------------------------------

// Example 16: Deleting the same node twice in one query is fine - Cypher
// tolerates it rather than erroring.
CREATE (n:Demo:Twice {name: 'x'});

MATCH (a:Demo:Twice), (b:Demo:Twice)
DELETE a, b
RETURN 'no error' AS result;

// Example 17: You cannot read a deleted node's properties afterwards.
// Capture what you need BEFORE the DELETE.
CREATE (n:Demo:Doomed {name: 'read me first', value: 42});

MATCH (n:Demo:Doomed)
WITH n, n.name AS savedName, n.value AS savedValue
DETACH DELETE n
RETURN savedName, savedValue;

// Example 18: DELETE inside a pipeline still needs its inputs. This works
// because WITH materializes the count before the delete happens.
CREATE (:Demo:Batch {seq: 1}), (:Demo:Batch {seq: 2}), (:Demo:Batch {seq: 3});

MATCH (b:Demo:Batch)
WITH collect(b) AS batch, count(b) AS howMany
FOREACH (n IN batch | DETACH DELETE n)
RETURN howMany AS deleted;

// ---------------------------------------------------------------------------
// Deleting schema
// ---------------------------------------------------------------------------
// Indexes and constraints are dropped by name, not by pattern:
//
//   DROP CONSTRAINT person_name IF EXISTS;
//   DROP INDEX movie_released_idx IF EXISTS;
//
// SHOW CONSTRAINTS / SHOW INDEXES list the names. See 08-indexes-constraints.

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
MATCH (n:Demo) DETACH DELETE n;

MATCH (n:Demo) RETURN count(n) AS demo_nodes_remaining;
