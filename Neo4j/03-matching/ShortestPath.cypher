// Shortest Paths
// Finding routes: shortestPath, allShortestPaths, the GQL path selectors, and
// weighted paths via APOC and GDS.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// shortestPath()
// ---------------------------------------------------------------------------
// Bidirectional breadth-first search. Returns ONE shortest path (an arbitrary
// one if several tie). Always give it an upper bound.

// Example 1: The classic "six degrees" question
MATCH p = shortestPath(
  (a:Person {name: 'Keanu Reeves'})-[:ACTED_IN*..10]-(b:Person {name: 'Tom Hanks'})
)
RETURN [n IN nodes(p) | coalesce(n.name, n.title)] AS chain,
       length(p) AS degrees_of_separation;

// Example 2: Shortest route through the follows graph
MATCH p = shortestPath(
  (a:User {name: 'alice'})-[:FOLLOWS*..8]->(b:User {name: 'heidi'})
)
RETURN [n IN nodes(p) | n.name] AS route, length(p) AS hops;

// Example 3: Undirected - drop the arrow to traverse either way
MATCH p = shortestPath(
  (a:User {name: 'frank'})-[:FOLLOWS*..8]-(b:User {name: 'alice'})
)
RETURN [n IN nodes(p) | n.name] AS route, length(p) AS hops;

// Example 4: Across several relationship types - "how are these connected?"
MATCH p = shortestPath(
  (s:Studio {name: 'Paramount Pictures'})-[*..8]-(g:Genre {name: 'Sci-Fi'})
)
RETURN [n IN nodes(p) | coalesce(n.name, n.title)] AS chain,
       [r IN relationships(p) | type(r)] AS relationship_types,
       length(p) AS hops;

// ---------------------------------------------------------------------------
// allShortestPaths()
// ---------------------------------------------------------------------------

// Example 5: Every path tied for shortest, rather than one of them
MATCH p = allShortestPaths(
  (a:Person {name: 'Keanu Reeves'})-[:ACTED_IN*..6]-(b:Person {name: 'Tom Hanks'})
)
RETURN [n IN nodes(p) | coalesce(n.name, n.title)] AS chain, length(p) AS hops;

// Example 6: Count how many equally-short routes exist - a rough measure of
// how robustly two nodes are connected
MATCH p = allShortestPaths(
  (a:User {name: 'alice'})-[:FOLLOWS*..8]->(b:User {name: 'grace'})
)
RETURN length(p) AS hops, count(*) AS distinct_shortest_routes;

// Example 7: Shortest path from one node to everything else
MATCH (a:User {name: 'alice'}), (b:User)
WHERE a <> b
MATCH p = shortestPath((a)-[:FOLLOWS*..8]->(b))
RETURN b.name AS destination, length(p) AS hops, [n IN nodes(p) | n.name] AS route
ORDER BY hops, destination;

// ---------------------------------------------------------------------------
// Predicates on shortest paths
// ---------------------------------------------------------------------------
// A WHERE that only touches the path as a whole can be pushed into the search.
// A WHERE that inspects individual relationships usually cannot, so it is
// applied afterwards - meaning "shortest path that satisfies X" is NOT what
// you get. You get "the shortest path, discarded if it fails X".

// Example 8: This finds the shortest path and THEN checks the predicate. If
// the shortest route fails the test, you get nothing, even when a slightly
// longer qualifying route exists.
MATCH p = shortestPath(
  (a:User {name: 'alice'})-[r:FOLLOWS*..8]->(b:User {name: 'heidi'})
)
WHERE ALL(x IN r WHERE x.since >= date('2023-01-01'))
RETURN [n IN nodes(p) | n.name] AS route, length(p) AS hops;

// Example 9: The correct way to ask "shortest QUALIFYING path" - a quantified
// path pattern with the predicate inside, so pruning happens during the search
// (Neo4j 5.21+ for the SHORTEST selector).
MATCH p = ANY SHORTEST (
  (a:User {name: 'alice'})
  ((x:User)-[f:FOLLOWS]->(y:User) WHERE f.since >= date('2023-01-01'))+
  (b:User {name: 'heidi'})
)
RETURN [n IN nodes(p) | n.name] AS route, length(p) AS hops;

// Example 10: Pre-5.21 workaround - enumerate bounded paths and take the
// shortest that qualifies. Correct, but it explores far more of the graph.
MATCH p = (a:User {name: 'alice'})-[r:FOLLOWS*1..6]->(b:User {name: 'heidi'})
WHERE ALL(x IN r WHERE x.since >= date('2023-01-01'))
RETURN [n IN nodes(p) | n.name] AS route, length(p) AS hops
ORDER BY hops
LIMIT 1;

