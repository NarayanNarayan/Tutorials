// EXPLAIN and PROFILE
// Reading query plans: what the operators mean, which numbers matter, and how
// to tell a good plan from a bad one.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// EXPLAIN vs PROFILE
// ---------------------------------------------------------------------------
//   EXPLAIN   plans the query, does NOT run it. Shows estimated rows.
//             Safe on anything, including writes.
//   PROFILE   runs the query and reports ACTUAL rows and db hits per operator.
//             Slower, and a write query with PROFILE really does write.
//
// Use EXPLAIN to sanity-check a plan; use PROFILE to find where the time went.

// Example 1: EXPLAIN - estimates only
EXPLAIN MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(p:Person) RETURN p.name;

// Example 2: PROFILE - the same query, with real numbers
PROFILE MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(p:Person) RETURN p.name;

// ---------------------------------------------------------------------------
// Reading a plan
// ---------------------------------------------------------------------------
// Plans read BOTTOM-UP: the deepest operator runs first and feeds its parent.
// Each operator reports:
//
//   estimated rows  what the planner predicted from index statistics
//   rows            what actually came out (PROFILE only)
//   db hits         storage accesses - the closest thing to a cost unit
//   memory          bytes held, for operators that buffer (Sort, Eager, ...)
//
// Two numbers to watch:
//   1. db hits. This is the work done. Reduce it and the query gets faster.
//   2. estimated vs actual rows. A large divergence means the planner is
//      working from bad statistics and may have chosen a bad plan.

// Example 3: A well-estimated plan - estimate and actual should be close
PROFILE MATCH (m:Movie) WHERE m.released = 1999 RETURN m.title;

// Example 4: A plan where the estimate is poor. The planner has no statistics
// about how the two predicates correlate.
PROFILE
MATCH (m:Movie)
WHERE m.released = 2003 AND m.runtime > 130 AND m.revenue > 400000000
RETURN m.title;

// ---------------------------------------------------------------------------
// The operators that matter
// ---------------------------------------------------------------------------

// --- Starting points, best to worst -----------------------------------------

// Example 5: NodeIndexSeek - the best case. A direct jump via an index.
EXPLAIN MATCH (m:Movie {title: 'The Matrix'}) RETURN m;

// Example 6: NodeIndexSeekByRange - almost as good
CREATE INDEX perf_movie_released IF NOT EXISTS FOR (m:Movie) ON (m.released);
CALL db.awaitIndexes(60);

EXPLAIN MATCH (m:Movie) WHERE m.released > 2000 RETURN m.title;

// Example 7: NodeIndexScan - reads the whole index. Better than a label scan
// because the index is narrower than the node store.
EXPLAIN MATCH (m:Movie) WHERE m.released IS NOT NULL RETURN m.title;

// Example 8: NodeByLabelScan - visits every node of the label. Fine on small
// labels, fatal on large ones.
EXPLAIN MATCH (m:Movie) WHERE m.runtime > 130 RETURN m.title;

// Example 9: AllNodesScan - visits EVERY node in the database. Almost always
// a bug. Add a label.
EXPLAIN MATCH (n) WHERE n.title = 'The Matrix' RETURN n;

// --- Expansion ---------------------------------------------------------------

// Example 10: Expand(All) - follow relationships from bound nodes. This is the
// cheap operation Neo4j is built around.
EXPLAIN MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(p:Person) RETURN p.name;

// Example 11: Expand(Into) - both ends already bound, so it checks for a
// connecting relationship rather than expanding. Cheaper when both sides are
// small.
EXPLAIN
MATCH (p:Person {name: 'Keanu Reeves'}), (m:Movie {title: 'The Matrix'})
MATCH (p)-[:ACTED_IN]->(m)
RETURN p.name;

// Example 12: VarLengthExpand(All) - variable-length traversal. Watch its row
// count; it grows exponentially with depth.
PROFILE MATCH (a:User {name: 'alice'})-[:FOLLOWS*1..3]->(b:User) RETURN count(*);

// --- Joins and products ------------------------------------------------------

// Example 13: CartesianProduct - two patterns with nothing in common. Neo4j
// warns about this in the notifications.
EXPLAIN MATCH (p:Person), (m:Movie) RETURN p.name, m.title;

// Example 14: NodeHashJoin - the planner joins two sides on a shared node.
// Reasonable, but often a sign that a different anchor would be better.
EXPLAIN
MATCH (p:Person)-[:ACTED_IN]->(m:Movie)<-[:DIRECTED]-(d:Person)
RETURN p.name, d.name;

// --- Buffering ---------------------------------------------------------------

// Example 15: Eager - the planner must fully materialize one stage before the
// next, to avoid a read seeing its own writes. Common in write queries and a
// frequent cause of memory blowups.
EXPLAIN
MATCH (m:Movie)
WITH collect(m) AS movies
UNWIND movies AS movie
RETURN movie.title;

