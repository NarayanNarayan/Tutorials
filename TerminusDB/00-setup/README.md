# 00 — Setup

Get TerminusDB 12 running in Docker, load the tutorial dataset, and confirm it works.

---

## 1. Start the server

```bash
cd 00-setup
docker compose up -d
```

First run pulls ~200 MB. Check it came up healthy:

```bash
docker compose ps
```

```
NAME                  STATUS
terminusdb-tutorial   Up 20 seconds (healthy)
```

If you would rather not use Compose, the equivalent single command is:

```bash
docker run -d --name terminusdb-tutorial \
  -p 127.0.0.1:6363:6363 \
  -e TERMINUSDB_ADMIN_PASS=root \
  -v terminusdb_tutorial_storage:/app/terminusdb/storage \
  terminusdb/terminusdb-server:v12
```

Compose is preferred here because the tutorial also mounts `./data` into the
container, which [13-import-export](../13-import-export/) needs.

## 2. Log in

| What | Where |
|---|---|
| Dashboard | http://localhost:6363/dashboard/ |
| GraphiQL explorer | http://localhost:6363/graphiql/admin/example |
| API root | http://localhost:6363/api/ |
| Username | `admin` |
| Password | `root` |

`http://localhost:6363/` redirects to `/dashboard/`.

> **GraphiQL lives at `/graphiql/…`, not `/api/graphiql/…`.** Some documentation gives
> the `/api/` form, which 404s. The working URL has no `/api/` prefix and needs the
> database path — `/graphiql/admin/example`. A bare `/graphiql` (no trailing slash)
> also 404s; `/graphiql/` works.
>
> The programmatic endpoint is `/api/graphql/<org>/<db>` — that one *does* take `/api/`.
> See [05-graphql](../05-graphql/).

## 3. Verify

```bash
curl -u admin:root http://localhost:6363/api/info
```

```json
{"@type":"api:InfoResponse",
 "api:info":{"storage":{"version":"2"},
             "terminusdb":{"version":"12.0.6"},
             "terminusdb_store":{"version":"0.19.8"}},
 "api:status":"api:success"}
```

There is also an unauthenticated liveness endpoint, useful for orchestrators:

```bash
curl -i http://localhost:6363/api/ok      # 200 OK
```

## 4. The CLI wrapper

TerminusDB ships a rich CLI, but the binary lives at `/app/terminusdb/terminusdb`
inside the image and is **not on `$PATH`**. Rather than typing the full path every
time, use the wrapper:

```bash
./tdb.sh db list --branches          # bash / Git Bash / WSL
```

```powershell
.\tdb.ps1 db list --branches         # PowerShell
```

```
TerminusDB
│
└── admin/example
    └── main
```

Everything the wrapper does is:

```bash
docker exec -i terminusdb-tutorial /app/terminusdb/terminusdb "$@"
```

> **Git Bash on Windows:** it rewrites `/app/...` into a Windows path before Docker
> sees it, producing `stat C:/Program Files/Git/app/...: no such file or directory`.
> `tdb.sh` sets `MSYS_NO_PATHCONV=1` to prevent that. If you invoke `docker exec`
> directly from Git Bash, use a double slash — `//app/terminusdb/terminusdb`.

## 5. Load the tutorial dataset

```bash
./seed.sh              # bash
```

```powershell
.\seed.ps1             # PowerShell
```

This creates `admin/example`, loads the schema, and inserts the film data. Re-running
is safe; `./seed.sh --force` (or `.\seed.ps1 -Force`) deletes and rebuilds from scratch.

Confirm:

```bash
curl -s -u admin:root -X POST http://localhost:6363/api/graphql/admin/example \
  -H 'Content-Type: application/json' \
  -d '{"query":"query { _count(Film: {}) }"}'
```

```json
{"data":{"_count":5}}
```

You should have **5 films, 6 people, 2 studios, 2 venues, 3 screenings, 5 reviews,
2 crews and 2 countries**.

---

## Configuration reference

Every setting is an environment variable. These are the ones that matter; the
full list the server reads is at the bottom.

| Variable | Default | Notes |
|---|---|---|
| `TERMINUSDB_ADMIN_PASS` | `root` | **Only applied on first start**, when the store is initialised. See the warning below. |
| `TERMINUSDB_ADMIN_PASS_FILE` | — | Read the password from a file instead. Use this with Docker secrets. Setting both is an error. |
| `TERMINUSDB_SERVER_PORT` | `6363` | Port inside the container. |
| `TERMINUSDB_SERVER_NAME` | `localhost` | Hostname used when building absolute URIs. |
| `TERMINUSDB_ENABLE_DASHBOARD` | `true` | Serve the web UI. |
| `TERMINUSDB_LOG_LEVEL` | `info` | `error`, `warn`, `info`, `debug`. |
| `TERMINUSDB_LOG_FORMAT` | `text` | `text` or `json`. |
| `TERMINUSDB_SERVER_WORKERS` | — | HTTP worker threads. |
| `TERMINUSDB_EXPOSE_STACK_TRACES` | `false` | Stack traces in API errors. Great for learning, never in production. |
| `TERMINUSDB_LRU_CACHE_SIZE` | — | Layer cache size. Raise it for large datasets. |
| `TERMINUSDB_SERVER_DB_PATH` | `/app/terminusdb/storage` | Where data lives. Change the volume, not this. |
| `TERMINUSDB_JWT_ENABLED` | `false` | Accept JWT bearer tokens instead of basic auth. |
| `TERMINUSDB_PINNED_DATABASES` | — | Keep named databases resident in memory. |