// Example 11: Constrain which NODES a path may pass through
MATCH p = shortestPath(
  (a:User {name: 'alice'})-[:FOLLOWS*..8]->(b:User {name: 'grace'})
)
WHERE NONE(n IN nodes(p) WHERE n.name = 'erin')
RETURN [n IN nodes(p) | n.name] AS route_avoiding_erin, length(p) AS hops;

// ---------------------------------------------------------------------------
// Weighted shortest paths
// ---------------------------------------------------------------------------
// shortestPath() counts hops. When edges have a cost, you need Dijkstra or
// A*, which live in APOC and GDS.

// Example 12: Dijkstra via APOC. Weight comes from a relationship property;
// here we invert the rating so that a highly-rated link is "cheap".
MATCH (u:User)-[r:RATED]->(:Movie)
WITH collect(r) AS rels
FOREACH (r IN rels | SET r.cost = 6 - r.stars);

MATCH (start:User {name: 'alice'}), (end:Movie {title: 'Cast Away'})
// 'RATED' with no angle bracket means "either direction"; 'RATED>' would be
// outgoing only, '<RATED' incoming only.
CALL apoc.algo.dijkstra(start, end, 'RATED', 'cost')
YIELD path, weight
RETURN [n IN nodes(path) | coalesce(n.name, n.title)] AS route,
       weight AS total_cost,
       length(path) AS hops;

// Example 13: A* with a heuristic, when nodes carry coordinates. Shown for
// reference - the sample graph has no lat/lon, so this is commented out.
// MATCH (start:Location {name: 'A'}), (end:Location {name: 'B'})
// CALL apoc.algo.aStar(start, end, 'ROAD', 'distance', 'latitude', 'longitude')
// YIELD path, weight
// RETURN path, weight;

// Example 14: GDS shortest path, for repeated queries over the same graph.
// Project once, then run many algorithms against the projection.
CALL gds.graph.project(
  'followsGraph',
  'User',
  {FOLLOWS: {orientation: 'NATURAL'}}
) YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;

MATCH (source:User {name: 'alice'}), (target:User {name: 'heidi'})
CALL gds.shortestPath.dijkstra.stream('followsGraph', {
  sourceNode: source,
  targetNode: target
})
YIELD nodeIds, totalCost, path
RETURN [nodeId IN nodeIds | gds.util.asNode(nodeId).name] AS route,
       totalCost;

// Example 15: Single-source shortest path to everything reachable
MATCH (source:User {name: 'alice'})
CALL gds.allShortestPaths.dijkstra.stream('followsGraph', {sourceNode: source})
YIELD targetNode, totalCost
RETURN gds.util.asNode(targetNode).name AS destination, totalCost
ORDER BY totalCost, destination;

// Drop the projection when finished - it lives in memory until you do
CALL gds.graph.drop('followsGraph') YIELD graphName RETURN graphName;

// ---------------------------------------------------------------------------
// APOC path expansion with termination rules
// ---------------------------------------------------------------------------

// Example 16: Expand until a labelled node is reached, then stop that branch
MATCH (start:Person {name: 'Keanu Reeves'})
CALL apoc.path.expandConfig(start, {
  relationshipFilter: 'ACTED_IN',
  labelFilter: '/Genre',        // '/' = terminate at, '>' = end at, '+' = allow
  maxLevel: 4,
  uniqueness: 'NODE_GLOBAL'
}) YIELD path
RETURN [n IN nodes(path) | coalesce(n.name, n.title)] AS route, length(path) AS hops
LIMIT 10;

// Example 17: spanningTree - one shortest path per reachable node, which is
// usually what "show me the neighbourhood" actually means
MATCH (start:User {name: 'alice'})
CALL apoc.path.spanningTree(start, {
  relationshipFilter: 'FOLLOWS>',
  maxLevel: 4
}) YIELD path
RETURN [n IN nodes(path) | n.name] AS route, length(path) AS hops
ORDER BY hops, route;

// ---------------------------------------------------------------------------
// Clean up the cost property added in Example 12
// ---------------------------------------------------------------------------
MATCH ()-[r:RATED]->()
REMOVE r.cost
RETURN count(r) AS costs_removed;

// ---------------------------------------------------------------------------
// Choosing
// ---------------------------------------------------------------------------
//   shortestPath()            one unweighted route, fast, bidirectional BFS
//   allShortestPaths()        every tied-shortest route
//   ANY/ALL SHORTEST, k       GQL selectors; compose with QPP predicates (5.21+)
//   apoc.algo.dijkstra        weighted, single pair, no projection needed
//   apoc.path.expandConfig    fine-grained expansion and termination control
//   gds.shortestPath.*        weighted, at scale, over a reusable projection
