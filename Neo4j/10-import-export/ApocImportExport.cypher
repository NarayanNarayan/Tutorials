// APOC Import and Export
// JSON, XML, GraphML, Cypher scripts, JDBC, and batched loading with
// apoc.periodic.iterate.
//
// Requires: APOC, with apoc.import.file.enabled and apoc.export.file.enabled
// set to true - both are configured in the tutorial's docker-compose.yml.
// Writes: creates :Apoc* nodes and files under 00-setup/import/; cleans up.

// ---------------------------------------------------------------------------
// Check the configuration
// ---------------------------------------------------------------------------

// Example 1: Confirm import/export are enabled and find the directory
SHOW SETTINGS YIELD name, value
WHERE name STARTS WITH 'apoc.' OR name = 'server.directories.import'
RETURN name, value ORDER BY name;

// Everything below reads from and writes to that import directory, which the
// container maps to Neo4j/00-setup/import on the host.

// ---------------------------------------------------------------------------
// Exporting
// ---------------------------------------------------------------------------

// Example 2: Export the whole graph to Cypher statements. The result file is a
// script that recreates the database.
CALL apoc.export.cypher.all('graph-dump.cypher', {
  format: 'cypher-shell',
  useOptimizations: {type: 'UNWIND_BATCH', unwindBatchSize: 100}
})
YIELD file, nodes, relationships, properties, time
RETURN file, nodes, relationships, properties, time;

// Formats: 'cypher-shell' (runnable by cypher-shell), 'neo4j-shell' (legacy),
// 'plain' (statements with no shell directives).

// Example 3: Export a subset defined by a query
CALL apoc.export.cypher.query(
  'MATCH (m:Movie)-[r:IN_GENRE]->(g:Genre) RETURN m, r, g',
  'movies-genres.cypher',
  {format: 'plain'}
)
YIELD file, nodes, relationships
RETURN file, nodes, relationships;

// Example 4: Export to CSV
CALL apoc.export.csv.all('graph.csv', {})
YIELD file, nodes, relationships, rows
RETURN file, nodes, relationships, rows;

// Example 5: Export a query result to CSV - the shape you want for a report
CALL apoc.export.csv.query(
  'MATCH (p:Person)-[r:ACTED_IN]->(m:Movie)
   RETURN p.name AS actor, m.title AS movie, r.billing AS billing
   ORDER BY actor, movie',
  'cast.csv',
  {}
)
YIELD file, rows
RETURN file, rows;

// Example 6: Export to JSON
CALL apoc.export.json.query(
  'MATCH (m:Movie)
   RETURN m.title AS title, m.released AS released,
          [(m)-[:IN_GENRE]->(g:Genre) | g.name] AS genres,
          [(m)<-[r:ACTED_IN]-(p:Person) | {name: p.name, billing: r.billing}] AS cast',
  'movies.json',
  {}
)
YIELD file, rows
RETURN file, rows;

// Example 7: Export to GraphML, for Gephi, yEd, or Cytoscape
CALL apoc.export.graphml.all('graph.graphml', {useTypes: true})
YIELD file, nodes, relationships
RETURN file, nodes, relationships;

// Example 8: Export without writing a file - stream the content back instead.
// Useful when the server has no writable directory.
CALL apoc.export.cypher.query(
  'MATCH (g:Genre) RETURN g',
  null,
  {stream: true, format: 'plain'}
)
YIELD cypherStatements
RETURN cypherStatements;

// ---------------------------------------------------------------------------
// Importing JSON
// ---------------------------------------------------------------------------

// Example 9: Read back the JSON we exported. apoc.load.json streams one row
// per top-level object.
CALL apoc.load.json('movies.json') YIELD value
RETURN value.title AS title, value.released AS released, value.genres AS genres
LIMIT 5;

// Example 10: Import it into nodes
CREATE CONSTRAINT apoc_movie_title IF NOT EXISTS
FOR (m:ApocMovie) REQUIRE m.title IS UNIQUE;

CALL db.awaitIndexes(60);

CALL apoc.load.json('movies.json') YIELD value
MERGE (m:ApocMovie {title: value.title})
  SET m.released = value.released
WITH m, value
UNWIND value.genres AS genreName
MERGE (g:ApocGenre {name: genreName})
MERGE (m)-[:IN_GENRE]->(g);

MATCH (m:ApocMovie) RETURN count(m) AS movies;

// Example 11: Nested arrays of objects
CALL apoc.load.json('movies.json') YIELD value
WITH value WHERE size(value.cast) > 0
MATCH (m:ApocMovie {title: value.title})
UNWIND value.cast AS member
MERGE (p:ApocPerson {name: member.name})
MERGE (p)-[r:ACTED_IN]->(m)
  SET r.billing = member.billing;

MATCH (p:ApocPerson)-[r:ACTED_IN]->(m:ApocMovie)
RETURN m.title, collect(p.name)[0..3] AS some_cast
ORDER BY m.title
LIMIT 5;

// Example 12: Load JSON from a URL, with headers and a JSON path
//   CALL apoc.load.jsonParams(
//     'https://api.example.com/v1/movies',
//     {Authorization: 'Bearer ' + $token, Accept: 'application/json'},
//     null,               // payload, for POST
//     '$.data[*]'         // JSONPath into the response
//   ) YIELD value
//   RETURN value LIMIT 5;

// Example 13: A JSON path to reach into a nested document
//   CALL apoc.load.json('file.json', '$.results[*].items[*]') YIELD value
//   RETURN value;

