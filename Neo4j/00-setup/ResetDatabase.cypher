// Reset the tutorial database to an empty state
//
//   docker exec -i neo4j-tutorial cypher-shell -u neo4j -p tutorialpass < ResetDatabase.cypher
//
// WARNING: this deletes every node, relationship, index, and constraint in the
// `neo4j` database. It does not touch the `system` database, so users and
// roles created in chapter 14 survive.
//
// For a genuinely clean slate including users, destroy the volume instead:
//   docker compose down -v && docker compose up -d

// ---------------------------------------------------------------------------
// 1. Delete all data
// ---------------------------------------------------------------------------
// For a small graph, a single DETACH DELETE is fine. DETACH removes a node's
// relationships first - deleting a node that still has relationships is an
// error in Neo4j.
MATCH (n) DETACH DELETE n;

// For a graph too large to delete in one transaction, batch it instead. The
// inner query runs in its own transaction every 10000 rows, so the heap never
// has to hold the whole delete.
//
//   MATCH (n)
//   CALL { WITH n DETACH DELETE n } IN TRANSACTIONS OF 10000 ROWS;
//
// Or, with APOC:
//   CALL apoc.periodic.iterate(
//     'MATCH (n) RETURN n',
//     'DETACH DELETE n',
//     {batchSize: 10000}
//   );

// ---------------------------------------------------------------------------
// 2. Drop all constraints, then all indexes
// ---------------------------------------------------------------------------
// Order matters: a constraint owns its backing index, so the index cannot be
// dropped while the constraint exists.
//
// There is no "DROP ALL" in Cypher. Either drop them by name:
//
//   DROP CONSTRAINT person_name IF EXISTS;
//   DROP INDEX movie_released_idx IF EXISTS;
//
// ...or let APOC generate and run the statements for you:
CALL apoc.schema.assert({}, {}, true)
YIELD label, key, keys, unique, action
RETURN label, key, keys, unique, action;

// apoc.schema.assert({}, {}, true) means: the desired set of indexes is empty,
// the desired set of constraints is empty, and `true` says drop anything not
// in those sets. The result rows tell you what it dropped.

// ---------------------------------------------------------------------------
// 3. Confirm the database is empty
// ---------------------------------------------------------------------------
MATCH (n) RETURN count(n) AS remaining_nodes;

SHOW INDEXES YIELD name RETURN count(*) AS remaining_indexes;

SHOW CONSTRAINTS YIELD name RETURN count(*) AS remaining_constraints;
