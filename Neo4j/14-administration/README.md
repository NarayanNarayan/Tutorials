# Administration

Databases, users, privileges, backup, and monitoring.

## Prerequisites

The container is running. **Administration commands run against the `system` database**:

```bash
docker exec -i neo4j-tutorial cypher-shell -u neo4j -p tutorialpass -d system < UsersRolesPrivileges.cypher
```

Or `:use system` in an interactive session.

## Edition Note

This is the chapter where Community and Enterprise diverge most.

| Feature | Community | Enterprise |
| --- | --- | --- |
| Multiple databases | one user database + `system` | unlimited |
| Database aliases | no | yes |
| Composite databases | no | yes |
| User management | yes | yes |
| Roles and privileges | no - one implicit role | full RBAC |
| Property/label-level security | no | yes |
| LDAP / OIDC SSO | no | yes |
| Online backup | no | yes |
| Clustering | no | yes |
| Metrics endpoint | no | Prometheus + JMX |

Enterprise-only statements in these files are commented out, so everything runs clean on the
tutorial's Community container.

## Topics Covered

1. **Database Management** - the system database, lifecycle, aliases, composite databases
2. **Users, Roles, Privileges** - authentication and fine-grained authorization
3. **Backup and Monitoring** - dumps, restores, logs, metrics, upgrades

## Files

- `DatabaseManagement.cypher` - databases and multi-tenancy options
- `UsersRolesPrivileges.cypher` - the full RBAC vocabulary and four security patterns
- `BackupAndMonitoring.md` - operating the container, with copy-paste commands

## Key Concepts

### The System Database

Every DBMS has `system` (metadata: databases, users, roles, privileges) and one or more user
databases (`neo4j` by default). Administration commands only work against `system`.

### Built-In Roles (Enterprise)

| Role | Can |
| --- | --- |
| `PUBLIC` | access the home database - everyone has it |
| `reader` | read all data |
| `editor` | reader + create/update/delete data |
| `publisher` | editor + create new labels, types, property keys |
| `architect` | publisher + index and constraint management |
| `admin` | everything, including user and database management |

### TRAVERSE vs READ vs MATCH

The distinction that makes Neo4j's security model work:

| Privilege | Means |
| --- | --- |
| `TRAVERSE` | you may see that this node exists and walk through it |
| `READ {props}` | you may see these property values |
| `MATCH {props}` | both |

A node you cannot `TRAVERSE` is **invisible** - it does not appear in results, and paths through
it are not returned. That is what makes label-based row-level security work:

```cypher
DENY TRAVERSE ON GRAPH neo4j NODES Confidential TO analyst_role;
```

Any node labelled `:Confidential` vanishes for that role, along with any path through it.

### DENY Beats GRANT

Always. Which makes `DENY` the tool for carving exceptions out of a broad grant:

```cypher
GRANT READ {*} ON GRAPH neo4j NODES Person TO analyst_role;
DENY  READ {salary, homeAddress} ON GRAPH neo4j NODES Person TO analyst_role;
```

### Multi-Tenancy Without Enterprise

Community has one user database, so isolate tenants with:

1. **A separate container per tenant** - the Docker setup makes this trivial and gives real
   isolation. Usually the right answer.
2. **A tenant property plus a composite unique constraint** - simple, but nothing enforces the
   filter; a forgotten `WHERE` crosses the boundary.
3. **A label prefix per tenant** - same weakness, plus label proliferation.

### Backup Options

| Method | Downtime | Edition |
| --- | --- | --- |
| `neo4j-admin database dump` | **yes** | all |
| `neo4j-admin database backup` | no | Enterprise |
| `apoc.export.cypher.all` | no | all |
| Volume snapshot | yes | all |

`dump`/`load` moves the data database only. Users and roles live in `system` and must be dumped
separately or recreated.

A logical export (`apoc.export.cypher.all`) is slower but portable across versions, which a
binary dump is not.

### Monitoring Essentials

```cypher
SHOW TRANSACTIONS YIELD transactionId, currentQuery, elapsedTime, status, waitTime;
SHOW DATABASES YIELD name, currentStatus, statusMessage;
SHOW INDEXES YIELD name, state WHERE state <> 'ONLINE';
CALL db.ping() YIELD success;
```

Plus `:sysinfo` in Browser - the fastest way to check the page cache hit ratio, which should sit
above ~0.9 on a steady workload.

Logs live in `/logs` inside the container: `neo4j.log`, `debug.log`, `query.log`, `security.log`.

### Metrics Worth Alerting On (Enterprise)

| Metric | Alert when |
| --- | --- |
| `page_cache.hit_ratio` | below ~0.9 |
| `transaction.active` | sustained growth |
| `transaction.rollbacks` | spikes - deadlocks or violations |
| `vm.heap.used` | sustained above ~75% |
| `vm.gc.time.*` | rising |
| `store.size.total` | growth rate, for capacity |

## Best Practices

1. Never leave the default `neo4j/neo4j` password
2. Do not expose 7474/7687 to the internet - VPN or reverse proxy, and TLS
3. One role per application, granted the minimum it needs
4. Use `DENY` to carve exceptions rather than enumerating narrow grants
5. Keep `dbms.security.procedures.unrestricted` as narrow as the workload allows
6. Separate the admin account from the application account
7. Back up before every upgrade, and **restore one regularly to prove it works**
8. Check GDS and APOC version compatibility before bumping the Neo4j image
9. Bound transaction log retention or the disk fills quietly
10. Set the transaction memory caps so one query cannot take the process down

## Next

[`../15-drivers/`](../15-drivers/) - connecting from Python, JavaScript, Java, and Go.
