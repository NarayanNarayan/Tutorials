# Backup, Restore, and Monitoring

Operating the tutorial container - and the same commands you would run in production.

## Backup Options

| Method | Database state | Edition | Use |
| --- | --- | --- | --- |
| `neo4j-admin database dump` | **stopped** | all | offline snapshot, migration |
| `neo4j-admin database backup` | running | Enterprise | online, incremental |
| `apoc.export.cypher.all` | running | all | logical export, portable |
| Volume snapshot | stopped | all | infrastructure-level |

Community has no online backup. If you need one, either accept downtime for a dump, or use
`apoc.export.cypher.all` (logical, slower, but no downtime).

## Offline Dump and Restore

The tutorial's `docker-compose.yml` mounts `./backups` at `/backups`, so the dump lands on your
host.

### Dump

```bash
cd Neo4j/00-setup

# Neo4j must be stopped - the dump reads the store files directly
docker compose down

# Run the dump in a throwaway container sharing the same volumes
docker run --rm \
  -v neo4j-setup_neo4j_data:/data \
  -v "$(pwd)/backups:/backups" \
  neo4j:5.26-community \
  neo4j-admin database dump neo4j --to-path=/backups

docker compose up -d
```

Confirm the volume name with `docker volume ls` - it is `<compose-project>_neo4j_data`, and the
project name defaults to the directory name.

PowerShell:

```powershell
docker compose down

docker run --rm `
  -v neo4j-setup_neo4j_data:/data `
  -v "${PWD}/backups:/backups" `
  neo4j:5.26-community `
  neo4j-admin database dump neo4j --to-path=/backups

docker compose up -d
```

You now have `backups/neo4j.dump` on the host.

### Restore

```bash
docker compose down

docker run --rm \
  -v neo4j-setup_neo4j_data:/data \
  -v "$(pwd)/backups:/backups" \
  neo4j:5.26-community \
  neo4j-admin database load neo4j --from-path=/backups --overwrite-destination=true

docker compose up -d
```

Then verify:

```bash
docker exec -i neo4j-tutorial cypher-shell -u neo4j -p tutorialpass \
  "MATCH (n) RETURN labels(n) AS labels, count(*) AS nodes ORDER BY nodes DESC;"
```

**Note:** `dump`/`load` moves the *data*, not the `system` database. Users, roles, and privileges
live in `system` and must be dumped separately (`neo4j-admin database dump system`) or recreated.

## Online Backup (Enterprise)

```bash
neo4j-admin database backup neo4j \
  --to-path=/backups \
  --from=localhost:6362

# Incremental after the first full backup
neo4j-admin database backup neo4j --to-path=/backups --type=DIFF

# Check integrity
neo4j-admin database check neo4j --from-path=/backups

# Restore
neo4j-admin database restore neo4j --from-path=/backups --overwrite-destination=true
```

Requires `server.backup.enabled=true` and `server.backup.listen_address=0.0.0.0:6362`.

## Logical Export with APOC

No downtime, works on Community, and the output is portable across versions - which a binary dump
is not.

```cypher
CALL apoc.export.cypher.all('backup.cypher', {
  format: 'cypher-shell',
  useOptimizations: {type: 'UNWIND_BATCH', unwindBatchSize: 1000}
})
YIELD file, nodes, relationships, properties, time
RETURN file, nodes, relationships, properties, time;
```

Restore it by running the file:

```bash
docker exec -i neo4j-tutorial cypher-shell -u neo4j -p tutorialpass < import/backup.cypher
```

Much slower than a dump on a large graph, but the only option if you need a running database and
no Enterprise licence.

## A Backup Routine for This Tutorial

```bash
#!/usr/bin/env bash
# Neo4j/00-setup/backup.sh
set -euo pipefail

STAMP=$(date +%Y%m%d-%H%M%S)
PROJECT_VOLUME=neo4j-setup_neo4j_data

cd "$(dirname "$0")"
mkdir -p "backups/$STAMP"

docker compose down
docker run --rm \
  -v "$PROJECT_VOLUME:/data" \
  -v "$(pwd)/backups/$STAMP:/backups" \
  neo4j:5.26-community \
  neo4j-admin database dump neo4j --to-path=/backups
docker compose up -d

echo "dumped to backups/$STAMP"
```

In production you would instead run online backups on a schedule, keep them off-host, and - the
part everyone skips - **restore one regularly to prove the backup works**.

## Monitoring

### From Cypher

```cypher
-- Running transactions
SHOW TRANSACTIONS
YIELD transactionId, username, currentQuery, elapsedTime, status, waitTime
RETURN transactionId, username, elapsedTime, status, waitTime, currentQuery;

-- Anything slow
SHOW TRANSACTIONS
YIELD transactionId, currentQuery, elapsedTime
WHERE elapsedTime > duration({seconds: 10})
RETURN transactionId, elapsedTime, currentQuery;

-- Kill it
TERMINATE TRANSACTION 'neo4j-transaction-42';

-- Database health
SHOW DATABASES YIELD name, currentStatus, requestedStatus, statusMessage
RETURN name, currentStatus, requestedStatus, statusMessage;

-- Index health - anything not ONLINE is a problem
SHOW INDEXES YIELD name, state, populationPercent
WHERE state <> 'ONLINE'
RETURN name, state, populationPercent;

-- Liveness
CALL db.ping() YIELD success RETURN success;
```

