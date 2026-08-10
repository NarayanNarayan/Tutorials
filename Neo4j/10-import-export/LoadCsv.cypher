// LOAD CSV
// The built-in CSV importer: file locations, headers, typing, batching, and
// data cleaning.
//
// Requires: the CSVs in 00-setup/import/, which docker-compose mounts at
// /import inside the container.
// Writes: creates :Imported* nodes and deletes them at the end.

// ---------------------------------------------------------------------------
// Where files come from
// ---------------------------------------------------------------------------
// `file:///name.csv` resolves against the server's import directory, which the
// tutorial container maps to Neo4j/00-setup/import on your host. Anything you
// drop there is loadable immediately - no restart needed.
//
// HTTP(S) URLs also work if `dbms.security.allow_csv_import_from_file_urls`
// and outbound network access permit it.

// Example 1: Look at the raw rows before importing anything. Always do this
// first - it costs nothing and tells you what you are dealing with.
LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row
RETURN row LIMIT 3;

// Example 2: Count the rows and check the header names
LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row
RETURN count(*) AS rows, keys(row)[0..10] AS columns
LIMIT 1;

// Example 3: Without WITH HEADERS you get positional lists instead of maps
LOAD CSV FROM 'file:///movies.csv' AS row
RETURN row[0] AS col0, row[1] AS col1, size(row) AS columns
LIMIT 3;

// ---------------------------------------------------------------------------
// Everything is a string
// ---------------------------------------------------------------------------
// LOAD CSV reads every field as a STRING (or null for an empty field). You
// must convert explicitly, or you will silently store numbers as text.

// Example 4: The wrong way - released is now the string '1999'
LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row
RETURN row.title, row.released, valueType(row.released) AS type
LIMIT 3;

// Example 5: The right way
LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row
RETURN row.title,
       toInteger(row.released) AS released,
       toInteger(row.budget)   AS budget,
       toFloat(row.runtime)    AS runtime,
       valueType(toInteger(row.released)) AS type
LIMIT 3;

// ---------------------------------------------------------------------------
// A complete import
// ---------------------------------------------------------------------------

// Example 6: Constraints FIRST. Without them, every MERGE below is a full
// label scan and the import degrades quadratically.
CREATE CONSTRAINT imported_movie_id IF NOT EXISTS
FOR (m:ImportedMovie) REQUIRE m.movieId IS UNIQUE;

CREATE CONSTRAINT imported_person_id IF NOT EXISTS
FOR (p:ImportedPerson) REQUIRE p.personId IS UNIQUE;

CREATE CONSTRAINT imported_genre_name IF NOT EXISTS
FOR (g:ImportedGenre) REQUIRE g.name IS UNIQUE;

CALL db.awaitIndexes(60);

// Example 7: Load the nodes
LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row
MERGE (m:ImportedMovie {movieId: toInteger(row.movieId)})
  SET m.title    = row.title,
      m.released = toInteger(row.released),
      m.budget   = toInteger(row.budget),
      m.revenue  = toInteger(row.revenue),
      m.runtime  = toInteger(row.runtime);

LOAD CSV WITH HEADERS FROM 'file:///people.csv' AS row
MERGE (p:ImportedPerson {personId: toInteger(row.personId)})
  SET p.name = row.name,
      p.born = toInteger(row.born),
      p.primaryRole = row.role;

MATCH (m:ImportedMovie) RETURN count(m) AS movies;
MATCH (p:ImportedPerson) RETURN count(p) AS people;

// Example 8: Split a multi-value column into related nodes
LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row
WITH toInteger(row.movieId) AS movieId, split(row.genres, '|') AS genres
MATCH (m:ImportedMovie {movieId: movieId})
UNWIND genres AS genreName
MERGE (g:ImportedGenre {name: trim(genreName)})
MERGE (m)-[:IN_GENRE]->(g);

MATCH (g:ImportedGenre)<-[:IN_GENRE]-(m:ImportedMovie)
RETURN g.name AS genre, count(m) AS films
ORDER BY films DESC;

