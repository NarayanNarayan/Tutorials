# 00 — Setup

Get LadybugDB running in Docker, load the tutorial dataset, and open a Cypher shell.

---

## The awkward bit, up front

LadybugDB is **embedded**. There is no server to run, nothing listens on a port, and
"running LadybugDB in Docker" does not mean what it means for Postgres or Neo4j.

What Docker gives you here is a **toolbox container**: an image with the `lbug` shell,
the Python client and the Node client already installed, with your database directory
mounted into it. The database itself is just a folder on your machine —
`00-setup/data/tutorial.lbdb`.

The stack has two services:

| Service | What it is | Port |
|---|---|---|
| `lbug` | Toolbox: `lbug` shell + Python + Node clients | none |
| `explorer` | Browser UI for querying and visualising | 8000 |

## 1. Build and start

```bash
cd 00-setup
docker compose build     # first time only, about 2 minutes
docker compose up -d
docker compose ps
```

```
NAME                  STATUS
ladybugdb-explorer    Up 8 seconds
ladybugdb-tutorial    Up 9 seconds
```

The toolbox runs `sleep infinity` — it has no server, it just stays alive so you can
`exec` into it.

## 2. Seed the database

```bash
./seed.sh              # bash
```
```powershell
.\seed.ps1             # PowerShell
```

This creates `data/tutorial.lbdb`, loads the schema and data, and installs the
`algo`, `fts`, `vector` and `json` extensions.

```
Row counts:
┌─────────┬───────┐
│ table   │ n     │
├─────────┼───────┤
│ Person  │ 10    │
│ Package │ 12    │
│ Company │ 4     │
└─────────┴───────┘
```

`./seed.sh --force` deletes and rebuilds from scratch.

## 3. Open the shell

```bash
./lbug.sh
```
```powershell
.\lbug.ps1
```

```cypher
MATCH (p:Person)-[c:ContributesTo]->(k:Package)
RETURN p.name, sum(c.commits) AS commits
ORDER BY commits DESC LIMIT 3;
```
```
┌─────────────┬────────┐
│ p.name      │ commits│
│ STRING      │ INT128 │
├─────────────┼────────┤
│ Chen Wei    │ 6770   │
│ Ada Reyes   │ 6720   │
│ Hana Sato   │ 4320   │
└─────────────┴────────┘
```

Statements end with `;`. `:help` lists shell commands, `:quit` exits.

Scripting works too — the wrapper detects whether stdin is a terminal:

```bash
echo "MATCH (k:Package) RETURN count(*);" | ./lbug.sh -b -s
./lbug.sh -b -s < myscript.cypher
```

> Use `-b -s` when scripting. Without them the shell emits a progress bar and timing
> stats wrapped in ANSI escape codes, which is unpleasant to parse.

## 4. Explorer UI

**http://localhost:8000**

Query panel, schema view, and graph visualisation over the same database directory.

> ### The single-writer rule
> LadybugDB allows **one writer at a time**. Explorer is configured `READ_ONLY` in
> `docker-compose.yml` precisely so it does not take the write lock and block your
> shell.
>
> If you set `EXPLORER_MODE=READ_WRITE`, the shell will fail to open the database for
> writing while Explorer is running. Pick one writer. See
> [13-transactions](../13-transactions/).

> ### Explorer needs the database to exist first
> In `READ_ONLY` mode Explorer cannot create an empty database, and crash-loops with:
> ```
> error: Error getting version of Lbug: Error: Cannot create an empty database under READ ONLY mode.
> ```
> That is expected before you have run `./seed.sh`. Seed first, then
> `docker compose restart explorer`.

## Configuration

Environment variables, all optional — copy `.env.example` to `.env` to change them.

| Variable | Default | Effect |
|---|---|---|
| `LADYBUG_VERSION` | `0.19.1` | Version installed in the toolbox image. |
| `LBUG_FILE` | `tutorial.lbdb` | Database directory name inside `data/`. |
| `EXPLORER_MODE` | `READ_ONLY` | `READ_WRITE` lets Explorer write — and take the lock. |

Explorer also reads `LBUG_BUFFER_POOL_SIZE` (bytes) and `LBUG_IN_MEMORY` (`true`
discards everything on shutdown).

CLI flags worth knowing:

| Flag | Effect |
|---|---|
| `-r`, `--read_only` | Open read-only. Several readers can share a database. |
| `-d`, `--default_bp_size` | Buffer pool size in MB. |
| `-m`, `--mode` | Output mode: `box` (default), `csv`, `json`, ... |
| `-b`, `--no_progress_bar` | No progress bar. |
| `-s`, `--no_stats` | No timing stats. |
| `-i`, `--init` | Run a script on startup. |
| `--max_db_size` | Cap the database size in bytes. |
| `-v`, `--version` | Print the version. |

## Data and reset

Everything lives in `00-setup/data/`. The container is disposable; that folder is not.

```bash
docker compose down          # stop, keep data
docker compose down -v       # stop and remove containers
./seed.sh --force            # wipe and rebuild the database
```

To back up, copy the directory while nothing is writing:

```bash
docker compose stop
tar czf tutorial-backup.tar.gz -C data tutorial.lbdb
docker compose start
```

There is also a logical export — see [11-import-export](../11-import-export/).

## Troubleshooting

| Symptom | Cause and fix |
|---|---|
| `Cannot create an empty database under READ ONLY mode` | Explorer started before seeding. Run `./seed.sh`, then restart Explorer. |
| Shell cannot open the database for writing | Another writer holds it — usually Explorer in `READ_WRITE`. Stop it, or use `MODE=READ_ONLY`. |
| `Failed to load library ... libduckdb.so` | The ATTACH extensions share a large `libduckdb.so`. The first `INSTALL` downloads tens of megabytes and can take minutes; a partial download looks like this. Re-run `INSTALL duckdb;` and wait. |
| `stat C:/Program Files/Git/...` | Git Bash path mangling. The wrapper sets `MSYS_NO_PATHCONV=1`; if calling `docker exec` directly, use `//data/...`. |
| Garbled output with escape codes | Add `-b -s` when scripting. |
| Extension install hangs | It is downloading. `algo`/`fts`/`vector`/`json` are small; the ATTACH family is not. |

## Files here

| File | Purpose |
|---|---|
| `Dockerfile` | Toolbox image: `lbug` + Python + Node clients. |
| `docker-compose.yml` | The two-service stack, commented. |
| `.env.example` | Copy to `.env` to override settings. |
| `lbug.sh` / `lbug.ps1` | Open the Cypher shell in the container. |
| `seed.sh` / `seed.ps1` | Create and populate the database. |
| `dataset/schema.cypher` | The DDL, dissected in [02-schema](../02-schema/). |
| `dataset/data.cypher` | The data. |
| `data/` | Your database directory (git-ignored). |

**Next:** [01 — Fundamentals](../01-fundamentals/)
