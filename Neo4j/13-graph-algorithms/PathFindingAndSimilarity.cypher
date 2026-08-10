// Path Finding, Similarity, and Embeddings
// Dijkstra, A*, Yen's k-shortest, spanning trees, random walks, node
// similarity, k-nearest neighbours, and node embeddings.
//
// Requires: GDS and 00-setup/SampleDataset.cypher
// Writes: creates and drops in-memory projections; the stored graph is
// modified only where noted and restored at the end.

// ---------------------------------------------------------------------------
// Projections
// ---------------------------------------------------------------------------
CALL gds.graph.project(
  'social',
  'User',
  {FOLLOWS: {orientation: 'NATURAL'}}
) YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;

CALL gds.graph.project(
  'filmBipartite',
  ['Person', 'Movie'],
  {ACTED_IN: {orientation: 'NATURAL'}}
) YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;

CALL gds.graph.project(
  'userMovie',
  ['User', 'Movie'],
  {RATED: {orientation: 'NATURAL', properties: 'stars'}}
) YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;

// ---------------------------------------------------------------------------
// Path finding
// ---------------------------------------------------------------------------

// Example 1: Dijkstra, single source to single target
MATCH (source:User {name: 'alice'}), (target:User {name: 'heidi'})
CALL gds.shortestPath.dijkstra.stream('social', {
  sourceNode: source,
  targetNode: target
})
YIELD index, sourceNode, targetNode, totalCost, nodeIds, costs, path
RETURN [nodeId IN nodeIds | gds.util.asNode(nodeId).name] AS route,
       totalCost,
       costs;

// Example 2: Single source to everywhere reachable
MATCH (source:User {name: 'alice'})
CALL gds.allShortestPaths.dijkstra.stream('social', {sourceNode: source})
YIELD targetNode, totalCost, nodeIds
RETURN gds.util.asNode(targetNode).name AS destination,
       totalCost,
       [nodeId IN nodeIds | gds.util.asNode(nodeId).name] AS route
ORDER BY totalCost, destination;

// Example 3: Weighted shortest path. Weight comes from a projected
// relationship property; here a low-star rating is an expensive hop.
CALL gds.graph.relationshipProperty.stream('userMovie', 'stars')
YIELD sourceNodeId, targetNodeId, propertyValue
RETURN gds.util.asNode(sourceNodeId).name AS user,
       gds.util.asNode(targetNodeId).title AS movie,
       propertyValue AS stars
ORDER BY stars DESC
LIMIT 5;

MATCH (source:User {name: 'alice'}), (target:Movie {title: 'Cast Away'})
CALL gds.shortestPath.dijkstra.stream('userMovie', {
  sourceNode: source,
  targetNode: target,
  relationshipWeightProperty: 'stars'
})
YIELD nodeIds, totalCost
RETURN [nodeId IN nodeIds | coalesce(gds.util.asNode(nodeId).name,
                                     gds.util.asNode(nodeId).title)] AS route,
       totalCost;

// Example 4: Yen's algorithm - the k shortest paths, not just one. Useful when
// you need alternatives (routing, resilience analysis).
MATCH (source:User {name: 'alice'}), (target:User {name: 'heidi'})
CALL gds.shortestPath.yens.stream('social', {
  sourceNode: source,
  targetNode: target,
  k: 3
})
YIELD index, nodeIds, totalCost
RETURN index + 1 AS rank,
       [nodeId IN nodeIds | gds.util.asNode(nodeId).name] AS route,
       totalCost
ORDER BY rank;

// Example 5: A* - Dijkstra with a heuristic. Requires latitude and longitude
// properties on the projected nodes, so it is shown for reference only:
//
//   MATCH (a:Place {name: 'Start'}), (b:Place {name: 'End'})
//   CALL gds.shortestPath.astar.stream('roads', {
//     sourceNode: a, targetNode: b,
//     latitudeProperty: 'lat', longitudeProperty: 'lon',
//     relationshipWeightProperty: 'distance'
//   }) YIELD nodeIds, totalCost RETURN nodeIds, totalCost;

// Example 6: Breadth-first and depth-first traversal from a source
MATCH (source:User {name: 'alice'})
CALL gds.bfs.stream('social', {sourceNode: source, maxDepth: 3})
YIELD path
RETURN [n IN nodes(path) | n.name] AS bfs_order;

MATCH (source:User {name: 'alice'})
CALL gds.dfs.stream('social', {sourceNode: source, maxDepth: 3})
YIELD path
RETURN [n IN nodes(path) | n.name] AS dfs_order;

