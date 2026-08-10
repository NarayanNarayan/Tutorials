# 15 — Reference

Cheat sheet, endpoint list, error catalogue, and the collected traps from every section.

---

## Contents

1. [Cheat sheet](#1-cheat-sheet)
2. [HTTP API endpoints](#2-http-api-endpoints)
3. [URLs worth bookmarking](#3-urls-worth-bookmarking)
4. [Schema quick reference](#4-schema-quick-reference)
5. [Errors](#5-errors)
6. [Every trap in this tutorial](#6-every-trap-in-this-tutorial)
7. [Troubleshooting](#7-troubleshooting)

---

## 1. Cheat sheet

```bash
# --- server ---------------------------------------------------------------
docker compose up -d                       # start
docker compose down                        # stop, keep data
docker compose down -v                     # stop, DELETE data
curl -u admin:root localhost:6363/api/info # version
curl localhost:6363/api/ok                 # liveness, no auth

# --- CLI wrapper ----------------------------------------------------------
./tdb.sh <command>                         # bash
.\tdb.ps1 <command>                        # PowerShell

# --- databases ------------------------------------------------------------
./tdb.sh db create admin/mydb --label 'My DB'
./tdb.sh db list --branches
./tdb.sh db delete admin/mydb

# --- documents ------------------------------------------------------------
./tdb.sh doc get admin/example --type Film --as-list
./tdb.sh doc get admin/example --id 'Film/The%20Tide+2021'
./tdb.sh doc insert admin/example --data '{"@type":"Country","name":"France"}'
./tdb.sh doc delete admin/example --id 'Country/France'

curl -u admin:root "localhost:6363/api/document/admin/example?type=Film&as_list=true"
curl -u admin:root -X POST "localhost:6363/api/document/admin/example?author=me&message=add" \
  -H 'Content-Type: application/json' -d '[{"@type":"Country","name":"France"}]'

# --- schema ---------------------------------------------------------------
curl -u admin:root "localhost:6363/api/document/admin/example?graph_type=schema&as_list=true"

# --- GraphQL --------------------------------------------------------------
curl -u admin:root -X POST localhost:6363/api/graphql/admin/example \
  -H 'Content-Type: application/json' -d '{"query":"query { Film { title } }"}'

# --- WOQL -----------------------------------------------------------------
./tdb.sh query admin/example "t(S, P, O)"
curl -u admin:root -X POST localhost:6363/api/woql/admin/example \
  -H 'Content-Type: application/json' --data-binary @query.json

# --- version control ------------------------------------------------------
./tdb.sh log admin/example
./tdb.sh history admin/example --id 'Film/The%20Tide+2021'
./tdb.sh branch create admin/example/local/branch/dev --origin admin/example/local/branch/main
./tdb.sh diff admin/example --before-commit main --after-commit dev
./tdb.sh apply admin/example --before-commit <ancestor> --after-commit dev -a me -m 'merge'
./tdb.sh reset admin/example/local/branch/main admin/example/local/commit/<id>
./tdb.sh squash admin/example/local/branch/dev -a me -m 'squash'

# --- remotes --------------------------------------------------------------
./tdb.sh clone http://host:6363/admin/example admin/copy --user admin --password root
./tdb.sh push admin/copy --user admin --password root
./tdb.sh pull admin/copy --user admin --password root

# --- import / export ------------------------------------------------------
./tdb.sh bundle admin/example -o /data/example.bundle
./tdb.sh unbundle admin/restored /data/example.bundle
./tdb.sh triples dump admin/example/local/branch/main/schema

# --- admin ----------------------------------------------------------------
./tdb.sh user create alice --password secret
./tdb.sh role create reader instance_read_access schema_read_access
./tdb.sh capability grant alice admin/example reader

# --- maintenance ----------------------------------------------------------
./tdb.sh optimize admin/example
./tdb.sh rollup admin/example
./tdb.sh query admin/example "size('admin/example', S)"
```

## 2. HTTP API endpoints

All under `http://localhost:6363`, all authenticated with basic auth unless noted.

| Endpoint | Methods | Purpose |
|---|---|---|
| `/api/info` | GET | Version info |
| `/api/ok` | GET | Liveness — **no auth** |
| `/api/db/<org>/<db>` | POST, DELETE, PUT | Create, delete, update a database |
| `/api/document/<path>` | GET, POST, PUT, DELETE | Documents and schema |
| `/api/schema/<path>` | GET, POST | Class frames; toggle schema checking |
| `/api/graphql/<org>/<db>` | POST | GraphQL queries and mutations |
| `/api/woql/<path>` | POST | WOQL queries |
| `/api/log/<path>` | GET | Commit log |
| `/api/history/<path>` | GET | Document history |
| `/api/diff` | POST | Diff commits or JSON |
| `/api/patch` | POST | Apply a patch to a document |
| `/api/apply/<path>` | POST | Apply a commit diff to a branch |
| `/api/branch/<path>` | POST, DELETE | Branches |
| `/api/reset/<path>` | POST | Move a branch pointer |
| `/api/squash/<path>` | POST | Squash history |
| `/api/rebase/<path>` | POST | Rebase |
| `/api/optimize/<path>` | POST | Compact layers |
| `/api/migration/<path>` | POST | Schema migration |
| `/api/clone/<org>/<db>` | POST | Clone a remote |
| `/api/push/<path>`, `/api/pull/<path>`, `/api/fetch/<path>` | POST | Sync |
| `/api/remote/<path>` | GET, POST, PUT, DELETE | Remotes |
| `/api/pack/<path>`, `/api/unpack/<path>` | POST | Bundle transfer |
| `/api/triples/<graph>` | GET, POST, PUT | Turtle dump and load |
| `/api/prefixes/<path>`, `/api/prefix/<path>` | GET | Prefix map |
| `/api/user`, `/api/users` | GET, POST, DELETE | Users |
| `/api/roles` | GET, POST, PUT, DELETE | Roles |
| `/api/capabilities` | POST | Grant and revoke |
| `/api/organization`, `/api/organizations` | GET, POST, DELETE | Organizations |
| `/api/user_organizations` | GET | Organizations for a user |
| `/api/files` | POST | File upload |
| `/api/index` | POST | Semantic indexing (needs an indexer endpoint) |

Write endpoints accept `author` and `message` and return
`Terminusdb-Data-Version: branch:<commit>`.

## 3. URLs worth bookmarking

| URL | What |
|---|---|
| `http://localhost:6363/` | Redirects to the dashboard |
| `http://localhost:6363/dashboard/` | Web UI |
| `http://localhost:6363/graphiql/admin/example` | GraphiQL explorer — **no `/api/`** |
| `http://localhost:6363/api/graphql/admin/example` | GraphQL endpoint — **with `/api/`** |

## 4. Schema quick reference

```json
{ "@type": "@context",
  "@base": "terminusdb:///data/",
  "@schema": "terminusdb:///schema#" }

{ "@type": "Class", "@id": "Name",
  "@key":  { "@type": "Random" | "Lexical" | "Hash" | "ValueHash", "@fields": [...] },
  "@documentation": { "@comment": "...", "@properties": { "field": "..." } },
  "@subdocument": [], "@abstract": [], "@unfoldable": [],
  "@inherits": ["Parent"],
  "@oneOf": [{ "a": "xsd:string", "b": "xsd:integer" }],
  "@metadata": { "anything": true },

  "mandatory": "xsd:string",
  "optional":  { "@type": "Optional", "@class": "xsd:date" },
  "set":       { "@type": "Set",   "@class": "Person",
                 "@min_cardinality": 1, "@max_cardinality": 5 },
  "list":      { "@type": "List",  "@class": "xsd:string" },
  "array":     { "@type": "Array", "@dimensions": 2, "@class": "xsd:integer" },
  "json":      { "@type": "Optional", "@class": "sys:JSON" } }

{ "@type": "Enum", "@id": "Colour", "@value": ["red", "green"] }
{ "@type": "TaggedUnion", "@id": "Choice", "a": "xsd:string", "none": "sys:Unit" }
{ "@type": "Foreign", "@id": "External" }
```

**Datatypes:** `xsd:string` `boolean` `integer` `decimal` `double` `float` `date`
`dateTime` `time` `gYear` `gMonth` `gDay` `gYearMonth` `duration` `anyURI`
`base64Binary` `hexBinary` `nonNegativeInteger` `positiveInteger` `long` `int` `short`
`byte`, plus `rdf:langString`, `sys:JSON`, `sys:Unit`.
**Avoid `xdd:` — it silently drops values in 12.0.6.**

## 5. Errors

| `@type` | Meaning | Usual cause |
|---|---|---|
| `api:SchemaCheckFailure` | Document violates the schema | Missing mandatory field, wrong type, bad enum value |
| `required_field_does_not_exist_in_document` | Missing mandatory property | Needed `Optional` |
| `could_not_interpret_as_type` | Literal does not parse | Wrong date/number format |
| `unknown_type_encountered` | No such class | Typo, or schema not loaded |
| `cardinality_violation` | Too few or too many | `@min_cardinality` / `@max_cardinality` |
| `api:DocumentNotFound` | No such document | Wrong id, or an under-encoded `%20` / `+` |
| `api:DocumentIdAlreadyExists` | Insert collided | Use `PUT`, or `overwrite=true` |
| `api:CaptureIdAlreadyBound` | Duplicate `@capture` name | Reused a name in one request |
| `api:NoViableMode` | WOQL cannot bind a variable | No generator before a test |
| `api:WOQLSyntaxError` | Bad WOQL | Wrong dialect — `v:X` in the CLI |
| `api:UnknownSchemaMigrationOperation` | Bad migration op | Wrong field name (e.g. `class` for `ExpandEnum`) |
| `api:UpcastNotASchemaWeakening` | Upcast made it stricter | Use `CastClassProperty` |
| `api:forbidden` | Missing capability | Grant the named action |
| `api:MissingFile` | Multipart part not found | Field name must equal the `post` value |
| `api:MissingParameter` | Required parameter absent | `commit_info` for multipart |
| `api:UnknownDatabase` | No such database | Check org/db, and client argument order |

Turn on detail while learning:

```yaml
environment:
  TERMINUSDB_EXPOSE_STACK_TRACES: "true"
  TERMINUSDB_LOG_LEVEL: "debug"
```

## 6. Every trap in this tutorial

**Setup**
- The CLI binary is not on `$PATH`; it is `/app/terminusdb/terminusdb`.
- Git Bash rewrites `/app/...` — use `tdb.sh` or `//app/...`.
- `TERMINUSDB_ADMIN_PASS` applies only at first start; afterwards use `user password`.
- GraphiQL is `/graphiql/<org>/<db>`, not `/api/graphiql/...`.

**Schema**
- Bare properties are **mandatory**; `Optional` is opt-in.
- There is no `null` — omit the key.
- An empty `Set` is stored as nothing.
- `xdd:` types silently discard data.
- `@unfoldable` belongs to the class being pointed *at*, and is not recursive.
- Property-level `@unfold` did not work in 12.0.6.

**Documents**
- `PUT` replaces wholesale; omitted properties are deleted.
- `@capture` names live for one request only.
- Deletes do not cascade, except for subdocuments.
- Ids containing `%20` and `+` must be **double-encoded** in a hand-built query string
  (`%2520`, `%2B`) — or pass them literally via `--data-urlencode` or the CLI.

**WOQL**
- Three dialects: CLI uses `X` and full IRIs; clients use `v:X` and `@schema:`.
- `"@schema:title"` in the CLI silently matches nothing.
- `order_by("v:Y","desc",q)` sorts ascending — direction must be a pair.
- `distinct` needs a `select` to actually dedupe.
- Comparisons need a generator first, or `api:NoViableMode`.
- `triple_count`/`size` take a resource path, not a graph name.

**GraphQL**
- `BigInt` filter values are **strings**: `{ gt: "2000" }`.
- `ASC`/`DESC` are unquoted enums.
- Abstract classes need `include_children: true`.
- Inline fragments (`... on Studio`) are rejected — classes are objects, not interfaces.
- `anyOfTerms` does not do "any" with multiple terms; use `_or`.
- `allOfTerms` is case-sensitive.
- Paths use bare property names, no `@schema:`.

**Version control**
- `apply` is a patch, not a three-way merge. Diff from the **common ancestor** or you
  will delete data.
- `squash` does not move the branch; `reset` afterwards.
- Commit paths are read-only.

**Migration**
- `ExpandEnum` uses `enum`, not `class`.
- `Upcast` only weakens; use `Cast` to convert types.
- Mandatory new properties need a `default`.
- `ChangeKey` rewrites every id.

**Clients**
- JS write methods are positional: `(json, params, dbId, message)`.
- Author comes from `client.author()`.
- Python installs 10.2.4 on Python 3.12+; it works against server 12.
- Neither client speaks GraphQL — use `fetch`/`requests`.

**Import/export**
- `file://` sources are not supported.
- Multipart needs `commit_info` in the payload and `-F "payload=@file"`.
- Bundles written to `/tmp` vanish with the container; use `/data`.

## 7. Troubleshooting

| Symptom | Check |
|---|---|
| 401 on everything | Credentials; `TERMINUSDB_ADMIN_PASS` changes after init do nothing. |
| 403 with an action name | Grant that action — the message names it exactly. |
| "Document not found" on a document you can see | Id encoding. `%20` → `%2520`, `+` → `%2B`. |
| Schema check failure on a field you did set | It is probably `xdd:`-typed, or the wrong literal format. |
| GraphQL filter type error | Quote `BigInt`/`BigFloat` values. |
| WOQL returns nothing, no error | Wrong dialect — `@schema:` prefix in the CLI. |
| Merge lost data | `apply` from your own head instead of the ancestor. Reset and redo. |
| Database growing after deletes | Expected. `optimize`. |
| Slow reads | Layer depth, `unfold`, Docker memory limit. |
| Container OOM-restarting | Docker Desktop defaults to 2 GB. Raise it. |
| Port 6363 in use | Change the host side of the port mapping. |

---

## Further reading

- Official docs — <https://terminusdb.org/docs/>
- Source — <https://github.com/terminusdb/terminusdb>
- Schema reference — <https://terminusdb.org/docs/schema-reference-guide/>
- JS client — <https://github.com/terminusdb/terminusdb-client-js>
- Python client — <https://github.com/terminusdb/terminusdb-client-python>

When documentation and server disagree, the server wins. Two useful ways to ask it
directly:

```bash
# what does this command actually take?
./tdb.sh <command> --help

# what does the GraphQL API actually expose?
curl -u admin:root -X POST localhost:6363/api/graphql/admin/example \
  -H 'Content-Type: application/json' \
  -d '{"query":"query { __schema { queryType { fields { name } } } }"}'
```

**Back to:** [tutorial index](../README.md)
