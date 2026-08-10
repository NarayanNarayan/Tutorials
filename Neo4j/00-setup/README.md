# Neo4j Setup with Docker

Everything in this tutorial runs against a Neo4j instance started from `docker-compose.yml` in
this folder. Nothing but Docker needs to be installed on the host - `cypher-shell`,
`neo4j-admin`, APOC, and GDS all live inside the container.

## Files

- `docker-compose.yml` - the tutorial stack: Neo4j 5.26 Community with APOC and GDS
- `.env.example` - copy to `.env` to change credentials
- `SampleDataset.cypher` - the shared movie graph queried by most chapters
- `VerifyInstall.cypher` - post-start smoke test (version, plugins, settings)
- `ResetDatabase.cypher` - wipe all data, indexes, and constraints
- `run-cypher.sh` / `run-cypher.ps1` - helpers that pipe a file into `cypher-shell`
- `import/` - CSVs used by chapter 10, bind-mounted to `/import` in the container
- `plugins/`, `backups/` - bind mounts for extra JARs and dump output

## Start the Database

```bash
cd Neo4j/00-setup
docker compose up -d
```

The first start downloads the Neo4j image plus the APOC and GDS plugin JARs, so give it a minute
or two. Watch the health check flip to `healthy`:

```bash
docker compose ps
docker compose logs -f neo4j     # Ctrl-C to stop following
```

You are looking for `Started.` in the log. Then verify:

```bash
docker exec -i neo4j-tutorial cypher-shell -u neo4j -p tutorialpass < VerifyInstall.cypher
```

PowerShell:

```powershell
Get-Content VerifyInstall.cypher -Raw | docker exec -i neo4j-tutorial cypher-shell -u neo4j -p tutorialpass
```

## Load the Sample Data

```bash
docker exec -i neo4j-tutorial cypher-shell -u neo4j -p tutorialpass < SampleDataset.cypher
```

You should end up with roughly 85 nodes and 220 relationships: `Person`, `Movie`, `Genre`,
`Studio`, and `User` nodes wired together by `ACTED_IN`, `DIRECTED`, `WROTE`, `PRODUCED`,
`IN_GENRE`, `PRODUCED_BY`, `RATED`, and `FOLLOWS`.

## Ways to Talk to Neo4j

### 1. Neo4j Browser (best for learning)

Open <http://localhost:7474>. Connect to `bolt://localhost:7687` with `neo4j` / `tutorialpass`.

Browser renders results as an actual graph, which makes patterns obvious in a way a table never
does. Useful commands typed into its prompt:

- `:help` - command list
- `:schema` - indexes and constraints
- `:sysinfo` - store sizes, page cache, transactions
- `:play movies` - Neo4j's own built-in guide
- `:clear` - clear the result frames
- Ctrl/Cmd + Enter - run the current statement

### 2. cypher-shell (best for running files)

An interactive session:

```bash
docker exec -it neo4j-tutorial cypher-shell -u neo4j -p tutorialpass
```

Inside the shell: end statements with `;`, use `:help`, `:exit`, and `:use <database>` to switch
databases. Useful flags:

| Flag | Meaning |
| --- | --- |
| `-d system` | run against the `system` database (required for admin commands) |
| `--format verbose` | include the query summary and plan |
| `--format plain` | machine-readable output, good for piping |
| `-P 'name => $value'` | supply a query parameter |
| `--fail-at-end` | keep going after an error, then exit non-zero |
| `-f file.cypher` | run a file *inside* the container |

Note the difference between `-f` and `<`: `-f` refers to a path inside the container, while `<`
pipes a file from your host into the container's stdin. This tutorial uses `<` throughout so no
extra bind mount is needed.

### 3. Drivers

Bolt is exposed on `localhost:7687`. See `../15-drivers/` for Python, JavaScript, Java, and Go.

## Everyday Commands

