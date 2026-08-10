// The Query Planner, Hints, and Runtime
// How Neo4j decides on a plan, and the few occasions when you should override
// that decision.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// How planning works
// ---------------------------------------------------------------------------
// 1. The query text is parsed and normalized (parameters are what make two
//    executions the same query).
// 2. The cost-based planner enumerates plans, estimating each operator's
//    cardinality from sampled index statistics and store counts.
// 3. The cheapest plan is compiled and cached, keyed by the query string.
// 4. The cached plan is reused until statistics drift far enough to trigger a
//    replan, or the cache evicts it.
//
// Everything the planner does rests on its cardinality estimates. When a plan
// is bad, the estimate is usually the reason.

// Example 1: The plan header names the planner, runtime, and Cypher version
EXPLAIN MATCH (m:Movie)<-[:ACTED_IN]-(p:Person) RETURN p.name, m.title;

// Example 2: Estimates come from statistics. Refresh them after a bulk load.
CALL db.resampleOutdatedIndexes();

// Example 3: Compare estimated with actual. A divergence of orders of
// magnitude means the plan was chosen on bad information.
PROFILE
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
WHERE m.released > 2000 AND g.name = 'Sci-Fi'
RETURN m.title;

// ---------------------------------------------------------------------------
// The plan cache
// ---------------------------------------------------------------------------

// Example 4: Cache-related settings
SHOW SETTINGS YIELD name, value, description
WHERE name CONTAINS 'query_cache' OR name CONTAINS 'plan'
RETURN name, value;

// Example 5: Force a replan for one execution
CYPHER replan=force EXPLAIN MATCH (m:Movie {title: 'The Matrix'}) RETURN m.released;

// Example 6: Skip the cache entirely for this execution
CYPHER replan=skip EXPLAIN MATCH (m:Movie {title: 'The Matrix'}) RETURN m.released;

// Example 7: Clear all cached plans for the database
CALL db.clearQueryCaches() YIELD value RETURN value;

// ---------------------------------------------------------------------------
// Runtimes
// ---------------------------------------------------------------------------
//   pipelined     the default fast path; operator fusion, morsel parallelism
//   slotted       fallback for queries pipelined cannot compile
//   parallel      read-only queries across multiple cores (Neo4j 5.13+)
//   interpreted   the oldest fallback

// Example 8: Force a runtime to compare
CYPHER runtime=pipelined PROFILE
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre) RETURN g.name, count(m);

CYPHER runtime=slotted PROFILE
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre) RETURN g.name, count(m);

// Example 9: The parallel runtime, for read-only analytical queries
CYPHER runtime=parallel PROFILE
MATCH (m:Movie) RETURN count(m), avg(m.runtime);

// Do not set a runtime in application code. The default is right almost
// always; pinning it means you keep the old behaviour after an upgrade
// improves the default.

// ---------------------------------------------------------------------------
// Hints
// ---------------------------------------------------------------------------
// A hint constrains the planner. It is a last resort: it can only make the
// plan worse when the data changes, because it removes the planner's freedom
// to adapt. Reach for it only after PROFILE has proved the planner is wrong,
// and revisit it after upgrades.

CREATE INDEX hint_movie_released IF NOT EXISTS FOR (m:Movie) ON (m.released);
CREATE INDEX hint_person_born IF NOT EXISTS FOR (p:Person) ON (p.born);
CALL db.awaitIndexes(60);

// Example 10: USING INDEX - force a specific index as the starting point
EXPLAIN
MATCH (m:Movie)
USING INDEX m:Movie(released)
WHERE m.released = 1999 AND m.runtime > 120
RETURN m.title;

// Example 11: With two indexed properties, the planner picks one. A hint
// overrides that choice.
EXPLAIN
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
USING INDEX m:Movie(released)
WHERE m.released = 2003 AND g.name = 'Sci-Fi'
RETURN m.title;

// Example 12: USING INDEX SEEK forces a seek rather than an index scan
EXPLAIN
MATCH (m:Movie)
USING INDEX SEEK m:Movie(released)
WHERE m.released > 2000
RETURN m.title;

// Example 13: USING SCAN - force a label scan, occasionally right when you
// know the predicate matches nearly everything and the index adds overhead
EXPLAIN
MATCH (m:Movie)
USING SCAN m:Movie
WHERE m.released > 1900
RETURN m.title;

