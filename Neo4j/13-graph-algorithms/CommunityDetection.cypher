// Community Detection
// Finding groups: connected components, Louvain, Leiden, label propagation,
// triangle counting, clustering coefficient, and k-core.
//
// Requires: GDS and 00-setup/SampleDataset.cypher
// Writes: creates and drops in-memory projections; one example writes a
// property to the database and removes it again.

// ---------------------------------------------------------------------------
// Projections
// ---------------------------------------------------------------------------
// Nearly every community algorithm assumes an UNDIRECTED graph. Projecting
// with the wrong orientation is the most common reason results look wrong.

CALL gds.graph.project(
  'socialUndirected',
  'User',
  {FOLLOWS: {orientation: 'UNDIRECTED'}}
) YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;

CALL gds.graph.project(
  'filmUndirected',
  ['Person', 'Movie', 'Genre'],
  {
    ACTED_IN: {orientation: 'UNDIRECTED'},
    DIRECTED: {orientation: 'UNDIRECTED'},
    IN_GENRE: {orientation: 'UNDIRECTED'}
  }
) YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;

// A derived co-actor graph, weighted by how many films two people shared
MATCH (a:Person)-[:ACTED_IN]->(m:Movie)<-[:ACTED_IN]-(b:Person)
WHERE elementId(a) < elementId(b)
WITH a, b, count(m) AS shared
WITH gds.graph.project('coActors', a, b, {
  relationshipProperties: {weight: shared}
}, {undirectedRelationshipTypes: ['*']}) AS g
RETURN g.graphName AS graphName, g.nodeCount AS nodes, g.relationshipCount AS relationships;

// ---------------------------------------------------------------------------
// Weakly connected components - "which islands exist?"
// ---------------------------------------------------------------------------
// The first thing to run on an unfamiliar graph. It answers "is this one graph
// or several?", which changes the interpretation of every other algorithm.

// Example 1: Components of the co-actor graph
CALL gds.wcc.stream('coActors')
YIELD nodeId, componentId
RETURN componentId, count(*) AS size, collect(gds.util.asNode(nodeId).name)[0..6] AS sample
ORDER BY size DESC;

// Example 2: Just the summary
CALL gds.wcc.stats('coActors')
YIELD componentCount, componentDistribution
RETURN componentCount,
       componentDistribution.min AS smallest,
       componentDistribution.max AS largest,
       componentDistribution.mean AS mean_size;

// Example 3: The full graph - are Person, Movie, and Genre all one component?
CALL gds.wcc.stats('filmUndirected')
YIELD componentCount, componentDistribution
RETURN componentCount, componentDistribution.max AS largest_component;

// Example 4: Strongly connected components respect direction - a and b are in
// the same SCC only if each can reach the other. On the FOLLOWS graph, this
// finds mutual-reachability cliques.
CALL gds.graph.project('socialDirected', 'User', 'FOLLOWS')
YIELD graphName RETURN graphName;

CALL gds.scc.stream('socialDirected')
YIELD nodeId, componentId
RETURN componentId, count(*) AS size, collect(gds.util.asNode(nodeId).name) AS members
ORDER BY size DESC;

// ---------------------------------------------------------------------------
// Louvain - modularity-based community detection
// ---------------------------------------------------------------------------
// The workhorse. Greedily maximizes modularity: more edges inside communities
// than you would expect by chance. Fast, hierarchical, non-deterministic.

// Example 5: Communities in the co-actor graph
CALL gds.louvain.stream('coActors')
YIELD nodeId, communityId
RETURN communityId, count(*) AS size, collect(gds.util.asNode(nodeId).name) AS members
ORDER BY size DESC;

// Example 6: Weighted Louvain - use the shared-film count so people who worked
// together repeatedly are pulled into the same community
CALL gds.louvain.stream('coActors', {relationshipWeightProperty: 'weight'})
YIELD nodeId, communityId
RETURN communityId, count(*) AS size, collect(gds.util.asNode(nodeId).name) AS members
ORDER BY size DESC;

