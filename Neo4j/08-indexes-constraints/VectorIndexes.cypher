// Vector Indexes
// Approximate nearest-neighbour search over embeddings. The feature that makes
// Neo4j usable as a vector store for RAG, with the graph still attached.
//
// Requires: Neo4j 5.13+ (5.18+ for the CREATE VECTOR INDEX syntax used here)
// Writes: creates :Demo nodes with embeddings and a vector index; cleans up.

// ---------------------------------------------------------------------------
// The idea
// ---------------------------------------------------------------------------
// An embedding is a LIST<FLOAT> produced by a model. Similar texts get similar
// vectors, so "find the most similar documents" becomes "find the nearest
// vectors". A vector index makes that search approximate and fast (HNSW)
// instead of exact and linear.
//
// The reason to do it inside a graph database rather than a dedicated vector
// store: after you find the nearest chunks, you can traverse from them.

// ---------------------------------------------------------------------------
// Creating an index
// ---------------------------------------------------------------------------

// Example 1: Create a vector index. Dimensions must match your model exactly:
//   OpenAI text-embedding-3-small   1536
//   OpenAI text-embedding-3-large   3072
//   Cohere embed-english-v3.0       1024
//   all-MiniLM-L6-v2                384
// This tutorial uses 4 dimensions so the vectors are readable.
CREATE VECTOR INDEX demoChunkEmbedding IF NOT EXISTS
FOR (c:DemoChunk) ON (c.embedding)
OPTIONS {indexConfig: {
  `vector.dimensions`: 4,
  `vector.similarity_function`: 'cosine'
}};

CALL db.awaitIndexes(60);

// Example 2: Inspect it
SHOW INDEXES
YIELD name, type, entityType, labelsOrTypes, properties, options
WHERE type = 'VECTOR'
RETURN name, entityType, labelsOrTypes, properties, options;

// ---------------------------------------------------------------------------
// Similarity functions
// ---------------------------------------------------------------------------
//   'cosine'     angle between vectors, magnitude-independent. The default
//                choice for text embeddings.
//   'euclidean'  straight-line distance. Use when magnitude carries meaning.
//
// Both are reported as a similarity in [0, 1] by the query procedure, higher
// being more similar - so you compare them the same way regardless.

// ---------------------------------------------------------------------------
// Storing embeddings
// ---------------------------------------------------------------------------

// Example 3: Create nodes with embeddings. In real use these come from an
// embedding model; here they are hand-written so the geometry is visible.
CREATE (:DemoChunk {id: 1, text: 'A hacker discovers reality is a simulation',
                    embedding: [0.9, 0.1, 0.1, 0.2], source: 'The Matrix'}),
       (:DemoChunk {id: 2, text: 'Rebels fight machines inside a virtual world',
                    embedding: [0.85, 0.15, 0.15, 0.25], source: 'The Matrix Reloaded'}),
       (:DemoChunk {id: 3, text: 'An astronaut crew survives a failed moon mission',
                    embedding: [0.1, 0.9, 0.2, 0.1], source: 'Apollo 13'}),
       (:DemoChunk {id: 4, text: 'A stranded man survives alone on an island',
                    embedding: [0.15, 0.8, 0.25, 0.15], source: 'Cast Away'}),
       (:DemoChunk {id: 5, text: 'Two people fall in love over email',
                    embedding: [0.1, 0.2, 0.9, 0.3], source: "You've Got Mail"}),
       (:DemoChunk {id: 6, text: 'A sports agent rebuilds his career and his life',
                    embedding: [0.2, 0.25, 0.85, 0.2], source: 'Jerry Maguire'});

// Example 4: The setter procedure validates dimensions and type, which a plain
// SET does not. Prefer it when writing embeddings.
MATCH (c:DemoChunk {id: 1})
CALL db.create.setNodeVectorProperty(c, 'embedding', [0.9, 0.1, 0.1, 0.2]);

MATCH (c:DemoChunk) RETURN c.id, c.source, c.embedding ORDER BY c.id;

// ---------------------------------------------------------------------------
// Querying
// ---------------------------------------------------------------------------

// Example 5: k-nearest neighbours. The query vector would come from embedding
// the user's question with the SAME model used for the stored vectors.
CALL db.index.vector.queryNodes('demoChunkEmbedding', 3, [0.88, 0.12, 0.12, 0.22])
YIELD node, score
RETURN node.source AS source, node.text AS text, round(score, 4) AS similarity
ORDER BY score DESC;

// Example 6: A different query vector lands in a different neighbourhood
CALL db.index.vector.queryNodes('demoChunkEmbedding', 3, [0.12, 0.85, 0.22, 0.12])
YIELD node, score
RETURN node.source, node.text, round(score, 4) AS similarity
ORDER BY score DESC;

// Example 7: Threshold the results. Absolute cosine scores are model-specific,
// so calibrate the cutoff against your own data.
CALL db.index.vector.queryNodes('demoChunkEmbedding', 6, [0.1, 0.2, 0.9, 0.3])
YIELD node, score
WHERE score > 0.9
RETURN node.source, round(score, 4) AS similarity
ORDER BY score DESC;

// Example 8: Similarity without an index, for ad-hoc comparisons
MATCH (a:DemoChunk {id: 1}), (b:DemoChunk)
WHERE a <> b
RETURN b.source AS compared_to,
       round(vector.similarity.cosine(a.embedding, b.embedding), 4) AS cosine,
       round(vector.similarity.euclidean(a.embedding, b.embedding), 4) AS euclidean
