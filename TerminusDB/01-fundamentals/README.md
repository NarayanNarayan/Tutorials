# 01 — Fundamentals

The mental model. Twenty minutes here saves hours later, because TerminusDB's
resource paths, its storage engine, and its version control are all the same idea
wearing different clothes.

**Prerequisite:** [00-setup](../00-setup/) done and `admin/example` seeded.

---

## 1. Documents that are secretly a graph

You write JSON:

```json
{
  "@type": "Film",
  "@id": "Film/The%20Tide+2021",
  "title": "The Tide",
  "year": 2021,
  "cast": ["Person/P5jPWF23BY0k51Na", "Person/eqhgj4QzKp04j5-W"]
}
```

TerminusDB stores triples:

```
Film/The%20Tide+2021  rdf:type          @schema:Film
Film/The%20Tide+2021  @schema:title     "The Tide"^^xsd:string
Film/The%20Tide+2021  @schema:year      2021^^xsd:integer
Film/The%20Tide+2021  @schema:cast      Person/P5jPWF23BY0k51Na
Film/The%20Tide+2021  @schema:cast      Person/eqhgj4QzKp04j5-W
```

That is not a metaphor. You can see it — this dumps every triple in the database:

```bash
../00-setup/tdb.sh query admin/example "t(S, P, O)"
```

The consequence: a reference like `cast` is an **edge**, not a foreign key. Following
it costs a pointer hop, not a join. And because a document is just "the triples whose
subject is this id", the same data is legitimately a document *and* a graph. You pick
the view that suits the question.

## 2. Terminology

| Term | Meaning |
|---|---|
| **Organization** | Namespace owning databases. Default: `admin`. |
| **Database** | Also called a *data product*. Holds schema + data + full history. |
| **Repository** | A copy of a database. `local` is yours; remotes are others'. |
| **Branch** | A named, moving pointer to a commit. Default: `main`. |
| **Commit** | An immutable snapshot with author, message, timestamp, parent. |
| **Graph** | Within a commit: `instance` (your data) or `schema` (your types). |
| **Layer** | The physical storage unit — an immutable delta. |

The important one is **graph**: schema and data are two graphs inside the same commit.
Change a class and change a document in one request, and they land in one atomic commit.
Schema changes are versioned exactly like data changes.

## 3. Resource paths

Nearly every CLI command and API URL takes a *resource path*. The full form:

```
<organization>/<database>/<repository>/<type>/<name>
```

Short forms expand predictably:

| You write | Means |
|---|---|
| `admin/example` | `admin/example/local/branch/main` |
| `admin/example/local/branch/dev` | the `dev` branch |
| `admin/example/local/commit/o9cjs8n…` | one specific commit (read-only) |
| `admin/example/local/branch/main/instance` | just the data graph |
| `admin/example/local/branch/main/schema` | just the schema graph |
| `admin/example/_meta` | the database's metadata graph |
| `admin/example/local/_commits` | the commit graph — history as queryable data |
| `_system` | the server's own database: users, roles, orgs |

The same string works in the CLI and in an API URL:

```bash
../00-setup/tdb.sh doc get admin/example/local/branch/main --type Film
```
```bash
curl -u admin:root "http://localhost:6363/api/document/admin/example/local/branch/main?type=Film"
```

This is why time travel needs no special API. Swap `branch/main` for
`commit/<id>` and every read endpoint reads the past:

```bash
curl -u admin:root "http://localhost:6363/api/document/admin/example/local/commit/<id>?type=Film"
```

Details in [06-version-control](../06-version-control/).

## 4. Identity

Every document has an `@id`. How it is generated is your choice, declared per class
with `@key` — covered fully in [02-schema](../02-schema/). What matters now:

- IDs are **URIs**. `Film/The%20Tide+2021` abbreviates
  `terminusdb:///data/Film/The%20Tide+2021`.
- Displayed IDs are compressed against the database's prefixes. Ask for
  `compress_ids=false` to see them expanded.
- IDs are URI-escaped: the space in `The Tide` becomes `%20`. When you pass an id on a
  command line or in a URL, use the escaped form.
- Subdocument ids are **path-scoped to their parent**:
  `Person/P5jPWF23BY0k51Na/address/Address/5ypv29WSL68oPq-g`. A subdocument cannot be
  addressed independently of its owner, by construction.

## 5. Storage: immutable layers

A commit does not rewrite anything. It appends an immutable **layer** holding the
additions and removals relative to its parent. A branch is a pointer to the newest
layer; reading walks the chain.

```
   layer 1            layer 2            layer 3
  (schema)   ←──     (+8 docs)   ←──   (+1 doc, −1 doc)   ←── main
```

This one design decision explains most of TerminusDB's behaviour:

- **Commits, branches and diffs are cheap** — branching writes a pointer.
- **History is free** — old layers are the history; nothing is copied.
- **Reads get slower as layers accumulate**, which is why
  [`optimize` and `rollup`](../12-performance/) exist to squash chains down.
