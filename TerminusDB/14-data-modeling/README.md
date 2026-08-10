# 14 — Data modeling

TerminusDB sits between a document store and a graph database, so neither set of habits
transfers cleanly. This section is the judgement layer: which construct to reach for,
and why.

---

## Contents

1. [The central decision: link or embed](#1-the-central-decision-link-or-embed)
2. [Choosing a key](#2-choosing-a-key)
3. [Modelling relationships](#3-modelling-relationships)
4. [Relationships with attributes](#4-relationships-with-attributes)
5. [Inheritance](#5-inheritance)
6. [Choice and optionality](#6-choice-and-optionality)
7. [Collections](#7-collections)
8. [Constraints you cannot express](#8-constraints-you-cannot-express)
9. [Anti-patterns](#9-anti-patterns)
10. [A worked model](#10-a-worked-model)

---

## 1. The central decision: link or embed

Every modelling question in TerminusDB reduces to this one.

**Embed as a `@subdocument`** when the child:

- is meaningless without its parent,
- is never referenced from anywhere else,
- should be deleted along with the parent.

**Link as a separate document** when the child:

- has its own identity,
- is referenced from more than one place,
- outlives any particular parent.

In the tutorial schema, `Address` is a subdocument — an address on its own is not a
thing anyone needs to find. `Person` is a document — many films reference the same
person.

The test that settles most arguments: **would you ever want to query for this thing on
its own?** If yes, it is a document.

Consequences of getting it wrong:

| Wrong choice | What hurts |
|---|---|
| Subdocument that should be a document | Duplicated across parents; cannot be referenced; updating one place leaves others stale. |
| Document that should be a subdocument | Orphans accumulate; deletion does not cascade; every read costs a hop. |

There is a middle option: keep it a document and mark the class `@unfoldable`, so it
*reads* like an embedded object but is *stored* as a shared node. `Venue` does this.
Best for small, frequently-needed, shared values. It makes every read of the referring
class heavier, so do not apply it to large classes.

## 2. Choosing a key

| Situation | Key | Why |
|---|---|---|
| Natural, stable, human-meaningful identifier | `Lexical` | Readable ids; re-inserting the same entity is an upsert. |
| Natural key that is long or awkward | `Hash` | Same determinism, opaque id. |
| Value object — identity *is* the content | `ValueHash` | Identical content collapses to one document. |
| No natural key | `Random` | The honest default. |

Two rules worth internalising:

**Derived keys give you idempotent imports.** `Film` is keyed on `title` + `year`, so
re-running an import updates rather than duplicates. With `Random`, the same import twice
gives you two of everything. If a feed may be replayed, use a derived key.

**Derived keys must be derived from immutable fields.** Change a `Lexical` key field and
the id changes, which means every reference to it breaks. If a film can be retitled,
`title` is a bad key component. When in doubt, `Random` plus a unique natural field is
safer.

`ValueHash` deserves more use than it gets. For coordinates, money, measurements, and
similar, it automatically deduplicates:

```json
{ "@type": "Class", "@id": "Money", "@key": { "@type": "ValueHash" },
  "amount": "xsd:decimal", "currency": "xsd:string" }
```

Every "£10.00" in the database is now the same node.

## 3. Modelling relationships

A reference is an edge. Direction is the only real decision, and it matters less than
you would think because **every edge is automatically traversable backwards** — GraphQL
generates `_<property>_of_<Class>` backlinks and WOQL has inverse paths.

So choose direction by **ownership and cardinality**, not by how you expect to query.

```json
"cast": { "@type": "Set", "@class": "Person" }
```

`Film` points at `Person`. There is no `films` property on `Person`, and none is needed:

```graphql
query { Person { name _cast_of_Film { title } } }
```

Do not model both directions. Two properties that must be kept in sync is a consistency
bug waiting to happen, and TerminusDB will not maintain them for you.

Put the edge on the side that **owns** the relationship — the side that is written when
the relationship is created.

## 4. Relationships with attributes

When the relationship itself has properties, it becomes a document. This is the classic
"associative entity", and it is the same answer as in SQL.

`Screening` is one: it is not a property of `Film` or of `Venue`, because it carries its
own time and price.

```json
{ "@type": "Class", "@id": "Screening",
  "@key": { "@type": "Random" },
  "@oneOf": [{ "matinee": "xsd:dateTime", "evening": "xsd:dateTime" }],
  "film": "Film", "venue": "Venue",
  "ticketPrice": { "@type": "Optional", "@class": "xsd:decimal" } }
```

Signs you need one: the relationship has a date, a role, a quantity, a status; or the
same pair can be related more than once (a film screened twice at one venue).

`Review` is the same pattern — a `Person`–`Film` relationship carrying a rating.

## 5. Inheritance

Use `@inherits` for **genuine subtyping**, where the parent is a coherent concept and
code will want to treat children uniformly.

```json
{ "@type": "Class", "@id": "Party", "@abstract": [], "name": "xsd:string" }
{ "@type": "Class", "@id": "Person", "@inherits": ["Party"], … }
{ "@type": "Class", "@id": "Studio", "@inherits": ["Party"], … }
```

The payoff is a property that accepts either:

```json
"producer": { "@type": "Optional", "@class": "Party" }
```

Mark the parent `@abstract` unless instances of it make sense on their own. Keys are not
inherited — each child declares its own, which is why `Person` is `Random` and `Studio`
is `Lexical`.

**Know the cost before you commit.** Querying a parent class in GraphQL requires
`include_children: true`, and even then you can only select fields declared on the
parent — generated classes are plain object types, not interfaces, so
`... on Studio { founded }` is rejected. Reaching subclass-specific fields means
querying each subclass separately or reading `_json`. If you do not actually need
polymorphic queries, two independent classes are simpler.

Do not use inheritance merely to share a few fields. That is a factoring convenience
that buys you a query restriction.

## 6. Choice and optionality

| Need | Construct |
|---|---|
| A field that may be absent | `Optional` |
| Exactly one of several fields | `TaggedUnion`, or `@oneOf` in a class |
| A closed set of values | `Enum` |
| A case that carries no data | `sys:Unit` |

`TaggedUnion` when the choice *is* the type:

```json
{ "@type": "TaggedUnion", "@id": "ContactMethod", "@subdocument": [],
  "@key": { "@type": "ValueHash" },
  "email": "xsd:string", "phone": "xsd:string", "none": "sys:Unit" }
```

`@oneOf` when an ordinary class happens to contain a choice — as `Screening` does with
matinee and evening.

Prefer an `Enum` to a free string every time the set is closed. It is a type error to
get it wrong, it shows up in the generated GraphQL as a real enum, and adding a value
later is a one-line `ExpandEnum` migration.

## 7. Collections

| Family | Use when |
|---|---|
| `Set` | Order does not matter and duplicates are meaningless. **The default.** |
| `List` | Order is part of the meaning — chapters, steps, rankings. |
| `Array` | Order matters *and* it is multi-dimensional or sparse. |

Reach for `Set` unless you can articulate why order matters. A `List` allocates a `Cons`
node per element and is materially more expensive to store and traverse.

Cardinality bounds turn business rules into schema:

```json
"members": { "@type": "Set", "@class": "Person",
             "@min_cardinality": 1, "@max_cardinality": 5 }
```

Remember an empty `Set` is indistinguishable from an absent one — `[]` round-trips to
nothing. If "explicitly empty" must differ from "unknown", you need another field.

## 8. Constraints you cannot express

The schema language checks **shape and type**, not values. There is no `minimum`,
`maximum`, `pattern`, or uniqueness-other-than-key.

| Want | Do this instead |
|---|---|
| Rating between 1 and 10 | `Enum` of the ten values, or validate in the application. |
| Non-empty string | Validate on write. |
| Email format | `xsd:string` plus application validation. |
| Unique field | Make it a `Lexical` or `Hash` key. |
| Cross-field rule ("end after start") | Application, or a WOQL check run as a test. |
| Value ranges | `Enum` where the set is small; otherwise application. |

A practical pattern: express what the schema can, then write the remaining rules as WOQL
queries that *should return zero rows*, and run them in CI against a branch.

```javascript
// should be empty: reviews with an out-of-range rating
WOQL.and(
  WOQL.triple("v:R", "@schema:rating", "v:Rating"),
  WOQL.or(WOQL.less("v:Rating", 1), WOQL.greater("v:Rating", 10))
)
```

## 9. Anti-patterns

**Modelling both directions of a relationship.** Two properties to keep in sync, no
integrity enforcement, guaranteed drift. Use backlinks.

**`Random` keys on imported reference data.** Re-running the import duplicates
everything. Use `Lexical` or `Hash` on the natural key.

**Everything as a subdocument.** You lose the ability to reference or query the parts,
and duplicate them across parents.

**Everything as `sys:JSON`.** You keep the schema out of your way and lose validation,
GraphQL, and referential integrity along with it. Use it for genuinely unstructured
extras, not as a default.

**`xdd:` types.** They silently discard data in 12.0.6. Model with `xsd:` and small
classes.

**Deep inheritance.** Two levels is usually plenty. Beyond that the GraphQL restrictions
compound and the model gets hard to reason about.

**`List` by reflex.** Most collections are sets.

**`ChangeKey` after ids have escaped.** Every external reference breaks. Decide keys
early.

**A commit per row.** A modelling decision in disguise: it produces thousands of layers
and a slow database. Batch.

## 10. A worked model

Modelling a lending library, applying the above.

**Entities.** Book, Copy, Member, Loan, Author, Branch.

**Which are documents?** All of them. Each has independent identity and is referenced
from elsewhere. `Address` on a `Member` is a subdocument.

**Keys.**

| Class | Key | Why |
|---|---|---|
| `Book` | `Lexical` on `isbn` | Stable global identifier; imports become idempotent. |
| `Copy` | `Lexical` on `barcode` | Physical label, stable. |
| `Member` | `Random` | No stable natural key; people change names. |
| `Loan` | `Random` | An event. |
| `Author` | `Lexical` on `name` | Pragmatic; accept the collision risk or add a discriminator. |
| `Branch` | `Lexical` on `code` | Short stable code. |

**Relationships.** `Copy → Book` (a copy is of a book) and `Copy → Branch`.
`Loan → Copy` and `Loan → Member`. `Book → Author` as a `Set`, because a book has
several authors and the book is written after the author exists.

**`Loan` is an associative entity** — it carries `borrowedOn`, `dueOn`, and an optional
`returnedOn`. Absence of `returnedOn` means "still out", which is exactly what `Optional`
is for.

```json
{ "@type": "Class", "@id": "Loan",
  "@key": { "@type": "Random" },
  "@documentation": { "@comment": "A copy lent to a member." },
  "copy": "Copy",
  "member": "Member",
  "borrowedOn": "xsd:date",
  "dueOn": "xsd:date",
  "returnedOn": { "@type": "Optional", "@class": "xsd:date" } }
```

**Queries fall out for free.** "What has this member got out?" is a backlink:

```graphql
query {
  Member(filter: { name: { eq: "Alice" } }) {
    name
    _member_of_Loan { dueOn copy { barcode } }
  }
}
```

No `loans` property on `Member`, no synchronisation, no duplication.

**Overdue books** — a value comparison, so WOQL:

```javascript
WOQL.and(
  WOQL.triple("v:L", "@schema:dueOn", "v:Due"),
  WOQL.less("v:Due", WOQL.literal("2026-08-10", "xsd:date")),
  WOQL.not(WOQL.triple("v:L", "@schema:returnedOn", "v:Returned"))
)
```

**What the schema cannot enforce:** that `dueOn` is after `borrowedOn`, that a copy is
not lent twice at once, that a member is under their loan limit. Those are application
rules — write them as zero-row WOQL checks and run them in CI.

---

## Exercises

1. Model a blog: posts, authors, comments, tags. Which are subdocuments?
2. A film can now be re-released under a new title. What breaks, and what do you change?
3. Add "member borrowing limits" to the library model. Where does the rule live?
4. You must record *why* a person is credited on a film — actor, director, composer.
   What changes?

<details>
<summary>Answers</summary>

1. Posts, authors and tags are documents (referenced, independently queryable).
   Comments are the interesting case: subdocuments if they only ever appear with their
   post; documents if they can be moderated, linked to, or listed across posts —
   usually documents. Tags want a `Lexical` key so the same tag is one node.
2. A `Lexical` key on `title` + `year` means the id changes when the title does, breaking
   every reference. Switch to `Random` and keep `title` as an ordinary field, or key on
   something immutable. Fixing it later needs a `ChangeKey` migration that rewrites all
   ids.
3. The schema cannot express it — cardinality applies to a property, not to a count of
   related documents. Enforce in the application and add a zero-row WOQL check
   (members with more than N unreturned loans) to CI.
4. `cast` becomes an associative entity: a `Credit` document with `film`, `person` and
   `role`, where `role` is an `Enum`. The `Film.cast` set is replaced by
   `_film_of_Credit` backlinks.

</details>

**Next:** [15 — Reference](../15-reference/)
