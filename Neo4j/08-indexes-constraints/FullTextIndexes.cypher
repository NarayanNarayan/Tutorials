// Full-Text Indexes
// Lucene-backed search: tokenization, analyzers, scoring, fuzzy and boolean
// queries. Everything CONTAINS cannot do.
//
// Requires: 00-setup/SampleDataset.cypher
// Writes: creates and drops full-text indexes. No graph data is modified.

// ---------------------------------------------------------------------------
// Why full text
// ---------------------------------------------------------------------------
//   CONTAINS / STARTS WITH        substring matching, case-sensitive, no ranking
//   =~ regex                      flexible, never indexed, always a scan
//   full-text index               tokenized, case-folded, stemmed, RANKED,
//                                 multi-property, fuzzy, boolean
//
// Use full text whenever a human is typing the query.

// ---------------------------------------------------------------------------
// Creating an index
// ---------------------------------------------------------------------------

// Example 1: One label, several properties. ON EACH means each listed property
// is indexed and searchable.
CREATE FULLTEXT INDEX movieSearch IF NOT EXISTS
FOR (m:Movie) ON EACH [m.title, m.tagline];

CALL db.awaitIndexes(60);

// Example 2: Several labels in one index - search across node types at once
CREATE FULLTEXT INDEX entitySearch IF NOT EXISTS
FOR (n:Movie|Person|Studio|Genre) ON EACH [n.title, n.name];

CALL db.awaitIndexes(60);

// Example 3: A relationship full-text index
CREATE FULLTEXT INDEX roleSearch IF NOT EXISTS
FOR ()-[r:ACTED_IN]-() ON EACH [r.roles];

CALL db.awaitIndexes(60);

// Example 4: Inspect
SHOW INDEXES
YIELD name, type, entityType, labelsOrTypes, properties, options
WHERE type = 'FULLTEXT'
RETURN name, entityType, labelsOrTypes, properties, options;

// ---------------------------------------------------------------------------
// Querying
// ---------------------------------------------------------------------------

// Example 5: The basic query. Note it is case-insensitive by default, which
// CONTAINS is not.
CALL db.index.fulltext.queryNodes('movieSearch', 'matrix')
YIELD node, score
RETURN node.title AS title, round(score, 4) AS score
ORDER BY score DESC;

// Example 6: Multi-word queries are OR by default, and scoring rewards
// documents matching more terms
CALL db.index.fulltext.queryNodes('movieSearch', 'free your mind')
YIELD node, score
RETURN node.title, node.tagline, round(score, 4) AS score
ORDER BY score DESC
LIMIT 5;

// Example 7: Limit the result set
CALL db.index.fulltext.queryNodes('entitySearch', 'tom', {limit: 5})
YIELD node, score
RETURN labels(node) AS labels, coalesce(node.name, node.title) AS match,
       round(score, 4) AS score
ORDER BY score DESC;

// Example 8: Relationship search
CALL db.index.fulltext.queryRelationships('roleSearch', 'agent')
YIELD relationship, score
RETURN startNode(relationship).name AS actor,
       endNode(relationship).title AS movie,
       relationship.roles AS roles,
       round(score, 4) AS score
ORDER BY score DESC;

// ---------------------------------------------------------------------------
// Lucene query syntax
// ---------------------------------------------------------------------------

// Example 9: Boolean operators. AND, OR, NOT must be uppercase.
CALL db.index.fulltext.queryNodes('movieSearch', 'matrix AND reloaded')
YIELD node, score RETURN node.title, round(score, 4) AS score;

CALL db.index.fulltext.queryNodes('movieSearch', 'matrix OR gun')
YIELD node, score RETURN node.title, round(score, 4) AS score ORDER BY score DESC;

CALL db.index.fulltext.queryNodes('movieSearch', 'matrix NOT reloaded')
YIELD node, score RETURN node.title, round(score, 4) AS score ORDER BY score DESC;

// Example 10: Required and prohibited terms with + and -
CALL db.index.fulltext.queryNodes('movieSearch', '+matrix -revolutions')
YIELD node, score RETURN node.title, round(score, 4) AS score ORDER BY score DESC;