// Example 7: Quality of the partition. Modularity ranges roughly -0.5 to 1;
// above ~0.3 usually indicates meaningful community structure.
CALL gds.louvain.stats('coActors', {relationshipWeightProperty: 'weight'})
YIELD communityCount, modularity, modularities
RETURN communityCount, round(modularity, 4) AS modularity, size(modularities) AS levels;

// Example 8: The hierarchy. Louvain works in levels, merging communities as it
// goes; includeIntermediateCommunities exposes each level.
CALL gds.louvain.stream('coActors', {
  relationshipWeightProperty: 'weight',
  includeIntermediateCommunities: true
})
YIELD nodeId, communityId, intermediateCommunityIds
RETURN gds.util.asNode(nodeId).name AS person,
       communityId AS final_community,
       intermediateCommunityIds AS levels
ORDER BY final_community, person;

// Example 9: Louvain is non-deterministic - the community IDs and sometimes
// the partition change between runs. Never treat a community ID as a stable
// identifier across runs.
//
// Unlike Leiden below, gds.louvain takes no randomSeed (passing one is an
// "Unexpected configuration key" error). The only lever is concurrency: 1,
// which makes the traversal order deterministic.
CALL gds.louvain.stream('coActors', {concurrency: 1})
YIELD nodeId, communityId
RETURN communityId, collect(gds.util.asNode(nodeId).name) AS members
ORDER BY communityId;

// ---------------------------------------------------------------------------
// Leiden - a better Louvain
// ---------------------------------------------------------------------------
// Fixes a known Louvain flaw: it can produce internally disconnected
// communities. Leiden guarantees connected communities and usually finds a
// better partition, at slightly higher cost. Prefer it when available.

// Example 10: Leiden
CALL gds.leiden.stream('coActors', {
  relationshipWeightProperty: 'weight',
  randomSeed: 42,
  gamma: 1.0,
  theta: 0.01
})
YIELD nodeId, communityId
RETURN communityId, count(*) AS size, collect(gds.util.asNode(nodeId).name) AS members
ORDER BY size DESC;

// gamma is the resolution: higher values produce more, smaller communities.

// Example 11: Resolution sweep - how the partition changes with gamma
UNWIND [0.5, 1.0, 2.0] AS gamma
CALL gds.leiden.stats('coActors', {
  relationshipWeightProperty: 'weight',
  randomSeed: 42,
  gamma: gamma
})
YIELD communityCount, modularity
RETURN gamma, communityCount, round(modularity, 4) AS modularity
ORDER BY gamma;

// ---------------------------------------------------------------------------
// Label propagation - fast and rough
// ---------------------------------------------------------------------------
// Each node repeatedly adopts the most common label among its neighbours.
// Near-linear time, but unstable and prone to collapsing everything into one
// community on dense graphs. Use when speed matters more than quality.

// Example 12: Label propagation
CALL gds.labelPropagation.stream('coActors', {maxIterations: 20})
YIELD nodeId, communityId
RETURN communityId, count(*) AS size, collect(gds.util.asNode(nodeId).name) AS members
ORDER BY size DESC;

// Example 13: Seeded label propagation - start from known labels and let them
// spread. This is semi-supervised classification on a graph.
CALL gds.labelPropagation.stats('socialUndirected')
YIELD communityCount, ranIterations, didConverge
RETURN communityCount, ranIterations, didConverge;

// ---------------------------------------------------------------------------
// Triangles and clustering coefficient
// ---------------------------------------------------------------------------

// Example 14: Triangle count per node - how many of my neighbours know each
// other
CALL gds.triangleCount.stream('coActors')
YIELD nodeId, triangleCount
RETURN gds.util.asNode(nodeId).name AS person, triangleCount
ORDER BY triangleCount DESC, person
LIMIT 10;

// Example 15: Global triangle count
CALL gds.triangleCount.stats('coActors')
YIELD globalTriangleCount, nodeCount
RETURN globalTriangleCount, nodeCount;

// Example 16: Local clustering coefficient - the fraction of a node's possible
// neighbour-pairs that are actually connected. 1.0 means all my neighbours
// know each other.
CALL gds.localClusteringCoefficient.stream('coActors')
YIELD nodeId, localClusteringCoefficient
RETURN gds.util.asNode(nodeId).name AS person,
       round(localClusteringCoefficient, 4) AS clustering
