# 05 — GraphQL

TerminusDB generates a complete GraphQL API from your schema. No resolvers, no code
generation step, no separate server — add a class and it is queryable immediately.

For application reads this is usually the best interface: traversal is natural,
filtering is expressive, and every GraphQL client and IDE already understands it.

**Endpoint:**

```
POST http://localhost:6363/api/graphql/<organization>/<database>
```

For the tutorial database: `http://localhost:6363/api/graphql/admin/example`

Everything below was run against that endpoint on 12.0.6.

---

## Contents

1. [Your first query](#1-your-first-query)
2. [What gets generated](#2-what-gets-generated)
3. [Arguments](#3-arguments)
4. [Filtering](#4-filtering)
5. [Ordering, paging, counting](#5-ordering-paging-counting)
6. [Traversal](#6-traversal)
7. [Backlinks](#7-backlinks)
8. [Path queries](#8-path-queries)
9. [Special fields](#9-special-fields)
10. [Inheritance](#10-inheritance)
11. [Mutations](#11-mutations)
12. [Querying other branches and commits](#12-querying-other-branches-and-commits)
13. [Traps](#13-traps)

---

## 1. Your first query

```bash
curl -s -u admin:root -X POST http://localhost:6363/api/graphql/admin/example \
  -H 'Content-Type: application/json' \
  -d '{"query":"query { Film { title year genre } }"}'
```

```json
{"data":{"Film":[
  {"title":"Night Shift","year":2022,"genre":"thriller"},
  {"title":"Paper Moonlight","year":2018,"genre":"comedy"},
  {"title":"Salt Roads","year":2019,"genre":"documentary"},
  {"title":"Second Wave","year":2024,"genre":"drama"},
  {"title":"The Tide","year":2021,"genre":"sci_fi"}]}}
```

Because the request is just JSON-over-POST, you can point any GraphQL client at it.

There is also a built-in **GraphiQL explorer** — autocomplete, docs, the lot:

```
http://localhost:6363/graphiql/admin/example
```

> Note the two URLs differ by more than a letter:
>
> | Purpose | URL |
> |---|---|
> | Interactive explorer | `/graphiql/<org>/<db>` — **no** `/api/` |
> | Programmatic endpoint | `/api/graphql/<org>/<db>` — **with** `/api/` |
>
> Documentation that gives `/api/graphiql/<org>/<db>` is wrong; it 404s. So does a bare
> `/graphiql` without a trailing slash.

## 2. What gets generated

Each class becomes a top-level query field. From the tutorial schema you get:

```
Address  ContactMethod  Coordinate  Country  Crew  Film
Party    Person         Screening   Studio   Venue
```

plus two extras:

```
_getDocument(id)   — the raw JSON document, exactly as the Document API returns it
_count(...)        — cardinality per class, with an optional filter
```

Types are mapped as you would expect: `xsd:string` → `String`, `xsd:boolean` → `Boolean`,
`xsd:integer` → `BigInt`, `xsd:decimal` → `BigFloat`, `xsd:dateTime` → `DateTime`,
`sys:JSON` → `JSON`, and each `Enum` becomes a GraphQL enum.

Introspection works normally, so your editor will autocomplete:

```bash
curl -s -u admin:root -X POST http://localhost:6363/api/graphql/admin/example \
  -H 'Content-Type: application/json' \
  -d '{"query":"query { __schema { queryType { fields { name } } } }"}'
```

## 3. Arguments

Every class query accepts:

| Argument | Purpose |
|---|---|
| `id` | Fetch one object by id. |
| `ids` | Fetch several by id. |
| `filter` | Restrict by field values. |
| `orderBy` | Sort. |
| `limit` | Maximum results. |
| `offset` | Skip, for paging. |
| `include_children` | Include subclasses (see [§10](#10-inheritance)). |

Classes with no orderable scalar fields — `Screening`, `Crew`, `ContactMethod` in this
schema — simply have no `orderBy` argument.

## 4. Filtering

`filter` takes one entry per field, each holding operators.

```graphql
query {
  Film(filter: { title: { startsWith: "The" } }) {
    title
  }
}
```

### Operators by type

| Field type | Operators |
|---|---|
| String | `eq` `ne` `lt` `le` `gt` `ge` `regex` `startsWith` `allOfTerms` `anyOfTerms` |
| BigInt / BigFloat / DateTime | `eq` `ne` `lt` `le` `gt` `ge` |
| Enum | `eq` `ne` |
| Collections (`Set`/`List`) | `someHave` `allHave` |
| Any class | `_id` `_ids` `_and` `_or` `_not` |

### Combining

`_and`, `_or` and `_not` nest arbitrarily:

```graphql
query {
  Film(filter: {
    year: { gt: "2000" },
    _and: [{ title: { startsWith: "The" } }]
  }) {
    title
    year
  }
}
```
```json
{"data":{"Film":[{"title":"The Tide","year":2021}]}}
```

> ### `BigInt` values must be quoted
> `xsd:integer` maps to `BigInt`, whose literals are **strings** in GraphQL. Write
> `year: { gt: "2000" }`, not `year: { gt: 2000 }`. The unquoted form fails with
> `Invalid value for argument "filter", expected type "Film_Filter"`, which does not
> point at the real problem. `BigFloat` (from `xsd:decimal`) behaves the same way.

### Filtering across a relationship

Filter fields that are links take the target's filter:

```graphql
query {
  Film(filter: { producer: { name: { eq: "Lumen Pictures" } } }) {
    title
  }
}
```

For collections, `someHave` and `allHave` say how the members must match:

```graphql
query {
  Film(filter: { cast: { someHave: { name: { startsWith: "Alice" } } } }) {
    title
  }
}
```

### Full-text style matching

`allOfTerms` splits the argument into words and requires all of them to appear:

```graphql
query {
  Film(filter: { title: { allOfTerms: "The Tide" } }) { title }
}
```
```json
{"data":{"Film":[{"title":"The Tide"}]}}
```

Matching is case-sensitive: `allOfTerms: "the tide"` finds nothing.

> **`anyOfTerms` does not do what its name says in 12.0.6.** With a single term it
> behaves like `allOfTerms`; with several it returns *nothing* rather than the union.
> `anyOfTerms: "Tide Moonlight"` matches neither *The Tide* nor *Paper Moonlight*.
> For genuine "any of these" matching, use `_or` with one filter per term, or `regex`:
>
> ```graphql
> Film(filter: { _or: [{ title: { allOfTerms: "Tide" } },
>                      { title: { allOfTerms: "Moonlight" } }] }) { title }
> ```

## 5. Ordering, paging, counting

```graphql
query {
  Person(orderBy: { name: DESC }, limit: 3, offset: 0) {
    name
  }
}
```

`orderBy` takes several fields; they apply in order as tie-breakers:

```graphql
orderBy: { year: DESC, title: ASC }
```

Direction is the enum `ASC` / `DESC` — unquoted, unlike filter values.

`_count` takes a filter per class and returns a plain number:

```graphql
query {
  total: _count(Film: {})
  recent: _count(Film: { year: { gt: "2020" } })
  alices: _count(Person: { name: { startsWith: "A" } })
}
```
```json
{"data":{"total":5,"recent":3,"alices":1}}
```

Paging is `limit` + `offset`. There is no cursor API; for stable paging add an
`orderBy` so the order is deterministic.

## 6. Traversal

Follow a link by nesting. No joins, no `include`, no N+1 problem to think about:

```graphql
query {
  Film {
    title
    cast { name birthDate }
    producer { name }
  }
}
```
```json
{"data":{"Film":[{"title":"The Tide",
  "cast":[{"name":"Alice Murphy","birthDate":"1980-04-12"},
          {"name":"Bob Kelly","birthDate":"1975-09-30"},
          {"name":"Carla Diaz","birthDate":"1990-01-22"}],
  "producer":{"name":"Lumen Pictures"}}, …]}}
```

Nest as deep as you like — subdocuments behave identically:

```graphql
query {
  Person {
    name
    address { street city country { name } }
  }
}
```

## 7. Backlinks

Every edge is automatically navigable **backwards**, without declaring an inverse
property. For each incoming edge you get a field named `_<property>_of_<Class>`:

```graphql
query {
  Person(filter: { name: { eq: "Alice Murphy" } }) {
    name
    _cast_of_Film { title year }
    _members_of_Crew { role }
  }
}
```
```json
{"data":{"Person":[{"name":"Alice Murphy",
  "_cast_of_Film":[{"title":"The Tide","year":2021},
                   {"title":"Night Shift","year":2022}]}]}}
```

`Person` has `_cast_of_Film` (from `Film.cast`) and `_members_of_Crew` (from
`Crew.members`) because those are the only edges pointing at `Person`. Backlink fields
accept the same arguments as top-level fields, so you can filter and sort them too.

This is a real advantage over hand-written GraphQL, where inverse relationships must be
modelled and resolved by hand.

## 8. Path queries

`_path_to_<Class>` walks a pattern and returns everything of that class it reaches.
The `path` argument uses the same syntax as [WOQL paths](../04-woql/#9-path-queries):

```graphql
query {
  Film {
    title
    _path_to_Person(path: "cast") { name }
  }
}
```
```json
{"data":{"Film":[{"title":"The Tide",
  "_path_to_Person":[{"name":"Alice Murphy"},{"name":"Bob Kelly"},
                     {"name":"Carla Diaz"}]}, …]}}
```

The point is variable-length traversal, which plain GraphQL cannot express:

```graphql
_path_to_Person(path: "cast,<cast{1,3}") { name }
```

| Pattern | Meaning |
|---|---|
| `cast` | one hop |
| `cast+` / `cast*` | one-or-more / zero-or-more |
| `cast{1,3}` | between one and three hops |
| `<cast` | backwards |
| `a,b` | sequence |
| `a\|b` | either |

Note the property names here are **unprefixed** — `cast`, not `@schema:cast`.

## 9. Special fields

Available on every object:

| Field | Returns |
|---|---|
| `_id` | Fully-qualified id, e.g. `terminusdb:///data/Film/The%20Tide+2021` |
| `_type` | Class name |
| `_json` | The whole document as a JSON string |

```graphql
query { Person(limit: 1) { _id _type _json } }
```

`_json` is an escape hatch: one round trip gives you the GraphQL projection *and* the
raw document.

## 10. Inheritance

Querying an abstract parent returns nothing by itself — you must opt in to subclasses:

```graphql
query {
  Party(include_children: true) {
    _type
    name
  }
}
```
```json
{"data":{"Party":[{"_type":"Person","name":"Alice Murphy"},
                  {"_type":"Person","name":"Bob Kelly"},
                  {"_type":"Studio","name":"Lumen Pictures"}]}}
```

Use `_type` to tell them apart.

> **Inline fragments do not work here.** TerminusDB generates `Party` as an ordinary
> object type, not a GraphQL interface or union, so `... on Studio { founded }` is
> rejected at validation time:
>
> ```
> Fragment cannot be spread here as objects of type "Party" can never be of type "Studio"
> ```
>
> A parent query can therefore only select **fields declared on the parent**, plus
> `_id`, `_type` and `_json`. To get subclass-specific fields you have two options:
> query each subclass separately and merge client-side, or select `_json` and read the
> extra fields out of the raw document:
>
> ```graphql
> query { Party(include_children: true) { _type name _json } }
> ```

## 11. Mutations

Less well known: the GraphQL endpoint can also write. The `TerminusMutation` type
exposes four fields:

| Mutation | Arguments |
|---|---|
| `_insertDocuments` | `json`, `graph_type`, `raw_json`, `overwrite` |
| `_replaceDocuments` | `json`, `graph_type`, `raw_json`, `create` |
| `_deleteDocuments` | `ids`, `graph_type` |
| `_commitInfo` | `author`, `message` |

```graphql
mutation {
  _commitInfo(author: "me", message: "add a country")
  _insertDocuments(json: "[{\"@type\":\"Country\",\"name\":\"France\"}]")
}
```

Documents are passed as a **JSON string**, not as GraphQL input objects — the schema is
dynamic, so there is no generated input type per class. That makes mutations less
ergonomic than queries; for anything substantial the
[Document API](../03-documents/) is the better tool. Use these when you are already
speaking GraphQL and want one small write without a second client.

Call `_commitInfo` in the same mutation to set the author and message on the commit.

## 12. Querying other branches and commits

The endpoint takes the same [resource paths](../01-fundamentals/#3-resource-paths) as
everything else, so GraphQL can read any branch or any point in history:

```
/api/graphql/admin/example                              main
/api/graphql/admin/example/local/branch/dev             the dev branch
/api/graphql/admin/example/local/commit/o9cjs8nwzv6…    one commit, read-only
```

Nothing about the query changes — the same query against a commit path returns the data
as it was then. This makes "show me this dashboard as of last Tuesday" a URL change
rather than a feature.

## 13. Traps

| Trap | Symptom | Fix |
|---|---|---|
| Unquoted `BigInt` | `Invalid value for argument "filter"` | `year: { gt: "2000" }` |
| Quoted `ASC`/`DESC` | parse error | Enums are unquoted: `orderBy: { year: DESC }` |
| Querying an abstract class | empty result | `include_children: true` |
| `@schema:` prefix in a path | no matches | Paths use bare names: `path: "cast"` |
| Expecting `_count` per class field | `Unknown field "_count_Person"` | `_count(Person: {})` |
| Mutation with a JSON object | type error | Pass a JSON **string**. |
| `... on Subclass { … }` | `Fragment cannot be spread here` | Generated classes are not interfaces. Query the subclass, or read `_json`. |
| `anyOfTerms` with several terms | empty result | Use `_or` with one `allOfTerms` per term. |
| Lowercase search terms | empty result | `allOfTerms` is case-sensitive. |

---

## Files here

| File | Contents |
|---|---|
| [`queries.graphql`](queries.graphql) | Every query in this section. |
| [`run.sh`](run.sh) | Send a named query from that file to the server. |

```bash
./run.sh basicFilm
```

## Exercises

1. The three highest-budget films, with their producer's name.
2. Every person who has reviewed a film they also acted in.
3. Venues that have never hosted a screening. (Harder than it looks — think about which
   direction the edge points.)
4. Count the films per genre, in one request.

<details>
<summary>Hints</summary>

1. `Film(orderBy: { budget: DESC }, limit: 3) { title budget producer { name } }`
2. Start from `Review`, take `reviewer` and `film`, then use the `_cast_of_Film`
   backlink on the reviewer and compare. GraphQL cannot compare two branches of a query
   — this one is more natural in [WOQL](../04-woql/).
3. There is no "not exists" filter. Query `Venue { _venue_of_Screening { _id } }` and
   keep the ones with an empty list, or use WOQL's `not`.
4. Aliases: `scifi: _count(Film: { genre: { eq: sci_fi } })` and so on, one alias per
   genre.

</details>

**Next:** [06 — Version control](../06-version-control/)