// Example 7: Minimum spanning tree - the cheapest set of edges connecting
// everything in a component
CALL gds.graph.project(
  'socialUndirectedWeighted',
  'User',
  {FOLLOWS: {orientation: 'UNDIRECTED'}}
) YIELD graphName RETURN graphName;

MATCH (source:User {name: 'alice'})
CALL gds.spanningTree.stream('socialUndirectedWeighted', {sourceNode: source})
YIELD nodeId, parentId, weight
RETURN gds.util.asNode(nodeId).name AS node,
       gds.util.asNode(parentId).name AS parent,
       weight
ORDER BY node;

// Example 8: Random walk - the sampling primitive behind node2vec and many
// recommendation heuristics
MATCH (source:User {name: 'alice'})
CALL gds.randomWalk.stream('socialUndirectedWeighted', {
  sourceNodes: [source],
  walkLength: 5,
  walksPerNode: 3,
  randomSeed: 42,
  concurrency: 1
})
YIELD nodeIds
RETURN [nodeId IN nodeIds | gds.util.asNode(nodeId).name] AS walk;

// ---------------------------------------------------------------------------
// Node similarity
// ---------------------------------------------------------------------------
// Compares nodes by their NEIGHBOURHOODS. On a bipartite graph this is
// collaborative filtering: two users are similar if they rated the same films.

// Example 9: Jaccard similarity between actors, based on shared films
CALL gds.nodeSimilarity.stream('filmBipartite')
YIELD node1, node2, similarity
RETURN gds.util.asNode(node1).name AS person_a,
       gds.util.asNode(node2).name AS person_b,
       round(similarity, 4) AS jaccard
ORDER BY jaccard DESC, person_a
LIMIT 15;

// Example 10: Tuning. topK keeps the best K matches per node; similarityCutoff
// discards weak pairs; degreeCutoff ignores nodes with too few neighbours.
CALL gds.nodeSimilarity.stream('filmBipartite', {
  topK: 3,
  similarityCutoff: 0.2,
  degreeCutoff: 2
})
YIELD node1, node2, similarity
RETURN gds.util.asNode(node1).name AS person_a,
       gds.util.asNode(node2).name AS person_b,
       round(similarity, 4) AS jaccard
ORDER BY person_a, jaccard DESC;

// Example 11: User similarity from ratings - the classic recommender input
CALL gds.nodeSimilarity.stream('userMovie', {topK: 3})
YIELD node1, node2, similarity
WITH gds.util.asNode(node1) AS u1, gds.util.asNode(node2) AS u2, similarity
WHERE u1:User AND u2:User
RETURN u1.name AS user_a, u2.name AS user_b, round(similarity, 4) AS similarity
ORDER BY similarity DESC, user_a;

// Example 12: Weighted similarity uses the relationship property, so a 5-star
// rating counts for more than a 2-star one
CALL gds.nodeSimilarity.stream('userMovie', {
  relationshipWeightProperty: 'stars',
  topK: 3
})
YIELD node1, node2, similarity
WITH gds.util.asNode(node1) AS u1, gds.util.asNode(node2) AS u2, similarity
WHERE u1:User AND u2:User
RETURN u1.name AS user_a, u2.name AS user_b, round(similarity, 4) AS weighted_similarity
ORDER BY weighted_similarity DESC, user_a;

// Example 13: Turn similarity into recommendations - films liked by similar
// users that I have not rated
CALL gds.nodeSimilarity.stream('userMovie', {topK: 3})
YIELD node1, node2, similarity
WITH gds.util.asNode(node1) AS me, gds.util.asNode(node2) AS peer, similarity
WHERE me:User AND peer:User AND me.name = 'alice'
MATCH (peer)-[r:RATED]->(rec:Movie)
WHERE r.stars >= 4 AND NOT (me)-[:RATED]->(rec)
RETURN rec.title AS recommendation,
       round(sum(similarity * r.stars), 3) AS score,
       collect(peer.name) AS recommended_by
ORDER BY score DESC
LIMIT 5;

// ---------------------------------------------------------------------------
// K-nearest neighbours
// ---------------------------------------------------------------------------
// Similarity over node PROPERTIES rather than neighbourhoods. Cheaper than
// nodeSimilarity on large graphs because it does not compare all pairs.

// Example 14: KNN over a numeric property
CALL gds.graph.project(
  'movieProps',
  {Movie: {properties: ['released', 'runtime']}},
  '*'
) YIELD graphName, nodeCount RETURN graphName, nodeCount;

CALL gds.knn.stream('movieProps', {
  nodeProperties: ['released', 'runtime'],
  topK: 3,
  randomSeed: 42,
  concurrency: 1
})
YIELD node1, node2, similarity
RETURN gds.util.asNode(node1).title AS movie,
       gds.util.asNode(node2).title AS similar_to,
       round(similarity, 4) AS similarity