```bash
docker compose up -d          # start
docker compose stop           # stop, keep data
docker compose down           # remove the container, keep data (named volumes)
docker compose down -v        # remove the container AND destroy all data
docker compose restart neo4j  # restart, e.g. after a config change
docker compose logs -f neo4j  # follow logs

# a shell inside the container
docker exec -it neo4j-tutorial bash

# where things live inside the container
#   /data      graph store          /logs     neo4j.log, debug.log, query.log
#   /import    LOAD CSV source dir  /plugins  extra JARs
#   /var/lib/neo4j/conf/neo4j.conf  effective configuration
```

## Configuration via Environment Variables

Neo4j settings map to environment variables mechanically:

1. Prefix with `NEO4J_`
2. Replace `.` with `_`
3. Escape a literal `_` as `__`

| Setting | Environment variable |
| --- | --- |
| `server.memory.heap.max_size` | `NEO4J_server_memory_heap_max__size` |
| `server.memory.pagecache.size` | `NEO4J_server_memory_pagecache_size` |
| `dbms.security.auth_enabled` | `NEO4J_dbms_security_auth__enabled` |
| `db.transaction.timeout` | `NEO4J_db_transaction_timeout` |

Check what actually took effect with `SHOW SETTINGS`.

### Memory Sizing

The defaults in `docker-compose.yml` (2G heap, 1G page cache) suit a tutorial. For real data:

- **Page cache** should ideally hold the whole store; check store size with `:sysinfo`
- **Heap** handles query execution and transaction state; 8-16G is common, rarely above 31G
  (above that the JVM loses compressed object pointers)
- Give the container enough memory that heap + page cache + ~1G overhead fits

Ask Neo4j itself for a recommendation:

```bash
docker exec -it neo4j-tutorial neo4j-admin server memory-recommendation --memory=8g
```

## Editions

`neo4j:5.26-community` is used here. The Enterprise image (`neo4j:5.26-enterprise`) requires
accepting a commercial or evaluation licence and adds:

- Multiple databases in one DBMS (Community allows one user database plus `system`)
- Role-based access control beyond the built-in roles - see chapter 14
- Online backup, clustering, and composite databases
- Property existence and node-key constraints

Chapters flag Enterprise-only features where they appear. To try them:

```yaml
image: neo4j:5.26-enterprise
environment:
  NEO4J_ACCEPT_LICENSE_AGREEMENT: "eval" # 30-day evaluation
```

## Troubleshooting

**Health check never goes healthy.** Look at `docker compose logs neo4j`. The usual causes are a
password shorter than 8 characters, or not enough memory allocated to Docker for the configured
heap.

**`apoc.version()` is an unknown function.** The plugin download failed (often no internet on
first boot). Re-run `docker compose down && docker compose up -d`, or download the APOC JAR
matching your Neo4j version into `./plugins` and restart.

**GDS procedures are missing.** GDS ties tightly to the Neo4j version. If `gds.version()` fails
against a non-5.26 image, check the GDS compatibility matrix and either pin the Neo4j version or
drop `graph-data-science` from `NEO4J_PLUGINS`.

**"The credentials you provided were not valid."** `NEO4J_AUTH` only applies on the *first*
start, when the store is initialized. Changing it later has no effect. Run
`docker compose down -v` to reset, or change the password with:

```bash
docker exec -it neo4j-tutorial cypher-shell -u neo4j -p oldpass -d system \
  "ALTER CURRENT USER SET PASSWORD FROM 'oldpass' TO 'newpass';"
```

**`LOAD CSV` cannot find the file.** Paths are resolved inside the container. Put the file in
`./import` on the host and reference it as `file:///movies.csv`.

**Port already in use.** Something else holds 7474 or 7687. Remap in `docker-compose.yml`, e.g.
`"17474:7474"`, and connect on the new host port.

**Permission errors on the bind mounts (Linux).** The container runs as uid 7474. Either
`chown -R 7474:7474 import plugins backups`, or add `user: "$(id -u):$(id -g)"` to the service.

## Next

Head to [`../01-basics/`](../01-basics/) once `VerifyInstall.cypher` runs clean and the sample
dataset is loaded.