// Example 11: Phrase search - quoted terms must appear adjacent and in order
CALL db.index.fulltext.queryNodes('movieSearch', '"free your mind"')
YIELD node, score RETURN node.title, node.tagline, round(score, 4) AS score;

// Example 12: Wildcards. A leading wildcard is supported but slow.
CALL db.index.fulltext.queryNodes('movieSearch', 'matr*')
YIELD node, score RETURN node.title, round(score, 4) AS score ORDER BY score DESC;

CALL db.index.fulltext.queryNodes('movieSearch', 'ma?rix')
YIELD node, score RETURN node.title, round(score, 4) AS score;

// Example 13: Fuzzy search with ~ - tolerates typos. An optional number sets
// the edit distance (default 2, max 2).
CALL db.index.fulltext.queryNodes('movieSearch', 'matriks~')
YIELD node, score RETURN node.title, round(score, 4) AS score ORDER BY score DESC;

CALL db.index.fulltext.queryNodes('entitySearch', 'keanu~1')
YIELD node, score RETURN coalesce(node.name, node.title) AS match, round(score, 4) AS score;

// Example 14: Field-scoped queries - restrict a term to one property
CALL db.index.fulltext.queryNodes('movieSearch', 'title:matrix')
YIELD node, score RETURN node.title, round(score, 4) AS score ORDER BY score DESC;

CALL db.index.fulltext.queryNodes('movieSearch', 'tagline:mind')
YIELD node, score RETURN node.title, node.tagline, round(score, 4) AS score;

CALL db.index.fulltext.queryNodes('movieSearch', 'title:matrix AND tagline:mind')
YIELD node, score RETURN node.title, node.tagline, round(score, 4) AS score;

// Example 15: Boosting - ^ weights a term
CALL db.index.fulltext.queryNodes('movieSearch', 'title:matrix^3 OR tagline:end')
YIELD node, score RETURN node.title, round(score, 4) AS score ORDER BY score DESC;

// Example 16: Proximity - terms within N words of each other
CALL db.index.fulltext.queryNodes('movieSearch', '"beginning end"~5')
YIELD node, score RETURN node.title, node.tagline, round(score, 4) AS score;

// Example 17: Escaping. Lucene special characters are
//   + - && || ! ( ) { } [ ] ^ " ~ * ? : \ /
// Escape them with a backslash, which needs doubling in a Cypher string.
CALL db.index.fulltext.queryNodes('entitySearch', 'Cuba Gooding Jr\\.')
YIELD node, score RETURN coalesce(node.name, node.title) AS match, round(score, 4) AS score;

// ---------------------------------------------------------------------------
// Combining with graph traversal
// ---------------------------------------------------------------------------
// This is the real reason to keep search inside the graph database: the search
// result is a node you can immediately traverse from.

// Example 18: Search, then expand
CALL db.index.fulltext.queryNodes('movieSearch', 'matrix')
YIELD node AS m, score
MATCH (m)<-[:ACTED_IN]-(p:Person)
RETURN m.title AS movie, round(score, 3) AS relevance, collect(p.name) AS cast
ORDER BY relevance DESC;

// Example 19: Search, traverse, and re-rank by a graph property
CALL db.index.fulltext.queryNodes('entitySearch', 'tom OR keanu')
YIELD node AS p, score
WHERE p:Person
MATCH (p)-[:ACTED_IN]->(m:Movie)
WITH p, score, count(m) AS films, sum(m.revenue) AS totalRevenue
RETURN p.name AS person,
       round(score, 3) AS text_score,
       films,
       totalRevenue,
       round(score * log(1 + films), 3) AS combined_rank
ORDER BY combined_rank DESC;

// Example 20: Search filtered by a graph condition
CALL db.index.fulltext.queryNodes('movieSearch', 'the')
YIELD node AS m, score
WHERE EXISTS { (m)-[:IN_GENRE]->(:Genre {name: 'Sci-Fi'}) }
RETURN m.title, round(score, 3) AS score
ORDER BY score DESC;

// ---------------------------------------------------------------------------
// Analyzers
// ---------------------------------------------------------------------------
// The analyzer decides how text is split into tokens and normalized. Choose it
// at creation time; changing it means recreating the index.