// Example 9: Load relationships from a join file. Note MATCH rather than
// MERGE for the endpoints - a bad id should skip the row, not invent a node.
LOAD CSV WITH HEADERS FROM 'file:///roles.csv' AS row
MATCH (p:ImportedPerson {personId: toInteger(row.personId)})
MATCH (m:ImportedMovie  {movieId:  toInteger(row.movieId)})
WITH p, m, row
WHERE row.relType = 'ACTED_IN'
MERGE (p)-[r:ACTED_IN]->(m)
  SET r.character = row.character,
      r.billing   = toInteger(row.billing);

LOAD CSV WITH HEADERS FROM 'file:///roles.csv' AS row
MATCH (p:ImportedPerson {personId: toInteger(row.personId)})
MATCH (m:ImportedMovie  {movieId:  toInteger(row.movieId)})
WITH p, m, row
WHERE row.relType = 'DIRECTED'
MERGE (p)-[:DIRECTED]->(m);

MATCH (:ImportedPerson)-[r]->(:ImportedMovie)
RETURN type(r) AS relationship, count(*) AS count
ORDER BY count DESC;

// Example 10: Temporal values from strings
LOAD CSV WITH HEADERS FROM 'file:///ratings.csv' AS row
MERGE (u:ImportedUser {name: row.userName})
WITH u, row
MATCH (m:ImportedMovie {movieId: toInteger(row.movieId)})
MERGE (u)-[r:RATED]->(m)
  SET r.stars = toInteger(row.stars),
      r.at    = datetime(row.ratedAt);

MATCH (u:ImportedUser)-[r:RATED]->(m:ImportedMovie)
RETURN u.name, m.title, r.stars, r.at
ORDER BY r.at
LIMIT 5;

// ---------------------------------------------------------------------------
// Batching with CALL IN TRANSACTIONS
// ---------------------------------------------------------------------------
// A single LOAD CSV runs in one transaction. Past a few hundred thousand rows
// that exhausts the heap. Batch it.

// Example 11: The modern form (Neo4j 5.x). Each batch commits separately.
//
// NOTE: CALL { ... } IN TRANSACTIONS must run in an implicit (auto-commit)
// transaction. cypher-shell does that by default. In Neo4j Browser you must
// prefix the statement with `:auto`, or you get
// "A query with 'CALL { ... } IN TRANSACTIONS' can only be executed in an
// implicit transaction".
LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row
CALL {
  WITH row
  MERGE (m:ImportedMovie {movieId: toInteger(row.movieId)})
    SET m.importedAt = datetime()
} IN TRANSACTIONS OF 500 ROWS;

// Example 12: The pre-5.0 form, still seen in older scripts:
//   :auto USING PERIODIC COMMIT 500
//   LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row
//   MERGE (m:Movie {movieId: toInteger(row.movieId)});
//
// PERIODIC COMMIT was removed in Neo4j 5. Use CALL IN TRANSACTIONS.

// Example 13: Error handling per batch (Neo4j 5.7+)
LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row
CALL {
  WITH row
  MERGE (m:ImportedMovie {movieId: toInteger(row.movieId)})
    SET m.checked = true
} IN TRANSACTIONS OF 500 ROWS
ON ERROR CONTINUE;

// ON ERROR options: CONTINUE (skip the failing batch), BREAK (stop, keep what
// committed), FAIL (default - roll back the current batch and abort).

// ---------------------------------------------------------------------------
// Messy data
// ---------------------------------------------------------------------------
// movies_messy.csv is semicolon-delimited and deliberately awful: padded
// whitespace, mixed case, blank fields, 'N/A', thousands separators, a quoted
// field containing a comma, and a negative sentinel value.

// Example 14: Look at it raw
LOAD CSV WITH HEADERS FROM 'file:///movies_messy.csv' AS row
FIELDTERMINATOR ';'
RETURN row LIMIT 4;

