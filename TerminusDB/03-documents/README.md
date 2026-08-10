# 03 — Documents

The Document API is how data gets in and out. It is plain REST over JSON, it needs no
query language, and it is the fastest path for bulk loading.

One endpoint does almost everything:

```
/api/document/<resource-path>
```

with `GET` = read, `POST` = insert, `PUT` = replace, `DELETE` = delete.

---

## Contents

1. [Reading](#1-reading)
2. [Read parameters](#2-read-parameters)
3. [Inserting](#3-inserting)
4. [ID capture — inserting a graph at once](#4-id-capture)
5. [Replacing](#5-replacing)
6. [Deleting](#6-deleting)
7. [Commits: author, message, data version](#7-commits)
8. [Schema documents](#8-schema-documents)
9. [Bulk loading](#9-bulk-loading)
10. [Errors](#10-errors)

Every example assumes the seeded `admin/example` from [00-setup](../00-setup/).

---

## 1. Reading

All documents (streamed as JSON lines):

```bash
curl -s -u admin:root "http://localhost:6363/api/document/admin/example"
```

By type, as a JSON array:

```bash
curl -s -u admin:root \
  "http://localhost:6363/api/document/admin/example?type=Film&as_list=true"
```

One document by id:

```bash
curl -s -u admin:root \
  "http://localhost:6363/api/document/admin/example?id=Country/Ireland"
```
```json
{"@id":"Country/Ireland","@type":"Country","name":"Ireland"}
```

Several by id — `ids` takes a JSON array, so it must be URL-encoded:

```bash
curl -s -u admin:root -G "http://localhost:6363/api/document/admin/example" \
  --data-urlencode 'ids=["Country/Ireland","Country/Spain"]' \
  --data-urlencode 'as_list=true'
```

The same thing from the CLI:

```bash
../00-setup/tdb.sh doc get admin/example --type Film --as-list
../00-setup/tdb.sh doc get admin/example --id 'Country/Ireland'
```

> Ids are URI-escaped. `The Tide` is `Film/The%20Tide+2021`. In a shell, quote it;
> in a URL, it is already escaped.

## 2. Read parameters

| Parameter | Default | Effect |
|---|---|---|
| `graph_type` | `instance` | `instance` (data) or `schema`. |
| `type` | — | Only documents of this class. |
| `id` | — | One document. |
| `ids` | — | JSON array of ids. |
| `as_list` | `false` | Return a JSON array instead of a JSON-lines stream. |
| `unfold` | `true` | Expand subdocuments inline. `false` gives ids. |
| `skip` | `0` | Offset. |
| `count` | unlimited | How many to return. |
| `minimized` | `true` | Strip whitespace. |
| `compress_ids` | `true` | Abbreviate ids using the database prefixes. |
| `query` | — | Filter by example (see below). |

Paging:

```bash
curl -s -u admin:root \
  "http://localhost:6363/api/document/admin/example?type=Film&as_list=true&skip=1&count=2"
```

`unfold=false` is much cheaper for export, and shows subdocuments as their path-scoped ids:

```json
{"@id":"Person/P5j…","address":"Person/P5j…/address/Address/5ypv…","name":"Alice Murphy"}
```

### Filter by example

`query` takes a template; documents matching it are returned. Because it is JSON in a
query string, use the `POST` + method-override form:

```bash
curl -s -u admin:root -X POST "http://localhost:6363/api/document/admin/example" \
  -H 'Content-Type: application/json' \
  -H 'X-HTTP-Method-Override: GET' \
  -d '{"type":"Film","query":{"year":2021},"as_list":true,"unfold":false}'
```

Any read parameter can go in that JSON body. The template matches on equality only —
for ranges, text search or traversal use [GraphQL](../05-graphql/) or
[WOQL](../04-woql/).

## 3. Inserting

`POST` a single document or an array:

```bash
curl -s -u admin:root -X POST \
  "http://localhost:6363/api/document/admin/example?author=me&message=add%20country" \
  -H 'Content-Type: application/json' \
  -d '[{"@type":"Country","name":"France"}]'
```
```json
["terminusdb:///data/Country/France"]
```

The response is the list of ids created. Supply `@id` yourself to control it; otherwise
it comes from the class's [`@key`](../02-schema/#5-key-strategies--key).

From the CLI, with `--data` or on stdin:

```bash
../00-setup/tdb.sh doc insert admin/example \
  --data '{"@type":"Country","name":"France"}' \
  --author me --message 'add country'
```

### Insert parameters

| Parameter | Default | Effect |
|---|---|---|
| `author`, `message` | — | Recorded on the commit. |
| `graph_type` | `instance` | Insert into the schema graph instead. |
| `full_replace` | `false` | Delete everything at this location first. |
| `raw_json` | `false` | Store as unchecked JSON documents. |
| `merge_repeats` | `false` | Merge repeated ids in the payload into one document. |
| `overwrite` | `false` | Upsert: replace where the id already exists. |
| `require_migration` | `false` | Fail unless the change is an inferrable migration. |
| `allow_destructive_migration` | `false` | Permit a destructive inferred migration. |

`full_replace=true` is the "reload from scratch" switch and is what `seed.sh` uses for
the schema. It replaces content in a single atomic commit.

## 4. ID capture

Inserting documents that reference each other used to mean two round trips: insert the
targets, read back their generated ids, then insert the referrers. `@capture` and
`@ref` do it in one request:

```json
[
  { "@type": "Person", "@capture": "p_alice", "name": "Alice Murphy" },
  { "@type": "Studio", "@capture": "s_lumen", "name": "Lumen Pictures" },
  {
    "@type": "Film",
    "title": "The Tide",
    "year": 2021,
    "genre": "sci_fi",
    "chapters": ["Arrival"],
    "seatGrid": [[1]],
    "cast": [{ "@ref": "p_alice" }],
    "producer": { "@ref": "s_lumen" }
  }
]
```

- `@capture` names the id that this document will be given.
- `@ref` uses that name wherever an id is expected.
- Order does not matter — a document may reference something defined later.
- Self-references work.
- Names are scoped to **one request**. They are not stored and cannot be reused later.
- Reusing a capture name in the same request is an error (`api:CaptureIdAlreadyBound`).

This is how [`dataset/data.json`](../00-setup/dataset/data.json) inserts the entire
graph — people, studios, films, venues, screenings, reviews — in a single atomic commit.

## 5. Replacing

`PUT` replaces documents wholesale. The document must already exist:

```bash
curl -s -u admin:root -X PUT \
  "http://localhost:6363/api/document/admin/example?author=me&message=fix" \
  -H 'Content-Type: application/json' \
  -d '[{"@id":"Country/France","@type":"Country","name":"France"}]'
```

Against a missing document you get:

```json
{"@type":"api:ReplaceDocumentErrorResponse",
 "api:error":{"@type":"api:DocumentNotFound","api:document_id":"terminusdb:///data/Country/Peru"},
 "api:message":"Document not found: …"}
```

Add `create=true` to make it an upsert:

```bash
curl -s -u admin:root -X PUT \
  "http://localhost:6363/api/document/admin/example?author=me&message=upsert&create=true" \
  -H 'Content-Type: application/json' \
  -d '[{"@type":"Country","name":"France"}]'
```

**Replace is not merge.** Properties absent from the payload are removed. To change one
field, read the document, modify it, and put it back — or use a
[WOQL update](../04-woql/), which can change a single triple.

Classes with a derived key (`Lexical`, `Hash`, `ValueHash`) do not need an explicit
`@id` — it is recomputed from the content, which is what makes `create=true` a natural
upsert-by-natural-key.

## 6. Deleting

By id:

```bash
curl -s -u admin:root -X DELETE \
  "http://localhost:6363/api/document/admin/example?author=me&message=remove&id=Country/France"
```

Several at once — send a JSON array of ids as the body:

```bash
curl -s -u admin:root -X DELETE \
  "http://localhost:6363/api/document/admin/example?author=me&message=remove" \
  -H 'Content-Type: application/json' \
  -d '["Country/France","Country/Peru"]'
```

Everything of one type, or everything at all:

```bash
../00-setup/tdb.sh doc delete admin/example --type Review --message 'drop reviews'
../00-setup/tdb.sh doc delete admin/example --nuke --message 'empty the branch'
```

Deleting a document that others reference leaves **dangling references** —
TerminusDB does not cascade. The exception is subdocuments, which are owned and are
removed with their parent. Nothing is truly gone in any case: earlier commits still
hold it, which is what [time travel](../06-version-control/) reads.

## 7. Commits

Every write is a commit. `author` and `message` are query parameters on every write
endpoint:

```
?author=alice&message=import%20from%20vendor%20feed
```

They default to something unhelpful, so set them — they are your audit trail.

Successful writes return the new commit in a header:

```
Terminusdb-Data-Version: branch:8jqmek455xx0xu8rsvyosxoitktfhtp
```

Capture it and you can diff against it, read from it later, or pass it back as
`TerminusDB-Data-Version` on a subsequent request for optimistic concurrency — the
write fails if someone else has committed in the meantime.

## 8. Schema documents

The schema graph uses the same endpoint with `graph_type=schema`:

```bash
# read the whole schema
curl -s -u admin:root \
  "http://localhost:6363/api/document/admin/example?graph_type=schema&as_list=true"

# add a class
curl -s -u admin:root -X POST \
  "http://localhost:6363/api/document/admin/example?graph_type=schema&author=me&message=add" \
  -H 'Content-Type: application/json' \
  -d '{"@type":"Class","@id":"Award","@key":{"@type":"Lexical","@fields":["name"]},"name":"xsd:string"}'
```

There is also `/api/schema/<path>`, which returns classes with **inherited properties
resolved** — handy for building forms:

```bash
curl -s -u admin:root "http://localhost:6363/api/schema/admin/example?type=Person"
```

## 9. Bulk loading

For anything large:

1. **One request, many documents.** Send an array, not a document per request. Each
   request is a commit; ten thousand commits are ten thousand layers.
2. **Use `@capture`/`@ref`** rather than insert-then-link round trips.
3. **`full_replace=true`** for a clean reload.
4. **Consider `raw_json=true`** to stage messy data, then transform it with WOQL.
5. **`optimize` afterwards** to collapse the layers you just created —
   see [12-performance](../12-performance/).

```bash
curl -s -u admin:root -X POST \
  "http://localhost:6363/api/document/admin/example?author=import&message=bulk%20load" \
  -H 'Content-Type: application/json' \
  --data-binary @big-file.json
```

The CLI reads stdin, so streaming works too:

```bash
cat big-file.json | ../00-setup/tdb.sh doc insert admin/example --message 'bulk load'
```

## 10. Errors

Errors are JSON with an `api:status` of `api:failure` and a typed `api:error`.

**Missing mandatory property:**

```json
{"@type":"api:SchemaCheckFailure",
 "api:witnesses":[{"@type":"required_field_does_not_exist_in_document",
                   "field":"terminusdb:///schema#title"}]}
```

**Bad datatype:**

```json
{"@type":"could_not_interpret_as_type",
 "type":"http://www.w3.org/2001/XMLSchema#gMonthDay","value":"--12-25"}
```

**Cardinality violation:**

```json
{"@type":"cardinality_violation","@id":"…","@cardinality":0}
```

**Unknown class** — usually a typo, or you forgot to load the schema:

```json
{"@type":"api:SchemaCheckFailure",
 "api:witnesses":[{"@type":"unknown_type_encountered","type":"…#Flim"}]}
```

Common causes, in the order they actually happen: a bare property that needed
`Optional`; a subdocument you tried to write on its own; an enum value that is not in
`@value`; an `xdd:` type (see the [warning in 02](../02-schema/#4-datatypes)).

Set `TERMINUSDB_EXPOSE_STACK_TRACES=true` while learning for far more detail.

---

## Exercises

1. Fetch only films from 2021, without GraphQL or WOQL.
2. Insert a new `Person` and a new `Film` starring them, in one request and one commit.
3. Change `Film/Salt%20Roads+2019`'s budget without disturbing its other fields.
4. Delete every `Review`, then prove the data still exists in history.

<details>
<summary>Answers</summary>

1. `POST` with `X-HTTP-Method-Override: GET` and body
   `{"type":"Film","query":{"year":2021},"as_list":true}`.
2. One `POST` with an array: the `Person` carrying `"@capture":"p_new"`, and the `Film`
   with `"cast":[{"@ref":"p_new"}]`.
3. `GET` it, edit `budget`, `PUT` the whole document back. A bare `PUT` of just the
   budget would delete every other property — replace is not merge.
4. `doc delete admin/example --type Review`, then read the same type from
   `admin/example/local/commit/<earlier-commit>` — see
   [06-version-control](../06-version-control/).

</details>

**Next:** [04 — WOQL](../04-woql/)
