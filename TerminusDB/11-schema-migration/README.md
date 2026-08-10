# 11 — Schema migration

Adding an optional property is easy — post the new class document and you are done.
The hard cases are the ones that must **rewrite existing documents**: renaming a
property, adding a mandatory field to a populated class, changing a key strategy.

That is what the migration API is for. It applies schema and instance changes together,
in one commit, with a dry-run mode that tells you the blast radius first.

Every operation below was executed against a live 12.0.6 server. Two of them behave
differently from what their names suggest — see [§4](#4-upcast-vs-cast).

---

## Contents

1. [When you need a migration](#1-when-you-need-a-migration)
2. [Running one](#2-running-one)
3. [The operations](#3-the-operations)
4. [Upcast vs Cast](#4-upcast-vs-cast)
5. [A worked example](#5-a-worked-example)
6. [Strategy](#6-strategy)

---

## 1. When you need a migration

| Change | Needs a migration? |
|---|---|
| Add an `Optional` or `Set` property | No — just update the schema. |
| Add a new class | No. |
| Add a **mandatory** property to a populated class | Yes — existing documents would fail validation. |
| Rename a property | Yes — the data moves with it. |
| Change a property's type | Yes. |
| Change `@key` | Yes — every id is recomputed. |
| Add a value to an `Enum` | Yes (`ExpandEnum`). |
| Delete a class or property | Yes, and it is destructive. |

The document API can also *infer* a migration: pass `require_migration=true` on an
insert and it will only proceed if it can work out the schema change itself. Add
`allow_destructive_migration=true` to permit one that loses data. Explicit operations
are clearer, and are what this section uses.

## 2. Running one

```bash
../00-setup/tdb.sh migration admin/example \
  --author me --message "add colour" \
  --operations '[{"@type":"CreateClassProperty","class":"Widget",
                  "property":"colour",
                  "type":{"@type":"Optional","@class":"xsd:string"}}]'
```

The result reports how much work it did:

```json
{"instance_operations":0,"schema_operations":1}
```

`schema_operations` counts schema changes; `instance_operations` counts **documents
rewritten**. Adding an optional property touches no documents. Adding a mandatory one
with a default rewrites all of them.

**Always dry-run first:**

```bash
../00-setup/tdb.sh migration admin/example --dry_run true --operations '[…]'
```

Same output, no commit. If `instance_operations` is unexpectedly large, stop and think.

| Flag | Purpose |
|---|---|
| `-o, --operations` | JSON array of operations. |
| `-d, --dry_run` | Report without committing. |
| `-t, --target` | Migrate towards another resource's schema. |
| `-v, --verbose` | Include schema update detail. |
| `-a`, `-m` | Author and message. |

There is a matching HTTP endpoint at `/api/migration/<path>`.

## 3. The operations

Complete list for 12.0.6. Field names matter — the server rejects anything it does not
recognise with `api:UnknownSchemaMigrationOperation`, which does not tell you *which*
field is wrong.

### Classes

| Operation | Fields |
|---|---|
| `CreateClass` | `class_document` — the whole class JSON |
| `DeleteClass` | `class` |
| `MoveClass` | `from`, `to` |
| `Abstract` / `NotAbstract` | `class` |
| `Unfoldable` / `NotUnfoldable` | `class` |
| `ReplaceClassMetadata` | `class`, `metadata` |
| `ReplaceClassDocumentation` | `class`, `documentation` |
| `ChangeKey` | `class`, `key`, `fields` (optional) |
| `ChangeParents` | `class`, `parents`, `properties` (optional defaults) |

### Properties

| Operation | Fields |
|---|---|
| `CreateClassProperty` | `class`, `property`, `type`, `default` (optional) |
| `DeleteClassProperty` | `class`, `property` |
| `MoveClassProperty` | `class`, `from`, `to` |
| `UpcastClassProperty` | `class`, `property`, `type` |
| `CastClassProperty` | `class`, `property`, `type`, `default` |

### Enums and context

| Operation | Fields |
|---|---|
| `ExpandEnum` | **`enum`**, `values` |
| `ReplaceContext` | `context` |

> `ExpandEnum` takes `enum`, **not** `class`. Using `class` — the obvious guess, and
> what every other operation uses — fails with
> `Unknown or poorly formed schema migration operation`.

`CastClassProperty`'s `default` is a policy object, not a bare value:

```json
{"@type": "Error"}                    // fail if a value cannot be converted
{"@type": "Default", "value": 0}      // substitute this instead
```

## 4. Upcast vs Cast

These two look interchangeable and are not.

**`UpcastClassProperty` only ever *weakens* a constraint.** Making a mandatory property
optional works:

```bash
--operations '[{"@type":"UpcastClassProperty","class":"Widget","property":"quantity",
                "type":{"@type":"Optional","@class":"xsd:integer"}}]'
```
```json
{"instance_operations":2,"schema_operations":1}
```

Changing the datatype does not — even `xsd:integer` → `xsd:decimal`, which looks like a
widening:

```json
{"@type":"api:UpcastNotASchemaWeakening",
 "api:message":"It is impossible to upcast the property \"Widget\" on class
                \"quantity\" to a stricter type '\"xsd:decimal\"'"}
```

(The message has class and property the wrong way round. It means the property
`quantity` on class `Widget`.)

**`CastClassProperty` is the one that converts values.** It rewrites every document:

```bash
--operations '[{"@type":"CastClassProperty","class":"Widget","property":"quantity",
                "type":{"@type":"Optional","@class":"xsd:string"},
                "default":{"@type":"Error"}}]'
```
```json
{"instance_operations":2,"schema_operations":1}
```

```json
{"@id":"Widget/bolt","quantity":"5"}    // was 5, now "5"
{"@id":"Widget/nut","quantity":"9"}
```

Rule of thumb: **`Upcast` to loosen, `Cast` to convert.**

## 5. A worked example

Starting schema and data:

```json
{"@type":"Enum","@id":"Status","@value":["draft","live"]}
{"@type":"Class","@id":"Widget","@key":{"@type":"Random"},
 "name":"xsd:string","status":"Status","qty":"xsd:integer"}
```
```json
{"@type":"Widget","name":"bolt","status":"draft","qty":5}
{"@type":"Widget","name":"nut","status":"live","qty":9}
```
→ ids like `Widget/eW7MMzkUHXInsCs-`.

**1. Add an optional property** — no documents touched.

```json
[{"@type":"CreateClassProperty","class":"Widget","property":"colour",
  "type":{"@type":"Optional","@class":"xsd:string"}}]
```
```json
{"instance_operations":0,"schema_operations":1}
```

**2. Add a mandatory property with a default** — every document is backfilled.

```json
[{"@type":"CreateClassProperty","class":"Widget","property":"weight",
  "type":"xsd:decimal","default":1.0}]
```
```json
{"instance_operations":2,"schema_operations":1}
```

Without `default`, this fails: existing documents would violate the schema.

**3. Add an enum value.**

```json
[{"@type":"ExpandEnum","enum":"Status","values":["archived"]}]
```
```json
{"instance_operations":0,"schema_operations":1}
```

**4. Rename a property** — data moves with it.

```json
[{"@type":"MoveClassProperty","class":"Widget","from":"qty","to":"quantity"}]
```
```json
{"instance_operations":2,"schema_operations":1}
```

**5. Change the key strategy** — every id is recomputed.

```json
[{"@type":"ChangeKey","class":"Widget","key":"Lexical","fields":["name"]}]
```
```json
{"instance_operations":2,"schema_operations":1}
```

The documents are now:

```json
{"@id":"Widget/bolt","@type":"Widget","name":"bolt","status":"draft","weight":1,"quantity":5}
{"@id":"Widget/nut","@type":"Widget","name":"nut","status":"live","weight":1,"quantity":9}
```

Random ids became readable ones. **Anything holding the old ids — external systems,
cached links, other databases — now points at nothing.** This is the most disruptive
operation in the list; do it early or not at all.

## 6. Strategy

**Migrate on a branch.** This is the single best habit, and TerminusDB makes it cheap:

```bash
../00-setup/tdb.sh branch create admin/example/local/branch/migrate \
  --origin admin/example/local/branch/main

../00-setup/tdb.sh migration admin/example/local/branch/migrate \
  -a me -m 'restructure' --operations '[…]'

# check the result before anyone sees it
curl -s -u admin:root -X POST \
  http://localhost:6363/api/graphql/admin/example/local/branch/migrate \
  -H 'Content-Type: application/json' -d '{"query":"query { _count(Widget: {}) }"}'

# merge, diffing from the fork point — see 06 §6
../00-setup/tdb.sh apply admin/example \
  --before-commit <fork-point> --after-commit migrate -a me -m 'apply migration'
```

If it goes wrong, delete the branch. `main` never moved.

**Checklist**

1. Dry-run and read `instance_operations`.
2. Do it on a branch.
3. Note the commit before you start, so you can `reset` back.
4. Batch related operations into **one** migration — they apply atomically and in order.
5. Prefer additive changes. Add the new property, backfill, migrate readers, then remove
   the old one in a later release.
6. Avoid `ChangeKey` on anything whose ids have escaped into other systems.
7. `optimize` afterwards — a migration that rewrites every document creates a big layer.

## Traps

| Trap | Symptom | Fix |
|---|---|---|
| `ExpandEnum` with `class` | `UnknownSchemaMigrationOperation` | Use `enum`. |
| `Upcast` to change a datatype | `UpcastNotASchemaWeakening` | Use `CastClassProperty`. |
| Mandatory property, no `default` | Schema check failure | Supply `default`, or make it `Optional`. |
| `CastClassProperty` with a bare default value | Operation rejected | `{"@type":"Default","value":…}`. |
| `ChangeKey` on a live dataset | External references break | Plan it, or never do it. |
| No dry run | A surprise rewrite of a million documents | `--dry_run true`. |

**Next:** [12 — Performance](../12-performance/)