// Example 15: Clean as you load
LOAD CSV WITH HEADERS FROM 'file:///movies_messy.csv' AS row
FIELDTERMINATOR ';'
WITH row,
     trim(coalesce(row.title, ''))                            AS rawTitle,
     toIntegerOrNull(trim(coalesce(row.released, '')))        AS released,
     toIntegerOrNull(replace(trim(coalesce(row.budget, '')), ',', '')) AS budget,
     toIntegerOrNull(trim(coalesce(row.revenue, '')))         AS revenue,
     toIntegerOrNull(trim(coalesce(row.runtime, '')))         AS runtime
WHERE rawTitle <> ''                       // drop rows with no title
RETURN apoc.text.capitalizeAll(toLower(rawTitle)) AS title,
       released,
       budget,
       CASE WHEN revenue < 0 THEN null ELSE revenue END AS revenue,
       runtime
ORDER BY title;

// Example 16: Report what would be rejected, rather than silently dropping it
LOAD CSV WITH HEADERS FROM 'file:///movies_messy.csv' AS row
FIELDTERMINATOR ';'
WITH row,
     trim(coalesce(row.title, '')) AS title,
     toIntegerOrNull(trim(coalesce(row.released, ''))) AS released,
     toIntegerOrNull(trim(coalesce(row.runtime, ''))) AS runtime
RETURN row.movieId AS id,
       [x IN [
         CASE WHEN title = ''      THEN 'missing title' END,
         CASE WHEN released IS NULL THEN 'bad released' END,
         CASE WHEN runtime IS NULL  THEN 'bad runtime' END
       ] WHERE x IS NOT NULL] AS problems
ORDER BY id;

// ---------------------------------------------------------------------------
// LOAD CSV options
// ---------------------------------------------------------------------------
//   WITH HEADERS              treat the first row as column names
//   FIELDTERMINATOR ';'       non-comma delimiter (single character only)
//   AS row                    the variable name
//
// Escaping follows RFC 4180: fields containing the delimiter, a quote, or a
// newline must be double-quoted, and a literal quote is doubled ("").
//
// The file must be UTF-8. A BOM is handled; other encodings are not - convert
// them first.

// Example 17: Rows are read lazily, so a WITH ... LIMIT stops reading early -
// which is exactly how you test a large file cheaply
LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row
WITH row LIMIT 5
RETURN row.title, row.released;

// Example 18: linenumber() and file() for error reporting
LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row
WITH row, linenumber() AS line, file() AS source
WHERE toIntegerOrNull(row.released) IS NULL
RETURN source, line, row.title AS bad_row;

// ---------------------------------------------------------------------------
// Verify the import
// ---------------------------------------------------------------------------

// Example 19: Counts against the source
LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row
WITH count(*) AS csvRows
MATCH (m:ImportedMovie)
RETURN csvRows, count(m) AS graphNodes, csvRows = count(m) AS matches;

// Example 20: Spot-check the shape
MATCH (m:ImportedMovie)
RETURN m.title,
       [(m)-[:IN_GENRE]->(g:ImportedGenre) | g.name] AS genres,
       COUNT { (m)<-[:ACTED_IN]-() } AS cast_size
ORDER BY m.title
LIMIT 8;

// Example 21: Orphans - nodes that got no relationships, usually a sign of an
// id mismatch between files
MATCH (p:ImportedPerson)
WHERE COUNT { (p)--() } = 0
RETURN p.personId, p.name AS unconnected;

// ---------------------------------------------------------------------------
// When LOAD CSV is the wrong tool
// ---------------------------------------------------------------------------
// LOAD CSV is transactional and goes through the normal write path, which
// makes it correct but not fast. Past roughly 10 million rows, use
// `neo4j-admin database import` instead - it builds the store files directly
// and is an order of magnitude faster, but only works into an EMPTY database.
// See AdminImport.md.

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
MATCH (n) WHERE n:ImportedMovie OR n:ImportedPerson OR n:ImportedGenre OR n:ImportedUser
DETACH DELETE n;

DROP CONSTRAINT imported_movie_id IF EXISTS;
DROP CONSTRAINT imported_person_id IF EXISTS;
DROP CONSTRAINT imported_genre_name IF EXISTS;

MATCH (n:ImportedMovie) RETURN count(n) AS remaining;
