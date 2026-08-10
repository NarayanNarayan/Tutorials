# Import and Export

Getting data in and out: `LOAD CSV`, APOC's format converters, and the bulk importer.

## Prerequisites

The container is running, and the CSVs in `00-setup/import/` are mounted at `/import` inside it.
APOC file import/export is enabled in `docker-compose.yml`.

Files here create nodes under `:Imported*` / `:Apoc*` labels and delete them at the end.

## Topics Covered

1. **LOAD CSV** - the built-in importer: typing, batching, cleaning, verification
2. **APOC Import/Export** - JSON, XML, GraphML, Cypher scripts, JDBC, `apoc.periodic.iterate`
3. **neo4j-admin import** - the offline bulk loader for very large datasets

## Files

- `LoadCsv.cypher` - a complete CSV import, plus messy-data handling
- `ApocImportExport.cypher` - every export format and the batched-loading procedures
- `AdminImport.md` - the bulk importer, including how to run it against the tutorial container

## Choosing a Method

| Volume | Tool | Database online? |
| --- | --- | --- |
| < 100k rows | `LOAD CSV`, single transaction | yes |
| 100k - 10M rows | `LOAD CSV` + `CALL { } IN TRANSACTIONS`, or `apoc.periodic.iterate` | yes |
| > 10M rows | `neo4j-admin database import full` | **no** - must be stopped |
| JSON / XML / HTTP API | `apoc.load.json` / `apoc.load.xml` | yes |
| Relational source | `apoc.load.jdbc` inside `apoc.periodic.iterate` | yes |
| Continuous sync | driver-side batching, or the Kafka connector | yes |

## Key Concepts

### Everything from CSV Is a String

`LOAD CSV` returns every field as a `STRING`, or `null` for an empty field. Convert explicitly or
you will store numbers as text and every range query will silently do the wrong thing:

```cypher
SET m.released = toInteger(row.released)
SET m.at = datetime(row.ratedAt)
SET m.tags = split(row.tags, '|')
```

`toIntegerOrNull()` is the right tool for data you do not trust - it returns `null` rather than
failing, so a validity check is just `IS NOT NULL`.

### Constraints First

Create the uniqueness constraints on your merge keys **before** loading. Without them every
`MERGE` is a full label scan and the import degrades quadratically - the classic "it was fast for
the first 10,000 rows" problem.

The exception is `neo4j-admin import`, which does not use indexes at all; create them afterwards.

### MATCH vs MERGE for Relationship Endpoints

```cypher
LOAD CSV WITH HEADERS FROM 'file:///roles.csv' AS row
MATCH (p:Person {personId: toInteger(row.personId)})   // MATCH, not MERGE
MATCH (m:Movie  {movieId:  toInteger(row.movieId)})
MERGE (p)-[:ACTED_IN]->(m)
```

`MATCH` skips a row whose id does not resolve. `MERGE` would happily invent an empty node instead,
which is how imports end up with thousands of property-less orphans.

### Batching

```cypher
LOAD CSV WITH HEADERS FROM 'file:///big.csv' AS row
CALL { WITH row MERGE (n:Thing {id: row.id}) } IN TRANSACTIONS OF 500 ROWS
ON ERROR CONTINUE
```

`USING PERIODIC COMMIT` was removed in Neo4j 5 - `CALL { } IN TRANSACTIONS` replaces it.

`ON ERROR` options: `CONTINUE` (skip the failing batch), `BREAK` (stop but keep what committed),
`FAIL` (default - roll back the batch and abort).

In **Neo4j Browser** you must prefix such a statement with `:auto`; `cypher-shell` does this for
you.

### apoc.periodic.iterate

```cypher
CALL apoc.periodic.iterate(
  'MATCH (n:Thing) RETURN n',        // outer: produces rows, lazily
  'SET n.processed = true',          // inner: runs per row, committed in batches
  {batchSize: 1000, parallel: false, retries: 3}
) YIELD batches, total, failedOperations, errorMessages
RETURN batches, total, failedOperations, errorMessages
```

Two things people get wrong:

1. **It does not throw on failure.** A failed batch is reported in `failedOperations` and
   `errorMessages`, and the procedure returns successfully. Always check them.
2. **`parallel: true` is only safe for disjoint writes.** Two batches `MERGE`-ing the same node
   deadlock. Leave it false unless you know the batches cannot collide.

### Export Formats

| Procedure | Produces |
| --- | --- |
| `apoc.export.cypher.all/query` | a runnable Cypher script |
| `apoc.export.csv.all/query` | CSV |
| `apoc.export.json.query` | JSON, nesting preserved |
| `apoc.export.graphml.all` | GraphML for Gephi / yEd / Cytoscape |

All accept `{stream: true}` with a `null` filename to return the content in the result instead of
writing a file - useful when the server directory is not writable.

### The Bulk Importer Header Format

`neo4j-admin database import` uses its own header syntax, not `LOAD CSV`'s:

```csv
movieId:ID(Movie),title,released:int,genres:string[],:LABEL
:START_ID(Person),:END_ID(Movie),character,billing:int,:TYPE
```

`:ID(Group)` scoping matters as soon as you have more than one node type - without it, `Person` id
1 and `Movie` id 1 collide in a single namespace.

## Best Practices

1. Inspect the raw rows with `RETURN row LIMIT 3` before writing any import logic
2. Create constraints on merge keys before loading, not after
3. Convert every field explicitly; `toIntegerOrNull` for anything untrusted
4. Use `MATCH` for relationship endpoints that must already exist
5. Batch anything over ~100k rows, and pick a batch size of 500-10,000
6. Always read `failedOperations` and `errorMessages` from `apoc.periodic.iterate`
7. Keep `parallel: false` unless you have proved the batches write disjoint data
8. Verify after import: row counts against the source, and orphan checks
9. Use `linenumber()` and `file()` to report bad rows rather than dropping them silently
10. Reach for `neo4j-admin import` only above ~10M rows - it needs the database stopped

## Next

[`../11-transactions/`](../11-transactions/) - transactions, batching, locking, and deadlocks.