// Example 21: List the available analyzers
CALL db.index.fulltext.listAvailableAnalyzers()
YIELD analyzer, description, stopwords
RETURN analyzer, description
ORDER BY analyzer;

// Example 22: A language-specific analyzer applies that language's stemming
// and stop words.
//
// Note the property list: this index covers [m.tagline] alone, not
// [m.title, m.tagline]. IF NOT EXISTS matches an index by its *schema* - the
// label and property list - not by its name. `movieSearch` above already
// covers [m.title, m.tagline], so creating a second index over exactly that
// schema would be silently skipped and every query naming it would then fail
// with "no such fulltext schema index".
CREATE FULLTEXT INDEX movieSearchEnglish IF NOT EXISTS
FOR (m:Movie) ON EACH [m.tagline]
OPTIONS {indexConfig: {`fulltext.analyzer`: 'english'}};

CALL db.awaitIndexes(60);

// Stemming means 'beginning' also matches 'begin', 'begins', 'began'
CALL db.index.fulltext.queryNodes('movieSearchEnglish', 'beginnings')
YIELD node, score RETURN node.title, node.tagline, round(score, 4) AS score;

// Example 23: The keyword analyzer treats the whole value as a single token -
// useful for identifiers and codes where you want exact, unsplit matching
CREATE FULLTEXT INDEX titleExact IF NOT EXISTS
FOR (m:Movie) ON EACH [m.title]
OPTIONS {indexConfig: {`fulltext.analyzer`: 'keyword'}};

CALL db.awaitIndexes(60);

CALL db.index.fulltext.queryNodes('titleExact', '"The Matrix"')
YIELD node, score RETURN node.title, round(score, 4) AS score;

// Example 24: eventually_consistent trades read freshness for write speed -
// writes do not block on index updates
//
//   CREATE FULLTEXT INDEX fastWrites FOR (m:Movie) ON EACH [m.title]
//   OPTIONS {indexConfig: {
//     `fulltext.analyzer`: 'standard-no-stop-words',
//     `fulltext.eventually_consistent`: true
//   }};

// Example 25: Common analyzer choices
//   standard                  default; lowercases, splits on non-letters,
//                             removes English stop words
//   standard-no-stop-words    same, but keeps 'the', 'a', 'of'
//   simple                    lowercases, splits on non-letters, no stop words
//   keyword                   whole value as one token - exact matching
//   whitespace                splits on whitespace only, preserves case
//   english / german / french / ... language-specific stemming and stop words
//   url_or_email              tokenizes URLs and email addresses sensibly
//   classic                   Lucene's classic analyzer

// ---------------------------------------------------------------------------
// Scoring
// ---------------------------------------------------------------------------
// The score is Lucene's BM25 relevance. It is comparable WITHIN one result set
// and meaningless across queries - do not threshold on an absolute value.

// Example 26: Normalize scores against the top hit if you need a percentage
CALL db.index.fulltext.queryNodes('entitySearch', 'matrix OR keanu')
YIELD node, score
WITH collect({node: node, score: score}) AS hits
WITH hits, head(hits).score AS topScore
UNWIND hits AS hit
RETURN coalesce(hit.node.name, hit.node.title) AS match,
       round(hit.score, 3) AS raw_score,
       round(100.0 * hit.score / topScore, 1) AS pct_of_best
ORDER BY raw_score DESC;

// ---------------------------------------------------------------------------
// Limitations
// ---------------------------------------------------------------------------
// - Full-text indexes are not used automatically; you must CALL the procedure
// - They cannot serve ORDER BY on a property, only relevance order
// - A node is only indexed if it has at least one of the listed properties
// - Reindexing after an analyzer change means dropping and recreating
// - There is no highlighting or snippet extraction

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
DROP INDEX movieSearch IF EXISTS;
DROP INDEX entitySearch IF EXISTS;
DROP INDEX roleSearch IF EXISTS;
DROP INDEX movieSearchEnglish IF EXISTS;
DROP INDEX titleExact IF EXISTS;

SHOW INDEXES YIELD name, type WHERE type = 'FULLTEXT' RETURN collect(name) AS remaining;