ORDER BY clustering DESC, person
LIMIT 10;

// Example 17: The global average - a summary of how cliquey the graph is
CALL gds.localClusteringCoefficient.stats('coActors')
YIELD averageClusteringCoefficient, nodeCount
RETURN round(averageClusteringCoefficient, 4) AS average_clustering, nodeCount;

// ---------------------------------------------------------------------------
// K-core decomposition
// ---------------------------------------------------------------------------
// The k-core is the maximal subgraph where every node has degree at least k.
// A node's core value measures how deeply embedded it is - a good way to peel
// away the periphery and find the dense heart of a graph.

// Example 18: K-core
CALL gds.kcore.stream('coActors')
YIELD nodeId, coreValue
RETURN coreValue, count(*) AS nodes, collect(gds.util.asNode(nodeId).name)[0..8] AS sample
ORDER BY coreValue DESC;

// ---------------------------------------------------------------------------
// Modularity optimization and k-means
// ---------------------------------------------------------------------------

// Example 19: Modularity optimization - a single-level alternative to Louvain
CALL gds.modularityOptimization.stream('coActors', {relationshipWeightProperty: 'weight'})
YIELD nodeId, communityId
RETURN communityId, count(*) AS size
ORDER BY size DESC;

// Example 20: Measure the modularity of an EXISTING partition, e.g. one you
// assigned by hand or from a business attribute
CALL gds.louvain.mutate('coActors', {mutateProperty: 'community'})
YIELD communityCount RETURN communityCount;

CALL gds.modularity.stream('coActors', {communityProperty: 'community'})
YIELD communityId, modularity
RETURN communityId, round(modularity, 5) AS modularity
ORDER BY modularity DESC;

// ---------------------------------------------------------------------------
// Persisting and using communities
// ---------------------------------------------------------------------------

// Example 21: Write communities back to the database
CALL gds.louvain.write('coActors', {
  relationshipWeightProperty: 'weight',
  writeProperty: 'community'
})
YIELD communityCount, nodePropertiesWritten, modularity
RETURN communityCount, nodePropertiesWritten, round(modularity, 4) AS modularity;

// Example 22: Now query them with plain Cypher, joined to the rest of the graph
MATCH (p:Person)
WHERE p.community IS NOT NULL
WITH p.community AS community, collect(p) AS members
RETURN community,
       size(members) AS size,
       [m IN members | m.name][0..6] AS people,
       apoc.coll.toSet(apoc.coll.flatten(
         [m IN members | [(m)-[:ACTED_IN]->(mo:Movie)-[:IN_GENRE]->(g:Genre) | g.name]]
       )) AS genres
ORDER BY size DESC;

// Example 23: Cross-community relationships - the bridges between clusters
MATCH (a:Person)-[:ACTED_IN]->(m:Movie)<-[:ACTED_IN]-(b:Person)
WHERE a.community IS NOT NULL AND b.community IS NOT NULL
  AND a.community <> b.community AND elementId(a) < elementId(b)
RETURN a.name AS person_a, a.community AS community_a,
       b.name AS person_b, b.community AS community_b,
       m.title AS bridging_film
ORDER BY person_a, person_b;

// ---------------------------------------------------------------------------
// Choosing an algorithm
// ---------------------------------------------------------------------------
//   WCC          "is this one graph or several?" Run it first, always.
//   SCC          mutual reachability in a directed graph.
//   Louvain      general-purpose communities. Fast, hierarchical, stochastic.
//   Leiden       Louvain done properly - connected communities guaranteed.
//   Label prop   fastest, lowest quality, unstable.
//   Triangle /   local density and cliquiness.
//   clustering
//   K-core       peel the periphery, find the dense core.
//   Modularity   score a partition you already have.
//
// Remember: almost all of these need an UNDIRECTED projection. For repeatable
// output, Leiden takes randomSeed; Louvain and label propagation do not, so
// the only lever there is concurrency: 1.

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
MATCH (p:Person) REMOVE p.community RETURN count(p) AS properties_removed;

CALL gds.graph.list() YIELD graphName
CALL gds.graph.drop(graphName) YIELD graphName AS dropped
RETURN collect(dropped) AS dropped_projections;