> ### The admin password is set once
> The image's entrypoint runs `terminusdb store init --key "$TERMINUSDB_ADMIN_PASS"`
> **only if `/app/terminusdb/storage/db` does not already exist**. Editing
> `TERMINUSDB_ADMIN_PASS` and restarting therefore changes nothing. To change it on a
> live server:
>
> ```bash
> ./tdb.sh user password admin --password 'new-password'
> ```
>
> Or wipe and start over with `docker compose down -v`.

<details>
<summary>Every environment variable the 12.0.6 server reads</summary>

```
TERMINUSDB_ADMIN_PASS                    TERMINUSDB_OIDC_ISSUER_URL
TERMINUSDB_CACHE_EVICTION_PROBABILITY    TERMINUSDB_PARALLELIZE_ENABLED
TERMINUSDB_DOC_WORK_LIMIT                TERMINUSDB_PINNED_DATABASES
TERMINUSDB_ENABLE_DASHBOARD              TERMINUSDB_PINNED_ORGANIZATIONS
TERMINUSDB_EXPOSE_STACK_TRACES           TERMINUSDB_PLUGINS_PATH
TERMINUSDB_FILE_STORAGE_PATH             TERMINUSDB_SEMANTIC_INDEXER_ENDPOINT
TERMINUSDB_GRPC_LABEL_ENDPOINT           TERMINUSDB_SERVER_DB_PATH
TERMINUSDB_IGNORE_REF_AND_REPO_SCHEMA    TERMINUSDB_SERVER_JWKS_ENDPOINT
TERMINUSDB_INSECURE_USER_HEADER          TERMINUSDB_SERVER_MAX_TRANSACTION_RETRIES
TERMINUSDB_INSECURE_USER_HEADER_ENABLED  TERMINUSDB_SERVER_NAME
TERMINUSDB_JWT_AGENT_NAME_PROPERTY       TERMINUSDB_SERVER_PORT
TERMINUSDB_JWT_AUDIENCE                  TERMINUSDB_SERVER_REGISTRY_PATH
TERMINUSDB_JWT_CLOCK_TOLERANCE           TERMINUSDB_SERVER_TMP_PATH
TERMINUSDB_JWT_ENABLED                   TERMINUSDB_SERVER_WORKERS
TERMINUSDB_JWT_ISSUER                    TERMINUSDB_SYSTEM_SSL_CERTS
TERMINUSDB_JWT_SCOPES_CLAIM              TERMINUSDB_TRUST_MIGRATIONS
TERMINUSDB_JWT_SCOPES_ENABLED            TERMINUSDB_LOG_FORMAT
TERMINUSDB_LRU_CACHE_SIZE                TERMINUSDB_LOG_LEVEL
```

</details>

---

## Data, backup, and reset

All content lives in the named volume `terminusdb_tutorial_storage`. The container is
disposable; the volume is not.

```bash
docker compose down          # stop, keep data
docker compose down -v       # stop, DELETE all data
docker compose logs -f       # follow logs
docker volume inspect terminusdb_tutorial_storage
```

Back up by archiving the volume:

```bash
docker run --rm \
  -v terminusdb_tutorial_storage:/storage \
  -v "$PWD":/backup \
  alpine tar czf /backup/terminusdb-backup.tar.gz -C /storage .
```

Restore into a fresh volume:

```bash
docker run --rm \
  -v terminusdb_tutorial_storage:/storage \
  -v "$PWD":/backup \
  alpine sh -c "cd /storage && tar xzf /backup/terminusdb-backup.tar.gz"
```

TerminusDB also has its own logical backup format — see
[13-import-export](../13-import-export/) for `bundle`/`unbundle`, which are usually
what you actually want because they are version-control aware.

Start completely fresh:

```bash
./reset.sh
```

---

## Troubleshooting

| Symptom | Cause and fix |
|---|---|
| `port is already allocated` | Something else holds 6363. Change the host side: `"127.0.0.1:7000:6363"`. |
| `executable file not found in $PATH` | You ran `docker exec … terminusdb`. The binary is not on `$PATH`; use `/app/terminusdb/terminusdb` or `tdb.sh`. |
| `stat C:/Program Files/Git/app/...` | Git Bash path mangling. Use `tdb.sh`, or `//app/terminusdb/terminusdb`. |
| 401 on every request | Wrong credentials, or you changed `TERMINUSDB_ADMIN_PASS` after first start (it has no effect). |
| Container restarts / OOM | Docker Desktop defaults to 2 GB on Windows and macOS. Raise it in Settings → Resources. |
| Slow first query after restart | Layer caches are cold. See [12-performance](../12-performance/). |

---

## Files here

| File | Purpose |
|---|---|
| `docker-compose.yml` | The stack. Commented line by line. |
| `.env.example` | Copy to `.env` to override settings. |
| `tdb.sh` / `tdb.ps1` | Run the TerminusDB CLI in the container. |
| `seed.sh` / `seed.ps1` | Create `admin/example` and load the dataset. |
| `reset.sh` | Destroy everything and rebuild from scratch. |
| `dataset/schema.json` | The tutorial schema. Dissected in [02-schema](../02-schema/). |
| `dataset/data.json` | The tutorial data. |
| `data/` | Mounted at `/data` in the container for import/export. |

**Next:** [01 — Fundamentals](../01-fundamentals/)