ORDER BY cosine DESC;

// ---------------------------------------------------------------------------
// The graph part - what a pure vector store cannot do
// ---------------------------------------------------------------------------

// Example 9: Link chunks to the real graph, then traverse from the search hits
MATCH (c:DemoChunk), (m:Movie {title: c.source})
MERGE (c)-[:ABOUT]->(m);

CALL db.index.vector.queryNodes('demoChunkEmbedding', 3, [0.88, 0.12, 0.12, 0.22])
YIELD node, score
MATCH (node)-[:ABOUT]->(m:Movie)
OPTIONAL MATCH (m)<-[:ACTED_IN]-(p:Person)
RETURN node.text AS chunk,
       round(score, 4) AS similarity,
       m.title AS movie,
       m.released AS year,
       collect(p.name)[0..3] AS some_cast
ORDER BY similarity DESC;

// Example 10: GraphRAG in miniature - retrieve by vector, then expand along
// relationships to build the context the model actually needs
CALL db.index.vector.queryNodes('demoChunkEmbedding', 2, [0.88, 0.12, 0.12, 0.22])
YIELD node, score
MATCH (node)-[:ABOUT]->(m:Movie)
RETURN m.title AS anchor,
       round(score, 3) AS relevance,
       [(m)-[:IN_GENRE]->(g:Genre) | g.name] AS genres,
       [(m)<-[:DIRECTED]-(d:Person) | d.name] AS directors,
       [(m)<-[:ACTED_IN]-(p:Person) | p.name] AS cast,
       [(m)-[:PRODUCED_BY]->(s:Studio) | s.name] AS studio
ORDER BY relevance DESC;

// Example 11: Pre-filter by a graph predicate, then rank by similarity. Note
// the index returns k results BEFORE the filter, so ask for more than you need.
CALL db.index.vector.queryNodes('demoChunkEmbedding', 6, [0.5, 0.5, 0.3, 0.2])
YIELD node, score
MATCH (node)-[:ABOUT]->(m:Movie)
WHERE m.released >= 2000
RETURN node.text, m.title, m.released, round(score, 4) AS similarity
ORDER BY similarity DESC
LIMIT 3;

// Example 12: Hybrid search - combine vector similarity with full-text
// relevance. This usually beats either signal alone.
CREATE FULLTEXT INDEX demoChunkText IF NOT EXISTS
FOR (c:DemoChunk) ON EACH [c.text];

CALL db.awaitIndexes(60);

CALL () {
  CALL db.index.vector.queryNodes('demoChunkEmbedding', 4, [0.88, 0.12, 0.12, 0.22])
  YIELD node, score
  RETURN node, score * 1.0 AS weighted, 'vector' AS channel
  UNION
  CALL db.index.fulltext.queryNodes('demoChunkText', 'simulation OR virtual')
  YIELD node, score
  RETURN node, score * 0.3 AS weighted, 'text' AS channel
}
RETURN node.source AS source,
       node.text AS text,
       round(sum(weighted), 4) AS combined_score,
       collect(channel) AS matched_by
ORDER BY combined_score DESC;

// ---------------------------------------------------------------------------
// Generating embeddings
// ---------------------------------------------------------------------------
// In production, embeddings are generated by your application and written as a
// parameter. APOC can also call an embedding API directly:
//
//   CALL apoc.ml.openai.embedding(
//     ['A hacker discovers reality is a simulation'],
//     $openaiApiKey,
//     {model: 'text-embedding-3-small'}
//   ) YIELD index, text, embedding
//   RETURN index, embedding;
//
// The driver-side shape is the usual UNWIND batch:
//
//   UNWIND $rows AS row
//   MATCH (c:Chunk {id: row.id})
//   CALL db.create.setNodeVectorProperty(c, 'embedding', row.embedding);
//
// Rules:
//   - use the SAME model for indexing and querying, always
//   - the index dimensions must match the model exactly
//   - re-embed everything if you change models; mixed vectors are meaningless

// ---------------------------------------------------------------------------
// Relationship vector indexes (Neo4j 5.18+)
// ---------------------------------------------------------------------------
//   CREATE VECTOR INDEX relEmbedding FOR ()-[r:MENTIONS]-() ON (r.embedding)
//   OPTIONS {indexConfig: {
//     `vector.dimensions`: 1536,
//     `vector.similarity_function`: 'cosine'
//   }};
//
//   CALL db.index.vector.queryRelationships('relEmbedding', 5, $queryVector)
//   YIELD relationship, score RETURN relationship, score;

// ---------------------------------------------------------------------------
// Tuning and limits
// ---------------------------------------------------------------------------
// - The index is HNSW: approximate. Recall is high but not guaranteed 100%.
// - `vector.hnsw.m` and `vector.hnsw.ef_construction` trade build time and
//   memory against recall. The defaults are sensible; measure before changing.
// - Vector indexes are memory-hungry. Budget roughly
//   dimensions x 4 bytes x nodes, plus graph overhead.
// - Maximum 4096 dimensions.
// - k is applied by the index BEFORE any downstream WHERE, so over-fetch when
//   you intend to filter.

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
DROP INDEX demoChunkEmbedding IF EXISTS;
DROP INDEX demoChunkText IF EXISTS;

MATCH (c:DemoChunk) DETACH DELETE c;

MATCH (c:DemoChunk) RETURN count(c) AS chunks_remaining;