### In Neo4j Browser

`:sysinfo` gives store sizes, page cache hit ratio, transaction counts, and ID allocation in one
panel. It is the fastest way to see whether the page cache is big enough - a hit ratio below ~0.9
on a steady workload means it is not.

### Logs

```bash
docker exec neo4j-tutorial tail -f /logs/neo4j.log    # startup, lifecycle
docker exec neo4j-tutorial tail -f /logs/debug.log    # detail, deadlocks, GC
docker exec neo4j-tutorial tail -f /logs/query.log    # slow queries
docker exec neo4j-tutorial tail -f /logs/security.log # auth events

docker compose logs -f neo4j                          # container stdout
```

Enable slow-query logging in `docker-compose.yml`:

```yaml
NEO4J_db_logs_query_enabled: "INFO"
NEO4J_db_logs_query_threshold: "1s"
NEO4J_db_logs_query_parameter__logging__enabled: "true"
NEO4J_db_logs_query_time__logging__enabled: "true"
NEO4J_db_logs_query_allocation__logging__enabled: "true"
```

Then find the worst offenders:

```bash
docker exec neo4j-tutorial grep -E '[0-9]{4,} ms' /logs/query.log | tail -20
```

### Metrics

Enterprise exposes Prometheus and JMX metrics:

```yaml
NEO4J_server_metrics_prometheus_enabled: "true"
NEO4J_server_metrics_prometheus_endpoint: "0.0.0.0:2004"
NEO4J_server_metrics_jmx_enabled: "true"
```

The metrics worth alerting on:

| Metric | Watch for |
| --- | --- |
| `neo4j.page_cache.hit_ratio` | below ~0.9 - page cache too small |
| `neo4j.transaction.active` | sustained growth - contention or a leak |
| `neo4j.transaction.rollbacks` | spikes - deadlocks or constraint violations |
| `neo4j.vm.heap.used` | sustained above ~75% - heap pressure |
| `neo4j.vm.gc.time.*` | rising - GC pauses |
| `neo4j.store.size.total` | growth rate, for capacity planning |
| `neo4j.bolt.connections_running` | against the connection-pool limit |

Community has no metrics endpoint; monitor from the outside with `SHOW TRANSACTIONS`, the logs,
and container-level stats (`docker stats neo4j-tutorial`).

### Health Check Query

The `docker-compose.yml` health check already does the cheapest useful thing:

```bash
cypher-shell -u neo4j -p tutorialpass 'RETURN 1'
```

That proves the database is accepting queries, not merely that a port is open. For an application
readiness probe, add a query that touches your actual data:

```cypher
MATCH (n:Movie) RETURN count(n) > 0 AS ready;
```

## Upgrades

1. **Back up first**, and verify the backup restores
2. Read the release notes for removed features - Neo4j 5 removed a lot (see
   `../12-procedures-apoc/README.md`)
3. Bump the image tag in `docker-compose.yml`
4. `docker compose pull && docker compose up -d`
5. Neo4j migrates the store format automatically on first start; watch `neo4j.log`
6. Check plugin compatibility - **GDS and APOC versions are tied to the Neo4j version**, and a
   mismatch fails at startup
7. Re-run `VerifyInstall.cypher`

Rolling back a store-format migration is not possible - the backup is the rollback plan.

## Capacity Planning

| Resource | Guidance |
| --- | --- |
| Page cache | ideally holds the whole store; check size with `:sysinfo` |
| Heap | 8-16 GB typical; rarely above 31 GB (compressed OOPs are lost past that) |
| Disk | store size + transaction logs + room for a backup |
| Container memory | heap + page cache + ~1 GB overhead |

Ask Neo4j:

```bash
docker exec -it neo4j-tutorial neo4j-admin server memory-recommendation --memory=8g
```

## Troubleshooting

**Database will not start.** `docker compose logs neo4j`. Usual causes: not enough memory for the
configured heap, a corrupt store after an unclean shutdown, or a plugin incompatible with the
Neo4j version.

**Store corruption.** `neo4j-admin database check neo4j` with the database stopped. If it reports
inconsistencies, restore from backup - repair tools exist but are not a substitute.

**Disk full.** Transaction logs are the usual culprit. Bound them:

```yaml
NEO4J_db_tx__log_rotation_retention__policy: "2 days"
```

**Slow after a bulk load.** `CALL db.resampleOutdatedIndexes()` - the planner is working from
stale statistics.

**High memory, nothing running.** Check for orphaned GDS projections:
`CALL gds.graph.list()`. They live until dropped.
