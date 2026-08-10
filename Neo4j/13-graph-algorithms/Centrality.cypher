// Centrality Algorithms
// Which nodes matter, and in which sense. Degree, PageRank, betweenness,
// closeness, eigenvector, HITS, and article rank.
//
// Requires: GDS and 00-setup/SampleDataset.cypher
// Writes: creates and drops in-memory projections; one example writes a
// property to the database and removes it again.

// ---------------------------------------------------------------------------
// Projections used throughout this file
// ---------------------------------------------------------------------------
CALL gds.graph.project(
  'social',
  'User',
  {FOLLOWS: {orientation: 'NATURAL'}}
) YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;

CALL gds.graph.project(
  'socialUndirected',
  'User',
  {FOLLOWS: {orientation: 'UNDIRECTED'}}
) YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;

CALL gds.graph.project(
  'film',
  ['Person', 'Movie'],
  {ACTED_IN: {orientation: 'UNDIRECTED'}}
) YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;

// ---------------------------------------------------------------------------
// Degree centrality - "how many direct connections?"
// ---------------------------------------------------------------------------
// The cheapest measure, and often enough. In a directed graph, choose the
// orientation deliberately: NATURAL counts outgoing, REVERSE counts incoming.

// Example 1: Out-degree - who follows the most people
CALL gds.degree.stream('social')
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).name AS user, toInteger(score) AS following
ORDER BY following DESC, user;

// Example 2: In-degree - who has the most followers. Use the orientation
// override rather than building a second projection.
CALL gds.degree.stream('social', {orientation: 'REVERSE'})
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).name AS user, toInteger(score) AS followers
ORDER BY followers DESC, user;

// Example 3: Total degree, on the undirected projection
CALL gds.degree.stream('socialUndirected')
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).name AS user, toInteger(score) AS total_degree
ORDER BY total_degree DESC, user;

// Example 4: Degree in the film graph - the most prolific actors and the
// largest casts, in one measure
CALL gds.degree.stream('film')
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS n, score
RETURN labels(n)[0] AS type, coalesce(n.name, n.title) AS node, toInteger(score) AS degree
ORDER BY degree DESC, node
LIMIT 10;

// ---------------------------------------------------------------------------
// PageRank - "how important, weighted by who points at you?"
// ---------------------------------------------------------------------------
// A link from an important node is worth more than a link from an unimportant
// one. Direction matters: PageRank flows ALONG relationships, so on a FOLLOWS
// graph the score accrues to the people being followed.

// Example 5: PageRank on the social graph
CALL gds.pageRank.stream('social')
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).name AS user, round(score, 4) AS pagerank
ORDER BY pagerank DESC;

// Example 6: Tuning. dampingFactor is the probability of following a link
// rather than jumping randomly (0.85 is the classic value); more iterations
// and a smaller tolerance mean a more converged result.
CALL gds.pageRank.stream('social', {
  dampingFactor: 0.85,
  maxIterations: 30,
  tolerance: 0.0000001
})
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).name AS user, round(score, 4) AS pagerank
ORDER BY pagerank DESC;

// Example 7: Personalized PageRank - bias the random jumps towards a set of
// source nodes. This is the standard recommendation primitive: "important
// relative to alice".
MATCH (source:User {name: 'alice'})
CALL gds.pageRank.stream('social', {sourceNodes: [source]})
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).name AS user, round(score, 5) AS relevance_to_alice
ORDER BY relevance_to_alice DESC;

// Example 8: PageRank on the film graph, finding the structurally central
// people and films together
CALL gds.pageRank.stream('film')
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS n, score
RETURN labels(n)[0] AS type, coalesce(n.name, n.title) AS node, round(score, 4) AS pagerank
ORDER BY pagerank DESC
LIMIT 10;

// Example 9: Weighted PageRank. The relationship property must have been
// projected - see GraphProjections.cypher Example 7.
CALL gds.graph.project(
  'weightedRatings',
  ['User', 'Movie'],
  {RATED: {orientation: 'NATURAL', properties: 'stars'}}
) YIELD graphName RETURN graphName;

CALL gds.pageRank.stream('weightedRatings', {relationshipWeightProperty: 'stars'})
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS n, score
WHERE n:Movie
RETURN n.title AS movie, round(score, 4) AS weighted_pagerank
ORDER BY weighted_pagerank DESC
LIMIT 8;

// Example 10: ArticleRank - a PageRank variant that penalizes links from
// nodes with many outgoing edges less harshly. Often better for citation-like
// graphs.
CALL gds.articleRank.stream('social')
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).name AS user, round(score, 4) AS articlerank
ORDER BY articlerank DESC;

// ---------------------------------------------------------------------------
// Betweenness centrality - "who sits on the paths between others?"
// ---------------------------------------------------------------------------
// Counts how often a node lies on the shortest path between two other nodes.
// High betweenness means a broker or a bottleneck - removing that node
// disconnects parts of the graph.

// Example 11: Betweenness on the social graph
CALL gds.betweenness.stream('socialUndirected')
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).name AS user, round(score, 3) AS betweenness
ORDER BY betweenness DESC;

// Example 12: Betweenness in the film graph identifies the actors who bridge
// otherwise separate parts of the industry
CALL gds.betweenness.stream('film')
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS n, score
WHERE n:Person AND score > 0
RETURN n.name AS person, round(score, 2) AS betweenness
ORDER BY betweenness DESC
LIMIT 10;

