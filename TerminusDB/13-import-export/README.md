# 13 — Import & export

Getting data in and out: JSON, CSV, RDF/Turtle, bundles, and volume backups.

The container mounts `../00-setup/data` at `/data`, so anything you put in that folder
is visible to the server, and anything the server writes there appears on your machine.

---

## Contents

1. [JSON — the main road](#1-json--the-main-road)
2. [CSV import](#2-csv-import)
3. [CSV export](#3-csv-export)
4. [RDF / Turtle](#4-rdf--turtle)
5. [Bundles](#5-bundles)
6. [Volume backups](#6-volume-backups)
7. [Choosing a method](#7-choosing-a-method)

---

## 1. JSON — the main road

For most imports, the Document API is the answer. One request, one commit:

```bash
curl -s -u admin:root -X POST \
  "http://localhost:6363/api/document/admin/example?author=import&message=bulk%20load" \
  -H 'Content-Type: application/json' \
  --data-binary @00-setup/dataset/data.json
```

Or through the CLI, reading stdin:

```bash
cat data.json | ../00-setup/tdb.sh doc insert admin/example --message 'bulk load'
```

Key options — full list in [03-documents](../03-documents/):

| Option | Use |
|---|---|
| `full_replace=true` | Wholesale reload in one commit. |
| `raw_json=true` | Stage unvalidated JSON, transform later. |
| `@capture` / `@ref` | Load interlinked documents in one pass. |

Export is the same endpoint:

```bash
# everything, as a JSON array
curl -s -u admin:root \
  "http://localhost:6363/api/document/admin/example?as_list=true" > dump.json

# ids only, much smaller
curl -s -u admin:root \
  "http://localhost:6363/api/document/admin/example?as_list=true&unfold=false" > flat.json

# the schema
curl -s -u admin:root \
  "http://localhost:6363/api/document/admin/example?graph_type=schema&as_list=true" > schema.json
```

Together, `schema.json` plus `dump.json` reconstruct the current state of a database
anywhere — though not its history. For that, use a [bundle](#5-bundles).

## 2. CSV import

WOQL's `Get` reads CSV directly. The mechanics are fiddly, so here is a recipe that
works.

Put the file in the mounted folder:

```csv
name,birthDate
Grace Nolan,1988-02-11
Hugh Barrett,1979-07-03
Iris Kavanagh,1994-12-30
```

The query maps columns to variables and inserts a document per row:

```javascript
// build the AST with the JS client
const q = WOQL.and(
  WOQL.get(
    WOQL.as("name", "v:Name").as("birthDate", "v:Born"),
    WOQL.post("extra-people.csv")
  ),
  WOQL.insert_document(WOQL.doc({ "@type": "Person", name: "v:Name" }))
);
```

Send it as a **multipart** request — the query in a `payload` part, the CSV as a part
whose *field name matches the `post` value*:

```bash
curl -s -u admin:root -X POST http://localhost:6363/api/woql/admin/example \
  -F "payload=@query.json;type=application/json" \
  -F "extra-people.csv=@00-setup/data/extra-people.csv;type=text/csv"
```

where `query.json` is:

```json
{
  "query": { … the AST above … },
  "commit_info": { "author": "import", "message": "csv load" }
}
```

Result:

```json
{"api:status":"api:success",
 "api:variable_names":["Name","Born"],
 "bindings":[{"Name":{"@value":"Grace Nolan"},"Born":{"@value":"1988-02-11"}}, …]}
```

→ three new `Person` documents.

> ### Four things that will bite you
>
> 1. **`file:///data/...` does not work.** A `url` source is fetched over HTTP; a
>    `file://` URL fails with `Name or service not known`. Use a `post` source and
>    upload the file.
> 2. **The multipart field name must equal the `post` value.** `"post": "extra-people.csv"`
>    requires `-F "extra-people.csv=@…"`. Mismatch gives `api:MissingFile`.
> 3. **Author and message go in `commit_info` inside the payload**, not in the query
>    string — multipart requests ignore those. Otherwise:
>    `api:MissingParameter: author`.
> 4. **Use `curl -F "payload=@file"`**, not `-F "payload=<file"`. The `<` form makes
>    curl drop the multipart content type and the server replies
>    `Missing 'Content-Type' header`.
>
> Also: `WOQL.post(name, {type: "csv"})` emits an `options` object, but the server wants
> a list, giving `Type error for json{type:csv} which should be list`. Omit the options
> argument — `format: "csv"` is already set.
>
> 5. **On Windows, use relative paths with `curl -F`.** Git Bash rewrites an absolute
>    path into `/c/Users/...`, which the native `curl.exe` cannot open. The upload then
>    produces an empty response body rather than an error. `cd` to the file's directory
>    and pass a relative path.

A working version of all of this is in [`csv-import.sh`](csv-import.sh):

```bash
./csv-import.sh          # adds 3 people to admin/example
./undo-csv-import.sh     # removes them again
```
```
Importing ../00-setup/data/extra-people.csv ...
imported 3 rows

People now in admin/example:
9 ['Alice Murphy', 'Bob Kelly', …, 'Grace Nolan', 'Hugh Barrett', 'Iris Kavanagh']
```

Every CSV value arrives as `xsd:string`. Convert in the query with `WOQL.typecast`, or
in the schema by choosing `xsd:string` and migrating later.

### The simpler alternative

Honestly, for most one-off imports it is easier to convert CSV to JSON in whatever
language you already use and POST it to the Document API:

```python
import csv, json, requests

with open("extra-people.csv") as f:
    docs = [{"@type": "Person", "name": r["name"], "birthDate": r["birthDate"]}
            for r in csv.DictReader(f)]

requests.post(
    "http://localhost:6363/api/document/admin/example",
    params={"author": "import", "message": "csv load"},
    auth=("admin", "root"),
    json=docs,
)
```

That gives you type conversion, validation and error handling in familiar tools. Use
WOQL `Get` when you want the import to be a *query* — joining against existing data, or
conditionally updating.

## 3. CSV export

There is no CSV export endpoint. Query and format client-side:

```bash
curl -s -u admin:root -X POST http://localhost:6363/api/graphql/admin/example \
  -H 'Content-Type: application/json' \
  -d '{"query":"query { Film { title year genre } }"}' \
| python -c "
import sys, json, csv
rows = json.load(sys.stdin)['data']['Film']
w = csv.DictWriter(sys.stdout, fieldnames=['title','year','genre'])
w.writeheader(); w.writerows(rows)
"
```

GraphQL is the better source here — it returns exactly the columns you asked for.

## 4. RDF / Turtle

TerminusDB is a triple store, so RDF import and export are native. Turtle is the only
supported format.

```bash
# export the schema
../00-setup/tdb.sh triples dump admin/example/local/branch/main/schema > schema.ttl

# export the data
../00-setup/tdb.sh triples dump admin/example/local/branch/main/instance > data.ttl
```

```turtle
@base <terminusdb:///data/> .
@prefix rdf: <http://www.w3.org/1999/02/22-rdf-syntax-ns#> .
@prefix xsd: <http://www.w3.org/2001/XMLSchema#> .
@prefix sys: <http://terminusdb.com/schema/sys#> .
…
```

Import:

```bash
# append
../00-setup/tdb.sh triples load admin/example/local/branch/main/instance /data/extra.ttl

# replace the graph
../00-setup/tdb.sh triples update admin/example/local/branch/main/instance /data/extra.ttl
```

Note the **graph-qualified path** — `…/instance` or `…/schema`, not just the database.

Loaded triples must satisfy the schema, exactly like documents. Turtle export is the
best way to hand data to an external SPARQL or linked-data tool; it is also the clearest
way to see how your documents decompose.

If you plan to publish RDF, set meaningful prefixes at creation time so ids resolve:

```bash
../00-setup/tdb.sh db create admin/linked \
  --data-prefix 'https://example.org/data/' \
  --schema-prefix 'https://example.org/schema#'
```

## 5. Bundles

The native format, and the only one that preserves **history**.

```bash
../00-setup/tdb.sh bundle admin/example -o /data/example.bundle
```
```
Writing to '/data/example.bundle'
Bundle successful
```

The file appears on your machine at `00-setup/data/example.bundle` (~32 KB for the
tutorial dataset).

Restore into a fresh database:

```bash
../00-setup/tdb.sh db create admin/restored
../00-setup/tdb.sh unbundle admin/restored /data/example.bundle
```
```
Unbundling '/data/example.bundle'
Unbundle successful
```

All documents *and* the commit log come back. Bundles are the right choice for
per-database backup, moving a database between servers, and shipping a versioned dataset
to someone else.

> Write bundles to `/data`, not `/tmp` — `/tmp` is inside the container and disappears
> with it.

## 6. Volume backups

For whole-server disaster recovery, snapshot the volume:

```bash
docker compose down

docker run --rm \
  -v terminusdb_tutorial_storage:/storage \
  -v "$PWD":/backup \
  alpine tar czf /backup/terminusdb-backup.tar.gz -C /storage .

docker compose up -d
```

Restore:

```bash
docker compose down -v
docker volume create terminusdb_tutorial_storage
docker run --rm \
  -v terminusdb_tutorial_storage:/storage \
  -v "$PWD":/backup \
  alpine sh -c "cd /storage && tar xzf /backup/terminusdb-backup.tar.gz"
docker compose up -d
```

Stop the server first — copying a live memory-mapped store risks an inconsistent
snapshot. This captures *everything*, including `_system`, so users and roles come back
too, which bundles do not do.

## 7. Choosing a method

| Need | Use |
|---|---|
| Load application data | Document API, JSON, batched |
| Load a spreadsheet | Convert to JSON, or WOQL `Get` if it needs to be a query |
| Move a database between servers | `bundle` / `unbundle`, or `clone` |
| Back up one database | `bundle` |
| Back up the whole server, users included | Volume tarball |
| Publish to the semantic web | `triples dump` (Turtle) |
| Feed a BI tool | GraphQL → CSV |
| Stage messy data | `raw_json=true`, then transform with WOQL |

## Traps

| Trap | Fix |
|---|---|
| `file://` in a WOQL source | Not supported. Upload the file as a `post` part. |
| `api:MissingFile` | Multipart field name must match the `post` value. |
| `api:MissingParameter: author` | Put `commit_info` in the payload for multipart. |
| `Missing 'Content-Type' header` | Use `-F "payload=@file"`, not `-F "payload=<file"`. |
| `Type error … should be list` | Drop the `options` argument from `WOQL.post`. |
| Empty response from a multipart upload on Windows | Git Bash absolute path. `cd` and use a relative one. |
| Bundle "disappeared" | Written to `/tmp` inside the container. Use `/data`. |
| `triples load` rejects the path | Must be graph-qualified: `…/branch/main/instance`. |
| Backup taken while running | Stop the server first. |

## Files here

| File | Purpose |
|---|---|
| [`csv-import.sh`](csv-import.sh) | The verified WOQL `Get` CSV recipe, end to end. |
| [`undo-csv-import.sh`](undo-csv-import.sh) | Restores the canonical dataset. |

**Next:** [14 — Data modeling](../14-data-modeling/)
