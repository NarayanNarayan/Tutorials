// GDS Graph Projections
// Every GDS algorithm runs against an in-memory projection, not the live
// graph. Getting the projection right is most of the work.
//
// Requires: the graph-data-science plugin (the tutorial container installs it)
// and 00-setup/SampleDataset.cypher
// Writes: creates and drops in-memory graphs; the stored graph is untouched.

// ---------------------------------------------------------------------------
// Check GDS is available
// ---------------------------------------------------------------------------

// Example 1: Version
RETURN gds.version() AS gds_version;

// Example 2: What is installed
SHOW PROCEDURES YIELD name
WHERE name STARTS WITH 'gds.'
RETURN split(name, '.')[1] AS namespace, count(*) AS procedures
ORDER BY procedures DESC
LIMIT 15;

// Example 3: Any projections already in memory?
CALL gds.graph.list()
YIELD graphName, nodeCount, relationshipCount, memoryUsage
RETURN graphName, nodeCount, relationshipCount, memoryUsage;

// ---------------------------------------------------------------------------
// Why a projection
// ---------------------------------------------------------------------------
// GDS algorithms are iterative and touch the whole graph many times. Reading
// through the transactional store each pass would be far too slow, so GDS
// loads a compressed, read-only copy into memory first.
//
// Consequences:
//   - the projection is a SNAPSHOT; later writes to the database are invisible
//     to it until you re-project
//   - it costs memory, held until you explicitly drop it
//   - you choose exactly which labels, types, and properties to include, and
//     that choice defines what the algorithm actually computes

// ---------------------------------------------------------------------------
// Native projection
// ---------------------------------------------------------------------------
// Fast, and the right default. You name labels and relationship types.

// Example 4: The simplest form
CALL gds.graph.project('follows', 'User', 'FOLLOWS')
YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;

// Example 5: Orientation. This is the single most important projection choice.
//   NATURAL    keep the stored direction (default)
//   REVERSE    flip it - useful for "who follows me" style questions
//   UNDIRECTED create both directions; REQUIRED by algorithms that assume an
//              undirected graph, such as Louvain, triangle count, and most
//              similarity measures
CALL gds.graph.project(
  'followsUndirected',
  'User',
  {FOLLOWS: {orientation: 'UNDIRECTED'}}
)
YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;

CALL gds.graph.project(
  'followsReverse',
  'User',
  {FOLLOWS: {orientation: 'REVERSE'}}
)
YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;

// Note the undirected projection reports twice the relationship count - each
// edge is stored in both directions.

// Example 6: Several labels and types
CALL gds.graph.project(
  'movieGraph',
  ['Person', 'Movie', 'Genre'],
  {
    ACTED_IN: {orientation: 'UNDIRECTED'},
    DIRECTED: {orientation: 'UNDIRECTED'},
    IN_GENRE: {orientation: 'UNDIRECTED'}
  }
)
YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;

// Example 7: Include node and relationship properties. An algorithm can only
// use a property that was projected.
CALL gds.graph.project(
  'ratings',
  {
    User:  {properties: {}},
    Movie: {properties: {released: {defaultValue: 0}, runtime: {defaultValue: 0}}}
  },
  {
    RATED: {orientation: 'NATURAL', properties: {stars: {defaultValue: 0.0}}}
  }
)
YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;

// Example 8: Inspect what a projection contains
CALL gds.graph.list('ratings')
YIELD graphName, nodeCount, relationshipCount, schema, memoryUsage, degreeDistribution
RETURN graphName, nodeCount, relationshipCount, memoryUsage, schema;

// ---------------------------------------------------------------------------
// Cypher projection
// ---------------------------------------------------------------------------
// Slower to build, but arbitrarily flexible: you can project a derived graph
// that does not exist in the store.

// Example 9: The modern form (GDS 2.4+) uses gds.graph.project as a function
// inside a Cypher query.
MATCH (a:Person)-[:ACTED_IN]->(m:Movie)<-[:ACTED_IN]-(b:Person)
WHERE elementId(a) < elementId(b)
WITH a, b, count(m) AS sharedFilms
WITH gds.graph.project('coActors', a, b, {
  relationshipProperties: {weight: sharedFilms}
}, {undirectedRelationshipTypes: ['*']}) AS g
RETURN g.graphName AS graphName, g.nodeCount AS nodes, g.relationshipCount AS relationships;

// That projection is a CO_STARRED graph that has no corresponding
// relationships in the store at all - it is derived from a two-hop pattern.

