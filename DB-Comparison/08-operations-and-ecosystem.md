# 08 · Operations & Ecosystem

The part that decides whether a database survives contact with production. Query
performance gets the attention; backup, access control and hiring decide the outcome.

---

## Deployment

| | LadybugDB | Neo4j | TerminusDB | PostgreSQL |
|---|---|---|---|---|
| Model | **Embedded library** | Server (JVM) | Server (HTTP) | Server |
| Runtime dependency | None — links into your process | JVM | None (single binary in a container) | None |
| Default port | n/a | 7687 (Bolt), 7474 (HTTP) | 6363 | 5432 |
| "Install" | `pip install ladybug` | Docker image or package | Docker image | Package, Docker, or any cloud provider |
| The database is | A directory on disk | A server with a data volume | A server with a data volume | A cluster with a data directory |
| Managed cloud offering | No | **AuraDB** | TerminusCMS | **Every cloud provider** |
| In-memory mode | **Yes** (`:memory:`) | No | No | No |
| Browser build | **Yes** (WebAssembly) | No | No | *PGlite, community* |

LadybugDB's deployment story is qualitatively different and worth spelling out: there is no
daemon, no port, no connection string, no credentials. Deployment is copying a directory,
access control is filesystem permissions, and "backup" means copying the directory and its
`.wal` file with the database closed. For a data pipeline or a notebook this is a large
advantage. For anything multi-tenant or network-accessible it means you are writing the
server yourself — which is precisely what the Explorer and `api-server` projects are.

PostgreSQL's deployment story is the opposite extreme and it is decisive in practice: every
cloud provider has a managed offering, every ORM supports it, every CI system has a
container for it, and every ops team has run one.

---

## High availability, replication and scale-out

| | LadybugDB | Neo4j | TerminusDB | PostgreSQL |
|---|---|---|---|---|
| Replication | **None** | **Enterprise** clustering | *Git-style clone/push/pull* | Streaming (physical) + logical |
| Automatic failover | No | Enterprise | No | Via Patroni, repmgr, or managed service |
| Read scale-out | No | Enterprise read replicas | Clone to another server | **Read replicas** |
| Write scale-out | No | Single leader per database | No | *Citus for sharding* |
| Horizontal sharding | No | Enterprise composite databases | No | Citus extension |
| Multi-region | No | Enterprise | *Push/pull between regions* | Async replication |

Three of the four have a real weakness here.

**LadybugDB has nothing**, by design. If the process dies, the database is unavailable. HA
means running your own service in front of it, and since only one process can write, that
service is a single point of failure unless you make the data read-only and replicate the
directory.

**Neo4j has everything, behind the Enterprise licence.** Community Edition is a single
instance with no clustering and no online backup. This is the most consequential
consideration when choosing Neo4j and it is easy to discover too late.

**TerminusDB's answer is unusual and worth understanding on its own terms.** There is no
cluster. What there is instead is git-style synchronisation: `clone`, `push`, `pull`,
`fetch`, `bundle`. For a read-heavy distributed setup that is genuinely workable — clone
the database to each region, pull updates on a schedule. But `push` rejects
non-fast-forward updates, `pull` will not auto-merge divergent branches, and clone does
**not** copy users and roles, since `_system` is per-server. It is distribution in the
sense that git is distributed, not in the sense that Cassandra is.

**PostgreSQL has the mature answer**, with the caveat that automatic failover requires
external tooling (Patroni, repmgr) or a managed service. Nobody hand-rolls this any more
and nobody should.

---

## Backup and recovery

| | Mechanism | Online? | Granularity |
|---|---|---|---|
| PostgreSQL | `pg_dump`/`pg_restore` (logical), `pg_basebackup` + WAL archiving (physical) | **Yes** | Full cluster, database, or table; PITR to any moment |
| Neo4j | `neo4j-admin database dump` (offline, all editions); `neo4j-admin database backup` (**Enterprise**, online); `apoc.export.cypher.all` (logical) | Enterprise only | Per database — and `system` must be dumped separately or you lose users and roles |
| LadybugDB | Copy the directory **and** the `.wal`, with the database closed. Or `EXPORT DATABASE` | **No** | Whole database |
| TerminusDB | `bundle` (**includes full history**), Turtle/JSON dumps (current state only), volume tarball (includes `_system`) | Bundle yes; volume snapshot needs the server stopped | Whole database, or per branch |

Two things to flag.

**Neo4j Community has no online backup.** You stop the database to dump it. For a
production system that is either a maintenance window or a reason to buy Enterprise.

**TerminusDB's `bundle` is the only backup format here that preserves history.** A
`schema.json` plus `dump.json` reconstructs the current state and throws away every commit.
If history is why you chose TerminusDB, bundle is the only backup that keeps it.