// Example 13: Betweenness is O(V*E) exactly, which is impractical on large
// graphs. samplingSize approximates it from a subset of source nodes.
CALL gds.betweenness.stream('film', {samplingSize: 20, samplingSeed: 42})
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS n, score
WHERE score > 0
RETURN coalesce(n.name, n.title) AS node, round(score, 2) AS approx_betweenness
ORDER BY approx_betweenness DESC
LIMIT 10;

// ---------------------------------------------------------------------------
// Closeness centrality - "how near is everyone else?"
// ---------------------------------------------------------------------------
// The inverse of the average shortest-path distance to all other nodes. High
// closeness means information reaches this node quickly.

// Example 14: Closeness
CALL gds.closeness.stream('socialUndirected')
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).name AS user, round(score, 4) AS closeness
ORDER BY closeness DESC;

// Example 15: Closeness in the film graph
CALL gds.closeness.stream('film')
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS n, score
WHERE n:Person
RETURN n.name AS person, round(score, 4) AS closeness
ORDER BY closeness DESC
LIMIT 10;

// Note: closeness is only meaningful within a connected component. On a
// disconnected graph, compare nodes within the same component.

// ---------------------------------------------------------------------------
// Eigenvector centrality and HITS
// ---------------------------------------------------------------------------

// Example 16: Eigenvector centrality - like PageRank without the damping
// factor. Scores are recursive: important nodes are those connected to other
// important nodes.
CALL gds.eigenvector.stream('socialUndirected', {maxIterations: 30})
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).name AS user, round(score, 4) AS eigenvector
ORDER BY eigenvector DESC;

// Example 17: HITS gives two scores. A good HUB points at many good
// authorities; a good AUTHORITY is pointed at by many good hubs. On a social
// graph, hubs are curators and authorities are the people worth following.
CALL gds.hits.stream('social', {hitsIterations: 20})
YIELD nodeId, values
RETURN gds.util.asNode(nodeId).name AS user,
       round(values.auth, 4) AS authority,
       round(values.hub, 4)  AS hub
ORDER BY authority DESC;

// ---------------------------------------------------------------------------
// Comparing measures
// ---------------------------------------------------------------------------
// Different centralities answer different questions and frequently disagree.
// That disagreement is informative: a node with high betweenness but low
// degree is a bridge, not a hub.

// Example 18: All four side by side, using mutate so each result feeds the
// next without touching the database
CALL gds.degree.mutate('socialUndirected', {mutateProperty: 'deg'})
YIELD nodePropertiesWritten RETURN nodePropertiesWritten;

CALL gds.pageRank.mutate('socialUndirected', {mutateProperty: 'pr'})
YIELD nodePropertiesWritten RETURN nodePropertiesWritten;

CALL gds.betweenness.mutate('socialUndirected', {mutateProperty: 'btw'})
YIELD nodePropertiesWritten RETURN nodePropertiesWritten;

CALL gds.closeness.mutate('socialUndirected', {mutateProperty: 'cls'})
YIELD nodePropertiesWritten RETURN nodePropertiesWritten;

CALL gds.graph.nodeProperties.stream('socialUndirected', ['deg', 'pr', 'btw', 'cls'])
YIELD nodeId, nodeProperty, propertyValue
WITH gds.util.asNode(nodeId).name AS user, nodeProperty, propertyValue
WITH user, apoc.map.fromLists(collect(nodeProperty), collect(propertyValue)) AS scores
RETURN user,
       toInteger(scores.deg) AS degree,
       round(scores.pr, 3)   AS pagerank,
       round(scores.btw, 2)  AS betweenness,
       round(scores.cls, 3)  AS closeness
ORDER BY pagerank DESC;

// ---------------------------------------------------------------------------
// Persisting a score
// ---------------------------------------------------------------------------

// Example 19: write mode puts the result on the real nodes, so ordinary Cypher
// queries can use it
CALL gds.pageRank.write('social', {writeProperty: 'influence'})
YIELD nodePropertiesWritten, ranIterations
RETURN nodePropertiesWritten, ranIterations;

MATCH (u:User)-[:FOLLOWS]->(other:User)
RETURN u.name AS user,
       round(u.influence, 4) AS influence,
       collect(other.name) AS follows
ORDER BY influence DESC;

// Example 20: Combine an algorithm score with a graph query - the reason to
// keep this in the database rather than exporting to a notebook
CALL gds.pageRank.stream('social')
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS u, score
MATCH (u)-[r:RATED]->(m:Movie)
WHERE r.stars >= 4
RETURN m.title AS movie,
       round(sum(score), 4) AS endorsement_weight,
       count(u) AS endorsers
ORDER BY endorsement_weight DESC
LIMIT 8;

// ---------------------------------------------------------------------------
// Choosing a centrality measure
// ---------------------------------------------------------------------------
//   Degree        immediate popularity or activity. Cheap. Start here.
//   PageRank      influence weighted by the influence of your neighbours.
//                 Directed. The general-purpose default.
//   ArticleRank   PageRank variant, gentler on high-out-degree neighbours.
//   Betweenness   brokers and bottlenecks. Expensive - sample it.
//   Closeness     how fast information reaches a node. Per-component.
//   Eigenvector   recursive importance, no damping. Sensitive to hubs.
//   HITS          two-sided: hubs vs authorities. Good for citation graphs.

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
MATCH (u:User) REMOVE u.influence RETURN count(u) AS properties_removed;

CALL gds.graph.list() YIELD graphName
CALL gds.graph.drop(graphName) YIELD graphName AS dropped
RETURN collect(dropped) AS dropped_projections;
