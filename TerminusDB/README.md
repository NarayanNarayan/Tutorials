# TerminusDB Tutorial

A complete, hands-on tutorial for **TerminusDB 12** — the document-graph database with
git-like version control built in. Everything runs locally in Docker.

Every command, schema, and query in this tutorial was executed against a live
TerminusDB **12.0.6** server while it was being written. Where the official docs and the
actual server disagree, this tutorial documents *the server*, and says so.

---

## What TerminusDB actually is

Three ideas, and every feature falls out of them:

1. **You read and write JSON documents.** No query language needed for CRUD.
2. **Those documents are stored as a typed graph**, so you can traverse relationships
   without joins, and a schema enforces shape.
3. **The whole database is version-controlled** like git — commits, branches, diffs,
   merges, time travel, clone/push/pull.

That combination is unusual: MongoDB gives you (1), Neo4j gives you (2), and almost
nothing gives you (3) at the database level.

### Three ways to query, one database

| Interface | Best for | Section |
|---|---|---|
| **Document API** | CRUD, bulk load, "give me these documents" | [03](03-documents/) |
| **GraphQL** | Traversal, filtering, app-facing reads | [05](05-graphql/) |
| **WOQL** | Datalog-style logic, joins, updates-as-queries, analytics | [04](04-woql/) |

You do not have to pick one. They read the same data.

---

## Learning path

| # | Section | What you learn |
|---|---|---|
| 00 | [Setup](00-setup/) | Docker install, compose, dashboard, helper scripts, verify |
| 01 | [Fundamentals](01-fundamentals/) | Data model, resource paths, storage internals |
| 02 | [Schema](02-schema/) | The full schema language — classes, keys, types, inheritance |
| 03 | [Documents](03-documents/) | Document API: insert, get, replace, delete, every parameter |
| 04 | [WOQL](04-woql/) | Datalog querying — all 100 operators, 3 dialects |
| 05 | [GraphQL](05-graphql/) | Filters, ordering, paths, backlinks, mutations |
| 06 | [Version control](06-version-control/) | Commits, branches, diff, patch, reset, squash, time travel |
| 07 | [Collaboration](07-collaboration/) | Remotes, clone, push, pull, bundle |
| 08 | [CLI](08-cli/) | Complete command reference |
| 09 | [Clients](09-clients/) | JavaScript and Python |
| 10 | [Administration](10-administration/) | Users, roles, capabilities, organizations |
| 11 | [Schema migration](11-schema-migration/) | Evolving a schema safely |
| 12 | [Performance](12-performance/) | optimize, rollup, indexing, query tuning |
| 13 | [Import & export](13-import-export/) | CSV, JSON, RDF/Turtle, backups |
| 14 | [Data modeling](14-data-modeling/) | Patterns, anti-patterns, worked design |
| 15 | [Reference](15-reference/) | Cheat sheet, errors, troubleshooting |

Sections build on each other. If you only have an hour, do **00 → 02 → 03 → 05**.

---

## Quick start

```bash
cd 00-setup
docker compose up -d
```

Then open the dashboard at **http://localhost:6363/dashboard/** and log in with
`admin` / `root`.

Verify from the command line:

```bash
curl -u admin:root http://localhost:6363/api/info
```

Full details, including the helper scripts used throughout this tutorial, are in
[00-setup](00-setup/).

---

## The dataset

Every section uses one small film domain, so you are never re-learning the data:

```
Person ──cast──> Film <──film── Screening ──venue──> Venue
   │                │                                  │
 address         producer                           location
   ↓                ↓                                  ↓
Address        Studio/Party                       Coordinate
```

It is deliberately small (a handful of documents) so you can hold it in your head, but
it exercises every schema feature: enums, subdocuments, inheritance, tagged unions,
lists, arrays, sets, optional fields, and cardinality constraints.

---

## Conventions

- `admin/example` — the database used throughout (`organization/database`).
- Credentials are `admin` / `root`. Change them for anything real; see [10](10-administration/).
- Shell examples are `bash`. PowerShell equivalents are given where quoting differs,
  which on Windows it usually does.
- Commands prefixed `tdb` use the helper script from [00-setup](00-setup/).

## Version note

Written against **TerminusDB 12.0.6** (store 0.19.8), the `terminusdb/terminusdb-server:v12`
image. The JavaScript client is `@terminusdb/terminusdb-client` v12. The Python client
lags at v10.2.6 — see [09-clients](09-clients/) for what that means in practice.