**PostgreSQL's PITR is the strongest recovery story**, and it is worth being precise about
how it differs from TerminusDB's time travel. PITR *restores* the cluster to a moment — it
is a recovery operation producing a new running database. TerminusDB *queries* any past
commit live, with no restore, and can diff two of them. They solve different problems and
neither substitutes for the other.

---

## Security and access control

| | LadybugDB | Neo4j | TerminusDB | PostgreSQL |
|---|---|---|---|---|
| Authentication | **None** — filesystem permissions | Native users; LDAP/OIDC **Enterprise** | Basic auth, JWT/OIDC | Password, scram, cert, LDAP, GSSAPI, peer |
| Users and roles | No | Users yes; **RBAC Enterprise** | Users, roles, capabilities, organisations | Roles with inheritance |
| Object-level privileges | No | **Enterprise** | 17 named actions, scoped to DB or org | `GRANT`/`REVOKE` on everything |
| Row-level security | No | **Enterprise** (property/label-level) | No | **Yes — RLS policies** |
| Encryption at rest | Filesystem | Filesystem/volume | Filesystem/volume | Filesystem, plus `pgcrypto` for columns |
| Encryption in transit | n/a | TLS | HTTPS | TLS |
| Audit logging | No | Enterprise `security.log` | *Every write is a commit — inherently audited* | `pgaudit` extension |

**LadybugDB has no security model at all.** This is not a gap to be filled in a later
release; it follows from being embedded. Whoever can read the directory has the database.
Any multi-user deployment means writing an API in front of it and doing authorisation
there.

**TerminusDB's model is capability-based** and reasonably well designed: a user gets a role
(a set of actions) scoped to a database or an organisation. Seventeen actions covering
instance/schema/meta/commit read and write, plus `create_database`, `branch`, `rebase`,
`clone`, `fetch`, `push` and `manage_capabilities`. Granting at the organisation level
covers databases created later. The default `admin`/`root` credentials must be changed, and
`anonymous` has no capabilities so it returns 401.

**Neo4j's is the most granular** — Enterprise distinguishes traverse, read and match
privileges at label and property level, which is genuinely powerful — and almost all of it
is Enterprise-only. Community gets users and one implicit role.

**PostgreSQL's is the most complete open-source offering**: role inheritance, grants on
every object type, row-level security policies enforced by the engine, column encryption
via `pgcrypto`, and `pgaudit` for audit trails. TerminusDB gets an honourable mention for
auditability specifically, since every write is a commit attributed to an author — you get
the audit trail whether you asked for it or not.

---

## Observability

| | Available |
|---|---|
| PostgreSQL | `pg_stat_*` views, **`pg_stat_statements`** (the best query-level telemetry of the four), `EXPLAIN ANALYZE`, log-based slow query capture, a large third-party monitoring ecosystem |
| Neo4j | `SHOW TRANSACTIONS`, `TERMINATE TRANSACTION`, `SHOW DATABASES`, `SHOW INDEXES`, `:sysinfo`, `query.log` slow-query logging; **Prometheus and JMX metrics are Enterprise** |
| LadybugDB | `CALL show_tables()`, `table_info()`, `show_indexes()`, `disk_info()`, `file_info()`, `fsm_info()`; per-query compile and execute timings; `EXPLAIN`/`PROFILE`. **No metrics endpoint** |
| TerminusDB | `size()`, `triple_count()`, `transaction_retry_count` in responses, server logs. **No metrics endpoint** |

Neither LadybugDB nor TerminusDB exposes metrics for scraping. For LadybugDB that follows
from being embedded — you instrument the host application. For TerminusDB it is a real gap
in a server product.

---

## Clients and drivers

| | Official clients | Maturity |
|---|---|---|
| PostgreSQL | Every language, several per language | Excellent. Every ORM, every BI tool, every framework |
| Neo4j | Python, JavaScript, Java, Go, .NET, plus Bolt community drivers | Good. Solid async support, managed transactions with retry |
| LadybugDB | Python, Node.js, Java, Rust, Go, C/C++, WebAssembly; Swift/Ruby/Nim community | Young but broad. Python is the flagship — async connections, `:memory:`, Pandas/Polars/Arrow/NetworkX/PyTorch Geometric export |
| TerminusDB | JavaScript v12, **Python v10.2.6** | JS matches the server. **Python is two majors behind**: core CRUD, WOQL and branches work, but there is no GraphQL support and `WOQLSchema` does not know about `@oneOf`, `@unfoldable` or `Foreign`. No official Java, Go, Rust or .NET client |