// Example 16: Sort vs Top. ORDER BY alone sorts everything; ORDER BY + LIMIT
// uses a bounded top-N, which is far cheaper.
EXPLAIN MATCH (m:Movie) RETURN m.title ORDER BY m.revenue DESC;
EXPLAIN MATCH (m:Movie) RETURN m.title ORDER BY m.revenue DESC LIMIT 5;

// Example 17: EagerAggregation - aggregation buffers its groups
EXPLAIN
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
RETURN g.name, count(m) ORDER BY count(m) DESC;

// --- Filtering ---------------------------------------------------------------

// Example 18: Filter appearing high in the plan means rows were produced and
// then discarded. If a lot are discarded, look for a way to filter earlier -
// usually an index.
PROFILE MATCH (m:Movie)<-[:ACTED_IN]-(p:Person) WHERE m.released = 1999 RETURN p.name;

// ---------------------------------------------------------------------------
// db hits - the number to optimize
// ---------------------------------------------------------------------------

// Example 19: Compare two ways of asking the same question and read the total
// db hits at the top of each plan.
PROFILE
MATCH (m:Movie)<-[:ACTED_IN]-(p:Person)
WHERE m.title = 'The Matrix'
RETURN p.name;

PROFILE
MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(p:Person)
RETURN p.name;

// These usually plan identically - the planner normalizes them. The point is
// that PROFILE is how you find out, rather than guessing.

// Example 20: A genuine difference - filter before expanding vs after
PROFILE
MATCH (m:Movie)
WHERE m.released = 1999
MATCH (m)<-[:ACTED_IN]-(p:Person)
RETURN p.name;

PROFILE
MATCH (m:Movie)<-[:ACTED_IN]-(p:Person)-[:ACTED_IN]->(other:Movie)
WHERE m.released = 1999
RETURN DISTINCT other.title;

// Example 21: The LIMIT-placement difference, which the planner cannot fix
// for you
PROFILE
MATCH (m:Movie)
WITH m ORDER BY m.revenue DESC LIMIT 3
MATCH (m)<-[:ACTED_IN]-(p:Person)
RETURN m.title, collect(p.name);

PROFILE
MATCH (m:Movie)<-[:ACTED_IN]-(p:Person)
WITH m, collect(p.name) AS cast
RETURN m.title, cast ORDER BY m.revenue DESC LIMIT 3;

// ---------------------------------------------------------------------------
// Notifications and warnings
// ---------------------------------------------------------------------------
// EXPLAIN emits notifications for known problems: cartesian products, missing
// indexes, unbounded variable-length patterns, deprecated syntax. In Browser
// they appear under the plan; in cypher-shell use --format verbose.

// Example 22: Deliberately trigger a cartesian product warning
EXPLAIN
MATCH (p:Person)-[:ACTED_IN]->(:Movie), (d:Person)-[:DIRECTED]->(:Movie)
RETURN p.name, d.name;

// Example 23: An unbounded variable-length pattern warning
EXPLAIN MATCH (a:User {name: 'alice'})-[:FOLLOWS*]->(b:User) RETURN b.name;

// ---------------------------------------------------------------------------
// A workflow for a slow query
// ---------------------------------------------------------------------------
//   1. PROFILE it.
//   2. Find the operator with the most db hits.
//   3. If it is AllNodesScan or NodeByLabelScan on a big label, add a label or
//      an index so it becomes a seek.
//   4. If it is VarLengthExpand, reduce the depth bound or add a predicate
//      inside a quantified path pattern so it prunes during expansion.
//   5. If it is a Filter high in the plan discarding most rows, move the
//      predicate earlier or index the property it tests.
//   6. If estimated and actual rows diverge wildly, run
//      CALL db.resampleOutdatedIndexes() and re-profile.
//   7. If a Sort dominates, add a LIMIT (turning it into Top) or index the
//      sort key.
//   8. Re-profile and compare total db hits. Repeat.

// Example 24: The whole workflow on one query
PROFILE
MATCH (u:User)-[r:RATED]->(m:Movie)-[:IN_GENRE]->(g:Genre)
WHERE r.stars >= 4 AND m.released >= 2000
WITH g, count(DISTINCT m) AS films, avg(r.stars) AS avgStars
WHERE films >= 2
RETURN g.name, films, round(avgStars, 2) AS avg_stars
ORDER BY films DESC;

// ---------------------------------------------------------------------------
// Runtime and planner information
// ---------------------------------------------------------------------------

// Example 25: The plan header reports the planner, runtime, and Cypher
// version. Pipelined runtime is the fast path; slotted and interpreted are
// fallbacks for queries the pipelined runtime cannot handle.
EXPLAIN MATCH (m:Movie) RETURN count(m);

// Example 26: Force a runtime for comparison
CYPHER runtime=slotted PROFILE MATCH (m:Movie) RETURN count(m);
CYPHER runtime=pipelined PROFILE MATCH (m:Movie) RETURN count(m);

// Example 27: Force the planner to reconsider - useful when a cached plan was
// built against very different data
CYPHER replan=force EXPLAIN MATCH (m:Movie {title: 'The Matrix'}) RETURN m;

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
DROP INDEX perf_movie_released IF EXISTS;