- **Writes are atomic** — a layer becomes visible only when complete.
- **Storage grows** until you `optimize`, since deleted data is still in older layers.

The engine underneath is `terminusdb_store` (0.19.8 in this image), a succinct
RDF triple store: dictionary-encoded, bit-packed, memory-mappable.

## 6. What the internal encoding looks like

Worth seeing once, because it explains several later surprises.

```bash
../00-setup/tdb.sh query admin/example "t(S, P, O)"
```

Selected rows from the tutorial dataset:

```
Film/The%20Tide+2021   @schema:budget    2400001r2^^xsd:decimal
Film/The%20Tide+2021   @schema:chapters  Cons/nGR0MXkCHjqi37V_
Film/The%20Tide+2021   @schema:seatGrid  Array_-n-N56F7LSYXwwFQ
Film/The%20Tide+2021   @schema:genre     @schema:Genre/sci_fi
Cons/nGR0MXkCHjqi37V_  rdf:first         "Arrival"^^xsd:string
Cons/nGR0MXkCHjqi37V_  rdf:rest          Cons/5eYiKszchDW8kH1h
Array_-n-N56F7LSYXwwFQ sys:index         0^^xsd:nonNegativeInteger
Array_-n-N56F7LSYXwwFQ sys:index2        0^^xsd:nonNegativeInteger
Array_-n-N56F7LSYXwwFQ sys:value         1^^xsd:integer
```

Four things to take away:

1. **`List` becomes an RDF linked list** of `Cons` cells with `rdf:first`/`rdf:rest`.
   Order is preserved structurally, which is why lists cost more than sets.
2. **`Array` becomes indexed nodes** — one node per cell, with `sys:index`,
   `sys:index2`, … per dimension.
3. **`Set` is just repeated triples** with the same predicate. No ordering, no
   duplicates, cheapest of the three.
4. **Decimals are exact rationals.** `1200000.50` is stored `2400001r2` —
   2400001/2. TerminusDB does not round-trip your money through a float.

Enum values are nodes in the schema namespace (`@schema:Genre/sci_fi`), not strings —
so a typo in an enum is a type error, not a silently-accepted value.

## 7. Prefixes

Each database carries a prefix map. The defaults:

| Prefix | Expands to | Used for |
|---|---|---|
| `@base` | `terminusdb:///data/` | instance data ids |
| `@schema` | `terminusdb:///schema#` | class and property ids |

Plus the built-ins, visible in any Turtle dump:

```
rdf:  http://www.w3.org/1999/02/22-rdf-syntax-ns#
rdfs: http://www.w3.org/2000/01/rdf-schema#
xsd:  http://www.w3.org/2001/XMLSchema#
xdd:  http://terminusdb.com/schema/xdd#
sys:  http://terminusdb.com/schema/sys#
woql: http://terminusdb.com/schema/woql#
json: http://terminusdb.com/schema/json#
api:  http://terminusdb.com/schema/api#
vio:  http://terminusdb.com/schema/vio#
owl:  http://www.w3.org/2002/07/owl#
```

Set your own at creation time if you want real, resolvable URIs:

```bash
../00-setup/tdb.sh db create admin/linked \
  --data-prefix   'https://example.org/data/' \
  --schema-prefix 'https://example.org/schema#'
```

Prefixes matter more than they look: they decide whether your ids are meaningful
outside your server. `terminusdb:///data/` is fine for an application database;
publishing linked data wants a domain you control.

## 8. Three query interfaces, one graph

| | Document API | GraphQL | WOQL |
|---|---|---|---|
| Shape | REST + JSON | GraphQL | Datalog |
| Best at | CRUD, bulk load | traversal, filtering | logic, joins, analytics |
| Writes | yes | yes (mutations) | yes |
| Schema-aware | yes | yes, generated | yes |
| Time travel | yes, via path | yes, via path | yes, via path |
| Section | [03](../03-documents/) | [05](../05-graphql/) | [04](../04-woql/) |

Rule of thumb: **Document API to get data in, GraphQL to get data out, WOQL when the
question is genuinely a question** — recursive traversal, aggregation, or a
conditional bulk update.

---

## Check yourself

1. Where does the data for `admin/example` live on disk, and what should you back up?
2. What is `admin/example/local/commit/abc123` and what can you not do with it?
3. Why does `List` cost more to store than `Set`?
4. Your database grew after you deleted a thousand documents. Why?

<details>
<summary>Answers</summary>

1. In the Docker volume `terminusdb_tutorial_storage`, mounted at
   `/app/terminusdb/storage`. Back up the volume (or use `bundle`), never the container.
2. A read-only view of the database at that commit. You can query it and diff it; you
   cannot write to it. Branch from it if you want to change things.
3. A `List` is an RDF linked list — every element becomes a `Cons` node with
   `rdf:first`/`rdf:rest` triples. A `Set` is just repeated triples on one predicate.
4. Deletion appends a new layer recording the removals; the old layers still hold the
   data, because that is what makes history possible. `optimize` reclaims it.

</details>

**Next:** [02 — Schema](../02-schema/)