The TerminusDB Python situation is a genuine adoption blocker for data teams, and worth
weighing seriously. If your team is Python-first, you are using a client that does not know
about features the server has had for two major versions.

A naming quirk worth noting for LadybugDB: the Python package is `ladybug`, the binary and
Rust crate are `lbug`, and the npm package is `@ladybugdb/core`.

---

## Licensing and cost

| | Licence | Free to use commercially? | Where money enters |
|---|---|---|---|
| PostgreSQL | PostgreSQL Licence (BSD-like) | **Yes, entirely** | Hosting and support only |
| LadybugDB | **MIT** | **Yes, entirely** | Nothing — no commercial entity |
| TerminusDB | **Apache 2.0** | **Yes** | TerminusCMS hosted offering |
| Neo4j | GPLv3 (Community) / commercial (Enterprise) | Community yes, with GPL obligations | **Enterprise licence, per instance** |

Neo4j is the only one with a meaningful commercial gate, and the split matters: clustering,
online backup, RBAC, multi-database, LDAP/SSO, property-level security and Prometheus
metrics are all Enterprise. Community Edition is a capable single-instance graph database
and an inadequate production platform for anything with real operational requirements.
Budget for Enterprise or AuraDB, or plan around the limitations deliberately.

Note also the GPLv3 on Community Edition. It is fine for a server you deploy and talk to
over the network, but consult counsel before embedding or redistributing it.

---

## Maturity and project risk

| | Age | Ecosystem | Governance | Risk |
|---|---|---|---|---|
| PostgreSQL | Since 1986 | Enormous | Independent global development group | **Effectively zero** |
| Neo4j | Since 2007 | Large — APOC, GDS, drivers, GraphAcademy | Single vendor, open core | Low technically; commercial dependency for Enterprise |
| TerminusDB | Since 2019 | Small | Single vendor, Apache 2.0 | Moderate — small team, thin client story |
| LadybugDB | Fork, 2025 | Small and new | **Community fork** after Apple acquired the Kuzu team and the project was archived | **Highest** — young fork, unproven continuity |

LadybugDB deserves the extra sentence. The technology is excellent and came out of serious
academic work at Waterloo. But the original team was acquired and the upstream project was
shut down, and what continues is a community fork. That is not a reason to avoid it — MIT
licensing and an embedded model mean you can vendor the version you tested and never
upgrade — but it is a reason not to build a system of record on it. Its natural role is a
component in a pipeline you can replace, not the place your data lives.

Version churn is a related practical concern: the tutorial notes that
`docs.ladybugdb.com` was advertising 0.11.0 while the shipping release was 0.19.1, so check
`lbug --version` rather than the documentation. TerminusDB has the same problem in a
different form — the tutorial documents four specific behaviours where the 12.0.6 server
disagrees with the official docs, including the `xdd:` types silently discarding data.

---

## Hiring and knowledge

| | Finding people who know it |
|---|---|
| PostgreSQL | Trivial. SQL is a baseline skill |
| Neo4j | Feasible. Cypher takes about a day for a SQL developer; GraphAcademy is free and good |
| LadybugDB | Nobody knows it, but anyone who knows Cypher is 80% there. Budget for the dialect differences |
| TerminusDB | Effectively nobody. Document API and GraphQL are learnable in an afternoon; **WOQL is the real barrier** — Datalog with three dialects and unhelpful errors |

This is a real cost and it is routinely underweighted. WOQL in particular is the steepest
learning curve in this comparison by a wide margin, and every non-trivial TerminusDB
question eventually requires it.

---

## Local development experience

All four run in Docker, which is how the tutorials in this repository set them up.

| | Time to first query | UI included |
|---|---|---|
| PostgreSQL | Under a minute | psql; pgAdmin separately |
| Neo4j | ~2 minutes for a healthy container | **Neo4j Browser** at :7474 — the best of the four; it draws the graph you matched |
| TerminusDB | Under a minute | Dashboard at :6363, GraphiQL at `/graphiql/<org>/<db>` (**not** `/api/graphiql/...`, despite the docs) |
| LadybugDB | Build the toolbox image, then instant | Explorer at :8000 — read-only by default, and read-write mode blocks the CLI writer |

Neo4j Browser deserves the credit here. Visualising a matched subgraph is not a
nice-to-have when you are learning graph modelling; it is how you notice your model is
wrong.

The LadybugDB Explorer has an awkward interaction worth knowing before it confuses you:
because only one process may hold the write lock, running Explorer in read-write mode
locks out your shell session, and in read-only mode it cannot create a database — so you
must seed from the CLI first.

---

Next: [09 · Choosing](09-choosing.md)