// Example 10: Project a bipartite graph collapsed to one side. Users become
// connected when they rated the same film highly.
MATCH (u1:User)-[r1:RATED]->(m:Movie)<-[r2:RATED]-(u2:User)
WHERE elementId(u1) < elementId(u2) AND r1.stars >= 4 AND r2.stars >= 4
WITH u1, u2, count(m) AS agreements
WITH gds.graph.project('similarTaste', u1, u2, {
  relationshipProperties: {weight: agreements}
}, {undirectedRelationshipTypes: ['*']}) AS g
RETURN g.graphName, g.nodeCount, g.relationshipCount;

// Example 11: The legacy Cypher projection syntax (GDS < 2.4), still common
// in older material:
//
//   CALL gds.graph.project.cypher(
//     'legacy',
//     'MATCH (u:User) RETURN id(u) AS id',
//     'MATCH (a:User)-[:FOLLOWS]->(b:User) RETURN id(a) AS source, id(b) AS target'
//   );

// ---------------------------------------------------------------------------
// The four execution modes
// ---------------------------------------------------------------------------
// Every algorithm offers all four. Choose by what you want to do with the
// answer.
//
//   stream   return results as rows; write nothing. Best for exploration.
//   stats    return only summary statistics. Cheapest.
//   mutate   write results back into the IN-MEMORY graph, so a later algorithm
//            can use them. Nothing touches the database.
//   write    write results back to the DATABASE as node or relationship
//            properties. Persistent, and the slowest.

// Example 12: stream
CALL gds.degree.stream('followsUndirected')
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).name AS user, score AS degree
ORDER BY degree DESC;

// Example 13: stats
CALL gds.degree.stats('followsUndirected')
YIELD centralityDistribution
RETURN centralityDistribution.min AS min,
       centralityDistribution.mean AS mean,
       centralityDistribution.max AS max;

// Example 14: mutate - the result lives in the projection, usable by the next
// algorithm without a round trip through the database
CALL gds.degree.mutate('followsUndirected', {mutateProperty: 'degree'})
YIELD nodePropertiesWritten
RETURN nodePropertiesWritten;

CALL gds.graph.nodeProperty.stream('followsUndirected', 'degree')
YIELD nodeId, propertyValue
RETURN gds.util.asNode(nodeId).name AS user, propertyValue AS degree
ORDER BY degree DESC;

// Example 15: write - persists to the database
CALL gds.degree.write('followsUndirected', {writeProperty: 'followerDegree'})
YIELD nodePropertiesWritten
RETURN nodePropertiesWritten;

MATCH (u:User)
RETURN u.name, u.followerDegree
ORDER BY u.followerDegree DESC;

// ---------------------------------------------------------------------------
// Estimating memory before running
// ---------------------------------------------------------------------------

// Example 16: Every algorithm and projection has an .estimate variant. Run it
// before anything expensive on a large graph.
CALL gds.graph.project.estimate('User', 'FOLLOWS')
YIELD nodeCount, relationshipCount, requiredMemory
RETURN nodeCount, relationshipCount, requiredMemory;

CALL gds.pageRank.write.estimate('movieGraph', {writeProperty: 'pagerank'})
YIELD requiredMemory, bytesMin, bytesMax
RETURN requiredMemory, bytesMin, bytesMax;

// ---------------------------------------------------------------------------
// Managing projections
// ---------------------------------------------------------------------------

// Example 17: List everything currently held
CALL gds.graph.list()
YIELD graphName, nodeCount, relationshipCount, memoryUsage, creationTime
RETURN graphName, nodeCount, relationshipCount, memoryUsage
ORDER BY graphName;

// Example 18: Check existence before using
CALL gds.graph.exists('followsUndirected')
YIELD graphName, exists
RETURN graphName, exists;

// Example 19: Export a projection back to the database as new nodes and
// relationships - useful for materializing a derived graph
//   CALL gds.graph.export('coActors', {dbName: 'coactors'});

// Example 20: Drop. Projections live until dropped or the server restarts -
// forgetting this is the usual cause of "GDS ran out of memory".
CALL gds.graph.drop('follows') YIELD graphName RETURN graphName;
CALL gds.graph.drop('followsReverse') YIELD graphName RETURN graphName;
CALL gds.graph.drop('ratings') YIELD graphName RETURN graphName;
CALL gds.graph.drop('coActors') YIELD graphName RETURN graphName;
CALL gds.graph.drop('similarTaste') YIELD graphName RETURN graphName;

// Example 21: Drop everything still resident
CALL gds.graph.list() YIELD graphName
CALL gds.graph.drop(graphName) YIELD graphName AS dropped
RETURN collect(dropped) AS dropped_graphs;

// ---------------------------------------------------------------------------
// Clean up the property written in Example 15
// ---------------------------------------------------------------------------
MATCH (u:User) REMOVE u.followerDegree RETURN count(u) AS cleaned;

CALL gds.graph.list() YIELD graphName RETURN collect(graphName) AS remaining;
