# neo4j-admin database import

The bulk importer. It writes Neo4j's store files directly instead of going through the
transactional write path, which makes it roughly an order of magnitude faster than `LOAD CSV` -
at the cost of only working into an **empty** database, offline.

Use it above roughly 10 million rows. Below that, `LOAD CSV` with `CALL { } IN TRANSACTIONS` is
simpler and lets you keep the database online.

## The two modes

| Mode | Database state | Neo4j running |
| --- | --- | --- |
| `full` | must be empty (or is overwritten) | must be **stopped** |
| `incremental` | existing data preserved | stopped (Enterprise only) |

This tutorial covers `full`, which is what Community supports.

## CSV format

The importer needs a specific header format - it is not the same as `LOAD CSV`.

### Node files

`movies-import.csv`:

```csv
movieId:ID(Movie),title,released:int,budget:long,revenue:long,runtime:int,genres:string[],:LABEL
1,The Matrix,1999,63000000,463517383,136,Action;Sci-Fi,Movie
2,The Matrix Reloaded,2003,150000000,738599701,138,Action;Sci-Fi,Movie
```

`people-import.csv`:

```csv
personId:ID(Person),name,born:int,:LABEL
1,Keanu Reeves,1964,Person
5,Lana Wachowski,1965,Person;Director
```

### Relationship files

`roles-import.csv`:

```csv
:START_ID(Person),:END_ID(Movie),character,billing:int,:TYPE
1,1,Neo,1,ACTED_IN
5,1,,,DIRECTED
```

### Header field types

| Field | Meaning |
| --- | --- |
| `:ID` | the node's identifier within the import |
| `:ID(Group)` | scoped identifier - lets `Person` id 1 and `Movie` id 1 coexist |
| `:LABEL` | node labels, `;`-separated for several |
| `:START_ID` / `:END_ID` | relationship endpoints, matched against `:ID` |
| `:TYPE` | relationship type |
| `:IGNORE` | skip this column |
| `name:string` | explicit type (the default) |
| `age:int`, `size:long`, `score:float`, `ok:boolean` | scalar types |
| `born:date`, `at:datetime`, `t:localdatetime`, `d:duration`, `p:point` | temporal/spatial |
| `tags:string[]` | array, `;`-separated by default |

ID groups matter as soon as you have more than one node type: without them, every `:ID` shares one
namespace and colliding integer keys silently merge rows.

## Running it

Neo4j must be stopped, so this is a two-step dance with the container.

### With the tutorial container

```bash
cd Neo4j/00-setup

# 1. Put the import CSVs in ./import (already mounted at /import)

# 2. Stop the database process but keep the container's volumes
docker compose down

# 3. Run the importer in a throwaway container sharing the same volumes
docker run --rm \
  -v neo4j-setup_neo4j_data:/data \
  -v "$(pwd)/import:/import" \
  neo4j:5.26-community \
  neo4j-admin database import full \
    --nodes=Movie=/import/movies-import.csv \
    --nodes=Person=/import/people-import.csv \
    --relationships=/import/roles-import.csv \
    --overwrite-destination=true \
    neo4j

# 4. Start the database again
docker compose up -d
```

The volume name is `<project>_neo4j_data`; confirm it with `docker volume ls`. If your compose
project is not named `neo4j-setup`, adjust accordingly.

PowerShell equivalent for step 3:

```powershell
docker run --rm `
  -v neo4j-setup_neo4j_data:/data `
  -v "${PWD}/import:/import" `
  neo4j:5.26-community `
  neo4j-admin database import full `
    --nodes=Movie=/import/movies-import.csv `
    --nodes=Person=/import/people-import.csv `
    --relationships=/import/roles-import.csv `
    --overwrite-destination=true `
    neo4j
```

### Useful flags

| Flag | Purpose |
| --- | --- |
| `--nodes=Label=file.csv` | node file, with a label applied to every row |
| `--nodes=file.csv` | node file whose labels come from a `:LABEL` column |
| `--nodes="header.csv,data1.csv,data2.csv"` | one header file, many data files |
| `--relationships=TYPE=file.csv` | relationship file with a fixed type |
| `--overwrite-destination=true` | replace an existing database |
| `--skip-bad-relationships=true` | drop relationships whose endpoints are missing |
| `--skip-duplicate-nodes=true` | keep the first row for a duplicated `:ID` |
| `--bad-tolerance=1000` | how many bad rows to tolerate before aborting |
| `--report-file=import.report` | where rejected rows are written |
| `--delimiter=';'` | field delimiter |
| `--array-delimiter='\|'` | delimiter inside array fields |
| `--id-type=STRING` | treat `:ID` values as strings rather than integers |
| `--high-parallel-io=on` | for NVMe storage |
| `--verbose` | full progress and diagnostics |

### Splitting a large file

```bash
neo4j-admin database import full \
  --nodes="/import/movies-header.csv,/import/movies-part1.csv,/import/movies-part2.csv" \
  neo4j
```

The header file holds only the header line; the data files hold only data. This is how you feed a
100 GB export without ever writing a 100 GB single file.

## After the import

The importer does not create indexes or constraints - they must exist afterwards, and creating
them post-import is faster than importing with them in place anyway.

```cypher
CREATE CONSTRAINT movie_id IF NOT EXISTS FOR (m:Movie) REQUIRE m.movieId IS UNIQUE;
CREATE CONSTRAINT person_id IF NOT EXISTS FOR (p:Person) REQUIRE p.personId IS UNIQUE;
CALL db.awaitIndexes(600);
```

Then verify:

```cypher
MATCH (n) RETURN labels(n) AS labels, count(*) AS nodes ORDER BY nodes DESC;
MATCH ()-[r]->() RETURN type(r) AS type, count(*) AS count ORDER BY count DESC;
```

And read `import.report` for anything that was rejected.

## Troubleshooting

**"The database is not empty."** Add `--overwrite-destination=true`, or import into a new
database name (Enterprise) and switch to it.

**"Missing nodes for relationship."** A `:START_ID` or `:END_ID` has no matching `:ID`. Check your
ID groups first - this is almost always two node types sharing one namespace. Then
`--skip-bad-relationships=true` with a `--report-file` to see what was dropped.

**"Duplicate node id."** Two rows share an `:ID` within a group. Deduplicate the source, or use
`--skip-duplicate-nodes=true` if keeping the first row is acceptable.

**Import is slower than expected.** Check that `--high-parallel-io` matches your storage, that the
CSVs are on a fast local disk rather than a network mount, and that the machine has enough RAM -
the importer builds large in-memory ID maps.

**Wrong types in the graph.** The header decides the type. A column with no type suffix is a
string, so `released,` gives you `'1999'` while `released:int,` gives you `1999`.

## Which importer to use

| Rows | Tool |
| --- | --- |
| < 100k | `LOAD CSV`, single transaction |
| 100k - 10M | `LOAD CSV` + `CALL { } IN TRANSACTIONS`, or `apoc.periodic.iterate` |
| > 10M | `neo4j-admin database import full` |
| Ongoing sync | driver-side batching, or the Kafka connector |

See [`LoadCsv.cypher`](LoadCsv.cypher) and [`ApocImportExport.cypher`](ApocImportExport.cypher)
for the online options.
