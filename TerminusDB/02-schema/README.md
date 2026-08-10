# 02 — Schema

The schema language is the heart of TerminusDB. A schema is itself a set of JSON
documents living in the `schema` graph, which means schemas are inserted, queried,
diffed and version-controlled exactly like data.

Everything here was validated against a live 12.0.6 server. The complete tutorial
schema is [`../00-setup/dataset/schema.json`](../00-setup/dataset/schema.json); this
section takes it apart piece by piece.

---

## Contents

1. [How a schema is stored](#1-how-a-schema-is-stored)
2. [The context object](#2-the-context-object)
3. [Classes and properties](#3-classes-and-properties)
4. [Datatypes](#4-datatypes)
5. [Key strategies — `@key`](#5-key-strategies--key)
6. [Type families — Optional, Set, List, Array](#6-type-families)
7. [Cardinality constraints](#7-cardinality-constraints)
8. [Documentation — `@documentation`](#8-documentation)
9. [Inheritance and `@abstract`](#9-inheritance-and-abstract)
10. [Enum](#10-enum)
11. [TaggedUnion and `@oneOf`](#11-taggedunion-and-oneof)
12. [Subdocuments](#12-subdocuments)
13. [Unfolding](#13-unfolding)
14. [Unstructured JSON](#14-unstructured-json)
15. [Foreign, Unit, and the rest](#15-foreign-unit-and-the-rest)
16. [Working with schemas](#16-working-with-schemas)
17. [Traps](#17-traps)

---

## 1. How a schema is stored

The `schema` graph holds one JSON document per type, plus one `@context`. Read yours:

```bash
curl -s -u admin:root \
  "http://localhost:6363/api/document/admin/example?graph_type=schema&as_list=true"
```

Write to it by posting to the same endpoint with `graph_type=schema`:

```bash
curl -s -u admin:root -X POST \
  "http://localhost:6363/api/document/admin/example?graph_type=schema&author=me&message=add%20class" \
  -H 'Content-Type: application/json' \
  -d '{"@type":"Class","@id":"Award","@key":{"@type":"Lexical","@fields":["name"]},"name":"xsd:string"}'
```

`full_replace=true` replaces the whole schema in one commit — that is what
`seed.sh` uses.

A schema object is one of five `@type`s:

| `@type` | Purpose |
|---|---|
| `@context` | Prefixes and schema-wide metadata. At most one. |
| `Class` | A document or subdocument type. |
| `Enum` | A closed set of values. |
| `TaggedUnion` | Exactly one of several properties. |
| `Foreign` | A reference to something in another database. |

## 2. The context object

```json
{
  "@type": "@context",
  "@base": "terminusdb:///data/",
  "@schema": "terminusdb:///schema#",
  "@documentation": {
    "@title": "Film Example Schema",
    "@description": "A small film domain …",
    "@authors": ["TerminusDB Tutorial"]
  }
}
```

| Keyword | Meaning |
|---|---|
| `@base` | Prefix for instance ids. `Film/X` → `terminusdb:///data/Film/X`. |
| `@schema` | Prefix for class and property ids. |
| `@documentation` | `@title`, `@description`, `@authors`. |
| `@language` | IANA language code for the schema's text. |
| `@metadata` | Arbitrary JSON. Tools read `terminusdb.options` from here. |

Additional prefixes go in as plain keys (`"foaf": "http://xmlns.com/foaf/0.1/"`), after
which `foaf:knows` is a legal property name.

Choose `@base` and `@schema` deliberately: they decide whether your ids mean anything
outside this server. Change them later with a
[`ReplaceContext` migration](../11-schema-migration/).

## 3. Classes and properties

The minimum viable class:

```json
{
  "@type": "Class",
  "@id": "Country",
  "@key": { "@type": "Lexical", "@fields": ["name"] },
  "name": "xsd:string"
}
```

Any key not starting with `@` is a **property**. Its value is either:

- a **string** naming a type — `"xsd:string"`, `"Country"`, `"Genre"`; or
- an **object** describing a type family — `{"@type": "Optional", "@class": "xsd:date"}`.

A bare string property is **mandatory** and single-valued. There is no `required: true`;
required is the default, and `Optional` is how you opt out. This is the single most
common surprise for people arriving from JSON Schema.

Class-level keywords, all optional except `@type` and `@id`:

| Keyword | Effect |
|---|---|
| `@id` | The class name. |
| `@key` | How ids are generated. Defaults to `Random`. |
| `@base` | Per-class id prefix, overriding the context. |
| `@documentation` | Human-readable docs. |
| `@subdocument` | Marks it as owned by a parent. |
| `@abstract` | Cannot be instantiated. |
| `@inherits` | Parent class or classes. |
| `@unfoldable` | Expand inline when referenced. |
| `@oneOf` | Groups of mutually exclusive properties. |
| `@metadata` | Arbitrary JSON for your tooling. |

## 4. Datatypes

TerminusDB uses XSD types. The ones you will actually use:

| Type | JSON form | Notes |
|---|---|---|
| `xsd:string` | `"hello"` | |
| `xsd:boolean` | `true` | |
| `xsd:integer` | `2021` | Arbitrary precision. |
| `xsd:decimal` | `1200000.50` | **Exact** — stored as a rational. Use for money. |
| `xsd:double`, `xsd:float` | `7.4` | IEEE floats. Inexact. |
| `xsd:date` | `"1980-04-12"` | |
| `xsd:dateTime` | `"2021-11-05T19:30:00Z"` | |
| `xsd:time` | `"14:30:00"` | Normalised to `"14:30:00Z"` on read. |
| `xsd:gYear` | `"1998"` | Also `gMonth`, `gDay`, `gYearMonth`. |
| `xsd:duration` | `"P1Y2M3D"` | ISO 8601 duration. |
| `xsd:anyURI` | `"https://example.org"` | |
| `xsd:base64Binary`, `xsd:hexBinary` | `"aGk="` | Small blobs only. |
| `rdf:langString` | `{"@lang":"en","@value":"hello"}` | Language-tagged text. |
| `sys:JSON` | any JSON | Not schema-checked. |
| `sys:Unit` | `{}` | The one-valued type; used in tagged unions. |

Also available: `xsd:nonNegativeInteger`, `xsd:positiveInteger`, `xsd:long`, `xsd:int`,
`xsd:short`, `xsd:byte` and their unsigned forms, plus `xsd:normalizedString` and
`xsd:token`.

> ### Do not use `xdd:` types
> TerminusDB defines an extension namespace `xdd:` (`coordinate`, `coordinatePolygon`,
> `dateRange`, `gYearRange`, `integerRange`, `url`, `email`, `html`). **In 12.0.6 these
> silently lose data.** Inserting a document with `xdd:`-typed properties returns a
> success response and a document id, but the values are never stored — they are absent
> from both the document API and the raw triples.
>
> Verified against 12.0.6. Model coordinates as a small class with two `xsd:decimal`
> fields — which is exactly what `Coordinate` in the tutorial schema does — and use
> `xsd:string` or `xsd:anyURI` for emails and URLs.

## 5. Key strategies — `@key`

`@key` decides how `@id` is generated. Four strategies:

### `Random` — a fresh id every time

```json
{ "@key": { "@type": "Random" } }
```
→ `Person/P5jPWF23BY0k51Na`

The default. Correct whenever the document has no natural key. Inserting the same
content twice gives two documents.

### `Lexical` — readable id built from fields

```json
{ "@key": { "@type": "Lexical", "@fields": ["title", "year"] } }
```
→ `Film/The%20Tide+2021`

Fields are URI-escaped and joined with `+`. The id is **derived**, so re-inserting the
same title and year targets the same document — an upsert by natural key. Ideal for
countries, currencies, SKUs.

Note the escaping: the space became `%20`. Use the escaped form in URLs and on the
command line.

### `Hash` — like Lexical, but opaque

```json
{ "@key": { "@type": "Hash", "@fields": ["name", "capacity"] } }
```
→ `Venue/c7710c78f673f4cbd9b16fe30a2b14b3fde8a84813a224f8cc752e025cb53c19`

SHA-256 over the named fields. Use when the natural key is long, contains awkward
characters, or should not be readable in a URL.

### `ValueHash` — identity *is* content

```json
{ "@key": { "@type": "ValueHash" } }
```
→ `Coordinate/811464ffd59ef7134b8b18338058faca0…`

Hashes **every** property. Two documents with identical content are literally the same
document. Perfect for value objects — coordinates, money amounts, measurements — where
duplication is meaningless. Cannot be used on cyclic structures.

| Strategy | Id from | Same content → same id | Readable |
|---|---|---|---|
| `Random` | nothing | no | no |
| `Lexical` | chosen fields | yes | yes |
| `Hash` | chosen fields | yes | no |
| `ValueHash` | all fields | yes | no |

Key strategy is **not inherited** — each class declares its own. Changing one later
requires a [`ChangeKey` migration](../11-schema-migration/) and rewrites every id.

## 6. Type families

Wrap a type to change its multiplicity.

### Mandatory (no wrapper)

```json
"title": "xsd:string"
```
Exactly one. Omitting it fails schema check.

### `Optional` — zero or one

```json
"budget": { "@type": "Optional", "@class": "xsd:decimal" }
```
Absent from the document when unset. There is no `null` — you omit the key.

### `Set` — unordered, no duplicates

```json
"cast": { "@type": "Set", "@class": "Person" }
```
Stored as repeated triples. Cheapest collection. **An empty set is indistinguishable
from an absent one** — insert `"nicknames": []` and the key simply does not come back.

### `List` — ordered, duplicates allowed

```json
"chapters": { "@type": "List", "@class": "xsd:string" }
```
Stored as an RDF linked list of `Cons` cells. Order is preserved; the cost is extra
nodes and slower traversal. Use only when order is genuinely meaningful.

### `Array` — ordered, multi-dimensional, sparse

```json
"seatGrid": { "@type": "Array", "@dimensions": 2, "@class": "xsd:integer" }
```
```json
"seatGrid": [[1, 2, 3], [4, 5, 6]]
```

Each cell becomes a node carrying `sys:index`, `sys:index2`, … and `sys:value`.
`@dimensions` defaults to 1. Arrays may be sparse, unlike lists.

| Family | Ordered | Duplicates | Cost |
|---|---|---|---|
| `Optional` | — | — | lowest |
| `Set` | no | no | low |
| `List` | yes | yes | high |
| `Array` | yes | yes | high, indexable |

## 7. Cardinality constraints

`Set` accepts bounds:

```json
"members": {
  "@type": "Set",
  "@class": "Person",
  "@min_cardinality": 1,
  "@max_cardinality": 5
}
```

Use `@cardinality` for an exact count. Violations are rejected at insert time:

```json
{"@type":"api:SchemaCheckFailure",
 "api:witnesses":[{"@type":"cardinality_violation", …}]}
```

The older standalone `Cardinality` family is deprecated; use `Set` with bounds.

## 8. Documentation

Documentation is part of the schema, not a comment beside it — which means the
dashboard, generated GraphQL, and your own tooling can all read it.

```json
{
  "@type": "Class",
  "@id": "Person",
  "@documentation": {
    "@comment": "A human being involved in film production.",
    "@properties": {
      "name": "Full name, inherited from Party.",
      "birthDate": "Date of birth, if known."
    }
  }
}
```

For `Enum`, document the values with `@values` instead of `@properties`:

```json
{
  "@type": "Enum",
  "@id": "Genre",
  "@documentation": {
    "@comment": "Broad film category.",
    "@values": { "drama": "Serious, character-driven narrative." }
  },
  "@value": ["drama", "comedy"]
}
```

## 9. Inheritance and `@abstract`

```json
{ "@type": "Class", "@id": "Party", "@abstract": [], "name": "xsd:string" }

{ "@type": "Class", "@id": "Person", "@inherits": ["Party"],
  "@key": { "@type": "Random" },
  "birthDate": { "@type": "Optional", "@class": "xsd:date" } }

{ "@type": "Class", "@id": "Studio", "@inherits": ["Party"],
  "@key": { "@type": "Lexical", "@fields": ["name"] } }
```

- `@abstract: []` means "cannot be instantiated directly". The empty array is just how
  flag keywords are spelled; `[]` and `true` are both accepted, `[]` is idiomatic.
- Subclasses inherit **properties**, not `@key`.
- A property typed `Party` accepts a `Person` *or* a `Studio` — that is how `Film.producer`
  holds either.
- Multiple inheritance is allowed (the hierarchy must be a DAG). If two parents declare
  the same property, the types must agree.

Query the parent to get every child:

```graphql
query { Party(include_children: true) { _type name } }
```
```json
{"data":{"Party":[{"_type":"Person","name":"Alice Murphy"},
                  {"_type":"Studio","name":"Lumen Pictures"}]}}
```

## 10. Enum

```json
{ "@type": "Enum", "@id": "Genre",
  "@value": ["drama", "comedy", "sci_fi", "documentary", "thriller"] }
```

Used as a plain string in documents (`"genre": "sci_fi"`) but stored as a **node**
(`@schema:Genre/sci_fi`), so an invalid value is a schema error, not a typo that
survives.

Enum values must be valid URI segments — use `sci_fi`, not `sci fi`. Adding values
later is a non-destructive [`ExpandEnum` migration](../11-schema-migration/).

## 11. TaggedUnion and `@oneOf`

A `TaggedUnion` is a class where **exactly one** property may be present:

```json
{
  "@type": "TaggedUnion",
  "@id": "ContactMethod",
  "@subdocument": [],
  "@key": { "@type": "ValueHash" },
  "email": "xsd:string",
  "phone": "xsd:string",
  "none": "sys:Unit"
}
```
```json
{ "@type": "ContactMethod", "email": "box@savoy.example" }
{ "@type": "ContactMethod", "none": {} }
```

`sys:Unit` is the trick for "explicitly nothing" — a case that carries no data.

`@oneOf` does the same thing inside an ordinary class, so you get the constraint without
a separate type:

```json
{
  "@type": "Class",
  "@id": "Screening",
  "@key": { "@type": "Random" },
  "@oneOf": [{ "matinee": "xsd:dateTime", "evening": "xsd:dateTime" }],
  "film": "Film",
  "venue": "Venue"
}
```

Each object in the `@oneOf` array is an independent exclusive group, so a class can
carry several such choices. Use `TaggedUnion` when the choice *is* the type; `@oneOf`
when a class happens to contain a choice.

## 12. Subdocuments

A subdocument is owned by exactly one parent and has no independent existence.

```json
{
  "@type": "Class",
  "@id": "Address",
  "@subdocument": [],
  "@key": { "@type": "Random" },
  "street": "xsd:string",
  "city": "xsd:string",
  "country": "Country"
}
```

Written inline:

```json
{
  "@type": "Person",
  "name": "Alice Murphy",
  "address": { "@type": "Address", "street": "1 Main Street", "city": "Dublin",
               "country": "Country/Ireland" }
}
```

Its id is scoped to the parent:

```
Person/P5jPWF23BY0k51Na/address/Address/5ypv29WSL68oPq-g
```

Rules:

- Only `Random` or `ValueHash` keys.
- Cannot be inserted, replaced or deleted on its own — you update the parent.
- Deleting the parent deletes it.
- Cannot be shared. Two parents cannot point at the same subdocument.

**Subdocument or reference?** If the child is meaningless without the parent and is
never shared — an address, a line item, a set of stats — make it a subdocument. If it
has its own identity and can be referenced from elsewhere — a person, a film — make it a
document and link to it.

## 13. Unfolding

By default a read expands subdocuments inline and leaves references as ids:

```json
{"@id":"Person/P5j…","address":{"@type":"Address","city":"Dublin", …}}
```

`@unfoldable` on a class expands it inline **wherever it is referenced**:

```json
{ "@type": "Class", "@id": "Venue", "@unfoldable": [], … }
```

Reading a `Screening` then gives you the whole `Venue`:

```json
{
  "@type": "Screening",
  "film": "Film/The%20Tide+2021",
  "venue": { "@id": "Venue/c7710…", "@type": "Venue", "capacity": 300, "name": "Savoy",
             "contact": { "@type": "ContactMethod", "email": "box@savoy.example" },
             "location": "Coordinate/811464…" }
}
```

Note carefully: `film` stays an id because `Film` is not unfoldable, and `location`
stays an id *even inside the unfolded `Venue`* because `Coordinate` is not unfoldable
either. **`@unfoldable` is a property of the class being pointed at, not of the pointer.**
It is not recursive-by-default; it applies per class, and TerminusDB detects cycles.

`unfold=false` on a read turns off subdocument expansion too, giving you a flat
document of ids — much cheaper for bulk export.

> A property-level `@unfold` keyword appears in some documentation. In 12.0.6 it was
> accepted by schema validation but did not expand the referenced document. Rely on
> class-level `@unfoldable`.

## 14. Unstructured JSON

Two escape hatches from the type system.

**`sys:JSON`** — an unchecked JSON blob as a property:

```json
"extra": { "@type": "Optional", "@class": "sys:JSON" }
```
```json
"extra": { "awards": ["Best VFX"], "imdb": 7.4, "runtimeMinutes": 118 }
```

Round-trips exactly. Stored as an interned blob, so it is not queryable field by field.

**`raw_json=true`** — whole documents with no schema at all:

```bash
curl -s -u admin:root -X POST \
  "http://localhost:6363/api/document/admin/example?author=me&message=raw&raw_json=true" \
  -H 'Content-Type: application/json' \
  -d '[{"anything":"goes","nested":{"a":[1,2,3]}}]'
```
```json
["terminusdb:///data/JSONDocument/fgIzlWMs_EY-Q_Ke"]
```

They become `sys:JSONDocument` instances and coexist with schema'd documents in the same
database:

```bash
curl -s -u admin:root \
  "http://localhost:6363/api/document/admin/example?type=sys:JSONDocument&as_list=true"
```

Useful for staging messy imports before you know the shape. Do not build on it — you
lose validation, referential integrity, and GraphQL.

## 15. Foreign, Unit, and the rest

**`Foreign`** declares a type that lives in another database:

```json
{ "@type": "Foreign", "@id": "ExternalThing" }
```

References to it are stored but not integrity-checked — the target need not exist here.

**`sys:Unit`** is the type with exactly one value, written `{}`. Its job is representing
a tagged-union case that carries no data.

**`@metadata`** attaches arbitrary JSON to a class for your own tooling:

```json
{ "@type": "Class", "@id": "Owner",
  "@metadata": { "render_as": { "note": "markdown" } }, … }
```

TerminusDB ignores the contents; the dashboard reads a few conventional keys such as
`render_as` and `order_by`.

## 16. Working with schemas

Read the whole schema:

```bash
../00-setup/tdb.sh doc get admin/example --graph_type schema --as-list
```

Read one class, with inherited properties resolved:

```bash
curl -s -u admin:root "http://localhost:6363/api/schema/admin/example?type=Person"
```

Add a class:

```bash
../00-setup/tdb.sh doc insert admin/example --graph_type schema \
  --data '{"@type":"Class","@id":"Award","@key":{"@type":"Lexical","@fields":["name"]},"name":"xsd:string"}'
```

Because schema lives in a normal graph, you can branch, diff and revert schema changes
just like data — see [06-version-control](../06-version-control/). For changes that must
rewrite existing documents, use [11-schema-migration](../11-schema-migration/).

Turn off validation temporarily (rarely a good idea):

```bash
curl -s -u admin:root -X POST "http://localhost:6363/api/schema/admin/example" \
  -H 'Content-Type: application/json' \
  -d '{"schema_checking":"disabled","author":"me","message":"unsafe load"}'
```

## 17. Traps

| Trap | What happens |
|---|---|
| Forgetting `Optional` | Every bare property is mandatory. Inserts fail with `SchemaCheckFailure`. |
| Expecting `null` | There is none. Omit the key. |
| Empty `Set` | `[]` is stored as nothing and never comes back. |
| `xdd:` types | Silently discard your data in 12.0.6. Use `xsd:`. |
| Lexical keys with spaces | Id becomes `The%20Tide+2021`. Use the escaped form everywhere. |
| Changing `@key` later | Rewrites every id. Needs a migration. |
| Subdocument written alone | Rejected. Update the parent. |
| `List` used by habit | Costs a `Cons` node per element. Prefer `Set` unless order matters. |
| Expecting `@unfoldable` to be recursive | It applies per class. Nested non-unfoldable classes stay as ids. |

---

## Exercises

1. Add an `Award` class keyed lexically on `name`, and a `Set` of awards on `Film`.
2. Make `Review.rating` accept only 1–10. (Hint: the schema has no range check —
   what modelling change gives you one?)
3. Model a `Money` value object so two identical amounts are the same document.
4. Give `Person` an optional `ContactMethod`. Why does it not need `@subdocument`
   repeating on the property?

<details>
<summary>Answers</summary>

1. Insert `{"@type":"Class","@id":"Award","@key":{"@type":"Lexical","@fields":["name"]},"name":"xsd:string"}`
   then add `"awards": {"@type":"Set","@class":"Award"}` to `Film`. Adding an optional
   property to an existing class is a non-destructive change.
2. Use an `Enum` of the ten permitted values. TerminusDB constrains by type, not by
   predicate, so "one of a closed set" means an enum.
3. `{"@type":"Class","@id":"Money","@key":{"@type":"ValueHash"},"amount":"xsd:decimal","currency":"xsd:string"}`
   — `ValueHash` makes identical content the same node. Use `xsd:decimal`, never a float.
4. `@subdocument` is declared once on the *class*, so every property pointing at
   `ContactMethod` gets subdocument semantics automatically.

</details>

**Next:** [03 — Documents](../03-documents/)