ORDER BY movie, similarity DESC
LIMIT 15;

// ---------------------------------------------------------------------------
// Node embeddings
// ---------------------------------------------------------------------------
// Turn graph structure into a vector per node, so structural similarity
// becomes vector similarity - and so graph data can feed a model, or a vector
// index (see 08-indexes-constraints/VectorIndexes.cypher).

// Example 15: FastRP - fast random projection. The default choice: cheap,
// deterministic with a seed, and surprisingly good.
CALL gds.fastRP.stream('socialUndirectedWeighted', {
  embeddingDimension: 8,
  randomSeed: 42,
  concurrency: 1
})
YIELD nodeId, embedding
RETURN gds.util.asNode(nodeId).name AS user,
       [x IN embedding | round(x, 3)] AS embedding
ORDER BY user;

// Example 16: Compare embeddings with cosine similarity
CALL gds.fastRP.stream('socialUndirectedWeighted', {
  embeddingDimension: 16,
  randomSeed: 42,
  concurrency: 1
})
YIELD nodeId, embedding
WITH collect({name: gds.util.asNode(nodeId).name, vec: embedding}) AS rows
UNWIND rows AS a
UNWIND rows AS b
WITH a, b WHERE a.name < b.name
RETURN a.name AS user_a, b.name AS user_b,
       round(gds.similarity.cosine(a.vec, b.vec), 4) AS cosine
ORDER BY cosine DESC
LIMIT 10;

// Example 17: node2vec - random-walk based embeddings. Slower than FastRP but
// captures neighbourhood structure differently; returnFactor and
// inOutFactor bias the walks towards breadth or depth.
CALL gds.node2vec.stream('socialUndirectedWeighted', {
  embeddingDimension: 8,
  walkLength: 10,
  walksPerNode: 5,
  returnFactor: 1.0,
  inOutFactor: 1.0,
  randomSeed: 42,
  concurrency: 1
})
YIELD nodeId, embedding
RETURN gds.util.asNode(nodeId).name AS user,
       [x IN embedding | round(x, 3)] AS embedding
ORDER BY user
LIMIT 5;

// Example 18: Write embeddings back, ready for a vector index
CALL gds.fastRP.write('socialUndirectedWeighted', {
  embeddingDimension: 8,
  randomSeed: 42,
  concurrency: 1,
  writeProperty: 'structuralEmbedding'
})
YIELD nodePropertiesWritten
RETURN nodePropertiesWritten;

MATCH (u:User)
RETURN u.name, size(u.structuralEmbedding) AS dimensions
ORDER BY u.name
LIMIT 5;

// ---------------------------------------------------------------------------
// Similarity functions (no projection needed)
// ---------------------------------------------------------------------------

// Example 19: GDS ships similarity functions usable in plain Cypher
RETURN gds.similarity.cosine([1.0, 2.0, 3.0], [1.0, 2.0, 3.5])   AS cosine,
       gds.similarity.euclidean([1.0, 2.0], [4.0, 6.0])           AS euclidean,
       gds.similarity.jaccard([1, 2, 3], [2, 3, 4])               AS jaccard,
       gds.similarity.overlap([1, 2, 3], [2, 3, 4])               AS overlap,
       gds.similarity.pearson([1.0, 2.0, 3.0], [2.0, 4.0, 6.0])   AS pearson;

// Example 20: Jaccard over genre sets, computed directly. The GDS similarity
// functions expect numeric vectors, so for sets of strings use APOC's
// collection operations instead.
MATCH (a:Person {name: 'Keanu Reeves'})-[:ACTED_IN]->(:Movie)-[:IN_GENRE]->(g1:Genre)
WITH collect(DISTINCT g1.name) AS setA
MATCH (b:Person)-[:ACTED_IN]->(:Movie)-[:IN_GENRE]->(g2:Genre)
WHERE b.name <> 'Keanu Reeves'
WITH setA, b, collect(DISTINCT g2.name) AS setB
RETURN b.name AS person,
       setB AS their_genres,
       round(1.0 * size(apoc.coll.intersection(setA, setB))
                 / size(apoc.coll.union(setA, setB)), 4) AS genre_similarity
ORDER BY genre_similarity DESC, person
LIMIT 10;

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
MATCH (u:User) REMOVE u.structuralEmbedding RETURN count(u) AS properties_removed;

CALL gds.graph.list() YIELD graphName
CALL gds.graph.drop(graphName) YIELD graphName AS dropped
RETURN collect(dropped) AS dropped_projections;