// ---------------------------------------------------------------------------
// Importing XML
// ---------------------------------------------------------------------------
// apoc.load.xml returns a nested map with _type, _text, and _children keys.
//
//   CALL apoc.load.xml('catalog.xml') YIELD value
//   UNWIND value._children AS item
//   WHERE item._type = 'movie'
//   RETURN item;
//
// apoc.import.graphml is the round trip for apoc.export.graphml:
//
//   CALL apoc.import.graphml('graph.graphml', {readLabels: true})
//   YIELD nodes, relationships RETURN nodes, relationships;

// ---------------------------------------------------------------------------
// Importing from a relational database over JDBC
// ---------------------------------------------------------------------------
// Requires the JDBC driver JAR in the plugins directory.
//
//   CALL apoc.load.jdbc(
//     'jdbc:postgresql://host/db?user=neo4j&password=secret',
//     'SELECT id, name, manager_id FROM employees'
//   ) YIELD row
//   MERGE (e:Employee {id: row.id})
//     SET e.name = row.name;
//
// For large tables, wrap it in apoc.periodic.iterate (below) so it batches.

// ---------------------------------------------------------------------------
// Batched loading with apoc.periodic.iterate
// ---------------------------------------------------------------------------
// The workhorse for large imports and bulk updates. The first query produces
// rows; the second runs per row, committed in batches.

// Example 14: The basic shape
CALL apoc.periodic.iterate(
  'MATCH (m:ApocMovie) RETURN m',
  'SET m.processed = true',
  {batchSize: 100, parallel: false}
)
YIELD batches, total, timeTaken, committedOperations, failedOperations, errorMessages
RETURN batches, total, timeTaken, committedOperations, failedOperations, errorMessages;

// Example 15: Load a CSV through it, so the file is read lazily and committed
// in batches
CALL apoc.periodic.iterate(
  "LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row RETURN row",
  "MERGE (m:ApocMovie {title: row.title})
     SET m.movieId = toInteger(row.movieId),
         m.released = toInteger(row.released)",
  {batchSize: 500, parallel: false}
)
YIELD batches, total, failedOperations, errorMessages
RETURN batches, total, failedOperations, errorMessages;

// Example 16: parallel: true runs batches concurrently. Only safe when the
// batches touch disjoint data - two batches writing the same node deadlock.
// MERGE on a shared node is the classic way to get this wrong.
CALL apoc.periodic.iterate(
  'MATCH (p:ApocPerson) RETURN p',
  'SET p.nameLength = size(p.name)',
  {batchSize: 100, parallel: true, concurrency: 4}
)
YIELD batches, total, failedOperations
RETURN batches, total, failedOperations;

// Example 17: retries handles transient deadlocks
CALL apoc.periodic.iterate(
  'MATCH (m:ApocMovie) RETURN m',
  'SET m.touched = datetime()',
  {batchSize: 100, parallel: false, retries: 3}
)
YIELD batches, total, failedOperations, errorMessages
RETURN batches, total, failedOperations, errorMessages;

// Example 18: Batched deletion - the safe way to empty a large label
CALL apoc.periodic.iterate(
  'MATCH (m:ApocMovie) RETURN m',
  'DETACH DELETE m',
  {batchSize: 1000}
)
YIELD batches, total
RETURN batches, total;

// Example 19: Key options
//   batchSize      rows per transaction (1000-10000 is typical)
//   parallel       run batches concurrently - only for disjoint writes
//   concurrency    thread count when parallel
//   retries        retry a failed batch this many times
//   batchMode      'BATCH' (default), 'SINGLE', or 'BATCH_SINGLE'
//   params         parameters passed to both queries
//
// ALWAYS check failedOperations and errorMessages. apoc.periodic.iterate does
// not throw on a failed batch - it reports and continues.

// ---------------------------------------------------------------------------
// Other periodic procedures
// ---------------------------------------------------------------------------

// Example 20: apoc.periodic.commit repeats a query until it affects no rows.
// The query MUST reduce its own result set each pass or it never terminates.
//
//   CALL apoc.periodic.commit(
//     'MATCH (n:Stale) WITH n LIMIT $limit DETACH DELETE n RETURN count(*)',
//     {limit: 1000}
//   ) YIELD updates, executions RETURN updates, executions;

// Example 21: apoc.periodic.submit runs a query in the background
//   CALL apoc.periodic.submit('rebuild', 'MATCH (n:Thing) SET n.x = 1');
//   CALL apoc.periodic.list() YIELD name, done, cancelled RETURN name, done, cancelled;

// ---------------------------------------------------------------------------
// Choosing an import method
// ---------------------------------------------------------------------------
//   < 100k rows          LOAD CSV, single transaction
//   100k - 10M rows      LOAD CSV + CALL { } IN TRANSACTIONS,
//                        or apoc.periodic.iterate
//   > 10M rows           neo4j-admin database import (empty database only)
//   JSON / XML / API     apoc.load.json / apoc.load.xml
//   Relational source    apoc.load.jdbc, wrapped in apoc.periodic.iterate
//   Continuous sync      the Kafka connector, or driver-side batching

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
MATCH (n) WHERE n:ApocMovie OR n:ApocGenre OR n:ApocPerson DETACH DELETE n;

DROP CONSTRAINT apoc_movie_title IF EXISTS;

// The exported files remain in Neo4j/00-setup/import/ - delete them from the
// host if you do not want them:
//   graph-dump.cypher  movies-genres.cypher  graph.csv  cast.csv
//   movies.json        graph.graphml

MATCH (n:ApocMovie) RETURN count(n) AS remaining;
