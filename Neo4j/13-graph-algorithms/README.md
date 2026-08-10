# Graph Algorithms (GDS)

The Graph Data Science library: centrality, community detection, path finding, similarity, and
embeddings.

## Prerequisites

The `graph-data-science` plugin (the tutorial container installs it) and
`00-setup/SampleDataset.cypher` loaded. Confirm with:

```cypher
RETURN gds.version();
```

If that fails, see the Troubleshooting section of `00-setup/README.md` - GDS versions are tied
tightly to Neo4j versions.

Every file drops its projections and removes any written property at the end.

## Topics Covered

1. **Graph Projections** - the in-memory model, orientation, execution modes
2. **Centrality** - degree, PageRank, betweenness, closeness, eigenvector, HITS
3. **Community Detection** - WCC, SCC, Louvain, Leiden, label propagation, triangles, k-core
4. **Path Finding and Similarity** - Dijkstra, Yen's, spanning tree, random walk, node similarity,
   KNN, FastRP, node2vec

## Files

- `GraphProjections.cypher` - native and Cypher projections, the four execution modes
- `Centrality.cypher` - every centrality measure, and how they disagree
- `CommunityDetection.cypher` - clustering and structural grouping
- `PathFindingAndSimilarity.cypher` - routing, similarity, embeddings

## Key Concepts

### Projections Are Snapshots

GDS algorithms never run against the live store. They run against a compressed, read-only,
in-memory **projection**. Three consequences:

1. Later database writes are **invisible** until you re-project
2. Projections cost memory and live until dropped or the server restarts
3. What you project defines what the algorithm computes - a missing relationship type simply does
   not exist as far as the algorithm is concerned

Forgetting `gds.graph.drop` is the usual cause of "GDS ran out of memory".

### Orientation Is the Most Important Choice

```cypher
{FOLLOWS: {orientation: 'NATURAL'}}     // as stored (default)
{FOLLOWS: {orientation: 'REVERSE'}}     // flipped
{FOLLOWS: {orientation: 'UNDIRECTED'}}  // both directions
```

**Louvain, Leiden, triangle counting, clustering coefficient, k-core, and most similarity
measures require `UNDIRECTED`.** Running them on a directed projection gives quietly wrong
answers. An undirected projection reports twice the relationship count - that is expected.

### Native vs Cypher Projection

| | Native | Cypher |
| --- | --- | --- |
| Speed | fast | slower to build |
| Selects | labels and types | any query result |
| Can project derived graphs | no | **yes** |

The Cypher projection is what lets you build a graph that does not exist in the store - a
co-actor graph derived from a two-hop pattern, or a bipartite graph collapsed onto one side.

```cypher
MATCH (a:Person)-[:ACTED_IN]->(m)<-[:ACTED_IN]-(b:Person)
WHERE elementId(a) < elementId(b)
WITH a, b, count(m) AS shared
WITH gds.graph.project('coActors', a, b,
  {relationshipProperties: {weight: shared}},
  {undirectedRelationshipTypes: ['*']}) AS g
RETURN g.graphName, g.nodeCount, g.relationshipCount
```

### The Four Execution Modes

| Mode | Does | Use for |
| --- | --- | --- |
| `stream` | returns rows | exploration |
| `stats` | returns summary only | cheap quality checks |
| `mutate` | writes into the **projection** | chaining algorithms |
| `write` | writes to the **database** | persisting results |

`mutate` is the one people miss: it lets algorithm B consume algorithm A's output without a round
trip through the store.

### Centrality: Which Measure?

| Measure | Answers | Cost |
| --- | --- | --- |
| Degree | immediate popularity/activity | trivial |
| PageRank | influence weighted by neighbours' influence | cheap |
| ArticleRank | PageRank, gentler on high-out-degree neighbours | cheap |
| Betweenness | who brokers between others | **O(V·E)** - sample it |
| Closeness | how quickly information reaches a node | moderate |
| Eigenvector | recursive importance, no damping | cheap |
| HITS | hubs vs authorities, two scores | cheap |

They frequently disagree, and the disagreement is informative: high betweenness with low degree
means a **bridge**, not a hub.

**Personalized PageRank** (`sourceNodes: [n]`) is the standard recommendation primitive -
"important relative to this node".

### Community Detection: Which Algorithm?

| Algorithm | Notes |
| --- | --- |
| WCC | "is this one graph or several?" **Run first, always** |
| SCC | mutual reachability, respects direction |
| Louvain | general-purpose, fast, hierarchical, **stochastic** |
| Leiden | Louvain done properly - guarantees connected communities |
| Label propagation | fastest, lowest quality, unstable |
| Triangle count / clustering coefficient | local density |
| K-core | peel the periphery, find the dense core |
| Modularity | score a partition you already have |

Louvain and Leiden are non-deterministic: community IDs change between runs and so sometimes does
the partition. Leiden accepts a `randomSeed`; `gds.louvain` does **not** (passing one raises
"Unexpected configuration key"), so there the only lever is `concurrency: 1`. Either way, **never
treat a community ID as a stable identifier**.

Modularity above roughly 0.3 suggests genuine community structure.

### Similarity

| Approach | Compares | Use when |
| --- | --- | --- |
| `gds.nodeSimilarity` | neighbourhoods (Jaccard/overlap) | bipartite graphs, collaborative filtering |
| `gds.knn` | node **properties** | large graphs, numeric attributes |
| `gds.fastRP` / `gds.node2vec` | structural embeddings | feeding a model or a vector index |
| `gds.similarity.*` functions | two vectors, in plain Cypher | ad-hoc comparison, no projection |

`nodeSimilarity` compares all pairs; `topK`, `similarityCutoff`, and `degreeCutoff` are what keep
it tractable.

### Embeddings

`fastRP` is the default: cheap, deterministic with a seed, and good enough. `node2vec` is slower
but captures neighbourhood structure differently. Write them back with `.write` and index them
with a vector index (chapter 8) to get structural nearest-neighbour search.

### Estimate Before You Run

Every algorithm and projection has an `.estimate` variant:

```cypher
CALL gds.pageRank.write.estimate('myGraph', {writeProperty: 'pr'})
YIELD requiredMemory, bytesMin, bytesMax
```

Run it before anything expensive on a large graph.

## Best Practices

1. Run WCC first on any unfamiliar graph - everything else depends on the answer
2. Project `UNDIRECTED` for community, triangle, and similarity algorithms
3. Drop projections when finished; they hold memory until you do
4. Use `.estimate` before running on a large graph
5. Use `mutate` to chain algorithms rather than round-tripping through the database
6. Set `randomSeed` and `concurrency: 1` when you need reproducible community results
7. Never persist a community ID as a stable identifier across runs
8. Sample betweenness (`samplingSize`) rather than computing it exactly at scale
9. Use a Cypher projection when the graph you want to analyse is derived, not stored
10. Combine algorithm output with graph queries - that combination is the reason to run this
    inside the database rather than in a notebook

## Next

[`../14-administration/`](../14-administration/) - databases, users, roles, backup, monitoring.