// Example 14: USING JOIN ON - force a hash join on a specific variable rather
// than expanding from one side. Useful when both ends are selective and the
// middle is enormous.
EXPLAIN
MATCH (p:Person)-[:ACTED_IN]->(m:Movie)<-[:DIRECTED]-(d:Person)
USING JOIN ON m
WHERE p.born > 1960 AND d.born < 1960
RETURN p.name, m.title, d.name;

// Example 15: Several hints on one query
EXPLAIN
MATCH (p:Person)-[:ACTED_IN]->(m:Movie)
USING INDEX p:Person(born)
USING INDEX m:Movie(released)
WHERE p.born > 1960 AND m.released > 2000
RETURN p.name, m.title;

// Example 16: A hint the planner cannot honour is an ERROR, not a warning.
// Uncomment to see it - there is no index on m.runtime.
// EXPLAIN MATCH (m:Movie) USING INDEX m:Movie(runtime) WHERE m.runtime = 136 RETURN m.title;

// This is actually useful in tests: a hint that fails loudly tells you an
// index was dropped.

// ---------------------------------------------------------------------------
// Eagerness
// ---------------------------------------------------------------------------
// The planner inserts Eager operators to guarantee a query does not observe
// its own writes. They buffer an entire intermediate result in memory.

// Example 17: The classic eager write pattern. The MATCH must complete before
// the CREATE begins, or the CREATE would feed itself new rows to match.
//
//   EXPLAIN MATCH (m:Movie) CREATE (:Copy {title: m.title});
//
// Read-only equivalent, showing the operator:
EXPLAIN
MATCH (m:Movie)
WITH collect(m) AS movies
UNWIND movies AS m
RETURN m.title;

// Example 18: Avoiding eagerness
//   - split the read and the write into two statements
//   - batch with CALL { ... } IN TRANSACTIONS, which bounds the buffer
//   - collect an explicit list first, so you control what is materialized

// ---------------------------------------------------------------------------
// Monitoring running queries
// ---------------------------------------------------------------------------

// Example 19: What is executing right now
SHOW TRANSACTIONS
YIELD transactionId, currentQuery, elapsedTime, status, database
RETURN transactionId, currentQuery, elapsedTime, status, database;

// Example 20: Kill a runaway query by transaction id
//   TERMINATE TRANSACTION 'neo4j-transaction-123';

// Example 21: Configure the query log to capture slow queries. These are
// server settings, so they go in docker-compose.yml:
//   NEO4J_db_logs_query_enabled: "INFO"
//   NEO4J_db_logs_query_threshold: "1s"
//   NEO4J_db_logs_query_parameter__logging__enabled: "true"
//
// Then read them:
//   docker exec neo4j-tutorial tail -f /logs/query.log
SHOW SETTINGS YIELD name, value
WHERE name STARTS WITH 'db.logs.query'
RETURN name, value;

// Example 22: Transaction timeout, so a bad query cannot run forever
SHOW SETTINGS YIELD name, value
WHERE name IN ['db.transaction.timeout', 'dbms.transaction.timeout']
RETURN name, value;

// Per-query timeout is set by the driver, not in Cypher.

// ---------------------------------------------------------------------------
// Memory
// ---------------------------------------------------------------------------

// Example 23: The two pools that matter
SHOW SETTINGS YIELD name, value
WHERE name IN [
  'server.memory.heap.initial_size',
  'server.memory.heap.max_size',
  'server.memory.pagecache.size',
  'db.memory.transaction.total.max',
  'dbms.memory.transaction.total.max'
]
RETURN name, value ORDER BY name;

// PAGE CACHE holds graph data read from disk. Ideally it holds the whole
// store; check the store size with :sysinfo in Browser.
//
// HEAP holds query execution state - buffered rows in Sort, Eager,
// aggregation, and the transaction's own changes. Queries that fail with
// "out of memory" usually need a smaller batch, not a bigger heap.

// Example 24: Ask Neo4j for a recommendation, from inside the container:
//   docker exec -it neo4j-tutorial neo4j-admin server memory-recommendation --memory=8g

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
DROP INDEX hint_movie_released IF EXISTS;
DROP INDEX hint_person_born IF EXISTS;
