# 04 — WOQL

WOQL (Web Object Query Language) is TerminusDB's native query language. It is
**datalog**: you state constraints, and the engine finds every set of variable bindings
that satisfies them. There are no joins because there is nothing to join — a shared
variable *is* the join.

Reach for WOQL when the question is genuinely a question: recursive traversal,
aggregation, conditional bulk updates, or anything where you would otherwise write a
loop in application code.

Every result below was produced against the seeded `admin/example`.

---

## Contents

1. [Three dialects](#1-three-dialects)
2. [Core idea: unification](#2-core-idea-unification)
3. [Triples and quads](#3-triples-and-quads)
4. [Logic: and, or, not, opt](#4-logic)
5. [Documents in WOQL](#5-documents-in-woql)
6. [Filtering and comparison](#6-filtering-and-comparison)
7. [Shaping results](#7-shaping-results)
8. [Aggregation](#8-aggregation)
9. [Path queries](#9-path-queries)
10. [Arithmetic and strings](#10-arithmetic-and-strings)
11. [Writing data with WOQL](#11-writing-data-with-woql)
12. [Complete operator reference](#12-complete-operator-reference)
13. [Traps](#13-traps)

---

## 1. Three dialects

The same query language has three surface syntaxes. They compile to the same AST, but
**they do not share the same spelling of variables or IRIs**, which is the single
biggest source of confusion.

| | Variables | Predicates | Where |
|---|---|---|---|
| **CLI DSL** | `X`, `Title` (Prolog-style, capitalised) | full IRIs: `'terminusdb:///schema#title'` | `tdb.sh query` |
| **JSON-LD** | `{"variable":"Title"}` | prefixed: `@schema:title` | HTTP `/api/woql/...` |
| **Client DSL** | `"v:Title"` | prefixed: `@schema:title` | JS / Python |

The same query, three ways:

```bash
# CLI — capitalised variables, fully-qualified predicate
../00-setup/tdb.sh query admin/example \
  "t(F, 'terminusdb:///schema#title', Title)"
```

```json
// JSON-LD over HTTP
{ "query": {
    "@type": "Triple",
    "subject":   { "@type": "NodeValue", "variable": "F" },
    "predicate": { "@type": "NodeValue", "node": "@schema:title" },
    "object":    { "@type": "Value",     "variable": "Title" } } }
```

```javascript
// JavaScript client
WOQL.triple("v:F", "@schema:title", "v:Title")
```

> **CLI gotcha.** In the CLI DSL, `v:X` is parsed as *the prefix `v` applied to `X`* and
> fails with `unresolvable_prefix(v, v('X'))`. And `@schema:title` does not resolve
> there either — a double-quoted `"@schema:title"` is read as a *string literal*, so it
> matches nothing and silently returns zero rows. Use capitalised variables and full
> IRIs in the CLI; use `v:` and `@schema:` everywhere else.

Run the JSON-LD form like this:

```bash
curl -s -u admin:root -X POST http://localhost:6363/api/woql/admin/example \
  -H 'Content-Type: application/json' --data-binary @query.json
```

## 2. Core idea: unification

A variable that appears twice must take the same value in both places. That is the
whole query planner in one sentence.

```javascript
WOQL.and(
  WOQL.triple("v:F", "@schema:cast", "v:P"),      // F has P in its cast
  WOQL.triple("v:P", "@schema:name", "v:Name")    // ... and P is named Name
)
```

`v:P` links the two patterns, so you get film–person pairs. In SQL that is a join; here
it is just the same letter twice.

Results come back as **bindings** — one row per solution:

```json
{"api:variable_names":["F","Title"],
 "bindings":[{"F":"Film/The%20Tide+2021",
              "Title":{"@type":"xsd:string","@value":"The Tide"}}]}
```

Node values are plain strings; literals are `{"@type":…,"@value":…}` objects.

### Modes

Every WOQL operator has *modes* — which arguments may be unbound. `greater(X, 5)`
cannot invent an `X`; something must bind it first. If nothing can, you get:

```json
{"@type":"api:NoViableMode",
 "api:message":"The query you have sent has no viable mode.
                Some variables can not be bound under any reordering."}
```

The fix is always the same: add a pattern that **generates** the variable — usually a
`triple` or an `isa` — before the one that merely tests it. The engine reorders
automatically (disable with `--optimize false`), so order in your source rarely matters;
what matters is that a generator exists.

## 3. Triples and quads

```javascript
WOQL.triple("v:S", "v:P", "v:O")          // instance graph
WOQL.quad("v:S", "v:P", "v:O", "schema")  // a named graph
```

`triple` reads the instance graph. `quad` takes a graph — `instance`, `schema`, or a
full graph path — which is how you query the schema itself:

```javascript
WOQL.quad("v:C", "rdf:type", "v:T", "schema")
```

Dump everything (useful once, to see how documents decompose):

```bash
../00-setup/tdb.sh query admin/example "t(S, P, O)"
```

## 4. Logic

```javascript
WOQL.and(a, b)     // both
WOQL.or(a, b)      // either
WOQL.not(a)        // negation as failure — a must have NO solution
WOQL.opt(a)        // optional: succeeds regardless; variables may stay unbound
WOQL.once(a)       // first solution only
```

**Films with no recorded budget** — `not` over an already-bound `v:F`:

```javascript
WOQL.and(
  WOQL.triple("v:F", "@schema:title", "v:T"),
  WOQL.not(WOQL.triple("v:F", "@schema:budget", "v:B"))
)
```
```json
[{"F":"Film/Paper%20Moonlight+2018","T":{"@value":"Paper Moonlight"},"B":null}]
```

`not` needs its variables bound from outside; a bare `not(triple(...))` with everything
free has no viable mode.

`opt` is the left join — the row survives and the variable is `null`:

```javascript
WOQL.and(
  WOQL.triple("v:F", "@schema:title", "v:T"),
  WOQL.opt(WOQL.triple("v:F", "@schema:budget", "v:B"))
)
```
```json
[{"F":"Film/Night%20Shift+2022","T":{"@value":"Night Shift"},"B":{"@value":2750000}},
 {"F":"Film/Paper%20Moonlight+2018","T":{"@value":"Paper Moonlight"},"B":null}]
```

## 5. Documents in WOQL

You rarely want raw triples. `read_document` gives you the whole JSON document:

```javascript
WOQL.and(
  WOQL.isa("v:V", "@schema:Venue"),
  WOQL.read_document("v:V", "v:Doc")
)
```
```json
{"V":"Venue/c7710…",
 "Doc":{"@id":"Venue/c7710…","@type":"Venue","name":"Savoy","capacity":300,
        "contact":{"@type":"ContactMethod","email":"box@savoy.example"},
        "location":"Coordinate/811464…"}}
```

`isa(X, Type)` constrains a document's type and is the usual generator.

Writing counterparts: `insert_document`, `update_document`, `delete_document` —
see [§11](#11-writing-data-with-woql).

## 6. Filtering and comparison

```javascript
WOQL.greater("v:Y", 2020)   //  >
WOQL.less("v:Y", 2020)      //  <
WOQL.eq("v:A", "v:B")       //  unify / equality
```

The full set at AST level is `Greater`, `Less`, `Gte`, `Lte`, `Equals`, `InRange`.

```javascript
WOQL.and(
  WOQL.triple("v:F", "@schema:year", "v:Y"),
  WOQL.greater("v:Y", 2020)
)
```
→ Night Shift (2022), Second Wave (2024), The Tide (2021).

Comparison needs a bound variable, so always pair it with a generating triple.

### Typed literals

Values in the store are typed. When you compare against a literal that is not an
integer or string, wrap it:

```javascript
WOQL.triple("v:P", "@schema:birthDate", WOQL.literal("1980-04-12", "xsd:date"))
```

A plain `"1980-04-12"` is an `xsd:string` and will not match an `xsd:date`. This
catches everyone once.

## 7. Shaping results

```javascript
WOQL.select("v:Title", "v:Y", query)      // project these variables
WOQL.distinct("v:G", query)               // dedupe on these variables
WOQL.limit(10, query)                     // first 10
WOQL.start(20, query)                     // skip 20
WOQL.order_by(["v:Y", "desc"], query)     // sort
```

Sorting descending, then projecting:

```javascript
WOQL.select("v:Title", "v:Y",
  WOQL.order_by(["v:Y", "desc"],
    WOQL.and(WOQL.triple("v:F", "@schema:title", "v:Title"),
             WOQL.triple("v:F", "@schema:year",  "v:Y"))))
```
```json
[{"Title":"Second Wave","Y":2024},{"Title":"Night Shift","Y":2022},
 {"Title":"The Tide","Y":2021},{"Title":"Salt Roads","Y":2019},
 {"Title":"Paper Moonlight","Y":2018}]
```

> **Two traps, both silent.**
>
> `WOQL.order_by("v:Y", "desc", query)` looks right and is wrong: extra strings are read
> as *more variables to sort by*, so you get an ascending sort plus a junk `"desc": null`
> column. Direction must be an **array pair**: `order_by(["v:Y","desc"], query)`.
>
> `distinct` dedupes on the *whole row*, not just the named variable. Deduping genres
> needs a `select` to drop the other columns first:
>
> ```javascript
> WOQL.select("v:G", WOQL.distinct("v:G", WOQL.triple("v:F","@schema:genre","v:G")))
> ```
> → 5 rows, one per genre. Without the `select`, `v:F` is still in the row and you get
> every film back.

## 8. Aggregation

```javascript
WOQL.count("v:N", query)                          // count solutions
WOQL.group_by("v:Group", "v:Template", "v:Out", query)
WOQL.sum("v:List", "v:Total")
WOQL.length("v:List", "v:N")
```

Count the films:

```javascript
WOQL.count("v:N", WOQL.triple("v:F", "@schema:title", "v:T"))
```
```json
[{"N":{"@type":"xsd:decimal","@value":5}}]
```

Group titles by genre:

```javascript
WOQL.group_by("v:G", "v:Title", "v:Titles",
  WOQL.and(WOQL.triple("v:F", "@schema:genre", "v:G"),
           WOQL.triple("v:F", "@schema:title", "v:Title")))
```
```json
[{"G":"@schema:Genre/comedy","Titles":["Paper Moonlight"]},
 {"G":"@schema:Genre/documentary","Titles":["Salt Roads"]},
 {"G":"@schema:Genre/drama","Titles":["Second Wave"]},
 {"G":"@schema:Genre/sci_fi","Titles":["The Tide"]},
 {"G":"@schema:Genre/thriller","Titles":["Night Shift"]}]
```

The three arguments are *group key*, *value template*, *output variable*. `sum` and
`length` then consume the collected list:

```javascript
WOQL.and(
  WOQL.group_by("v:All", "v:R", "v:Ratings",
    WOQL.triple("v:Rev", "@schema:rating", "v:R")),
  WOQL.sum("v:Ratings", "v:Total"))
```
```json
[{"Ratings":[7,10,8,9,6],"Total":{"@type":"xsd:decimal","@value":40}}]
```

Database-wide statistics:

```javascript
WOQL.triple_count("admin/example", "v:N")   // → 763
WOQL.size("admin/example", "v:S")           // → 18576 (bytes)
```

Both take a **resource path**, not a graph name.

## 9. Path queries

Regular-expression traversal over edges — the thing that is painful in SQL.

```javascript
WOQL.path("v:Start", pattern, "v:End", "v:Path")
```

| Pattern | Meaning |
|---|---|
| `"@schema:cast"` | one hop |
| `"@schema:cast+"` | one or more |
| `"@schema:cast*"` | zero or more |
| `"@schema:cast{1,3}"` | between 1 and 3 hops |
| `"<@schema:cast"` | traverse **backwards** |
| `"@schema:a,@schema:b"` | sequence |
| `"@schema:a\|@schema:b"` | alternation |

```javascript
WOQL.path("v:F", "@schema:cast", "v:P", "v:Path")
```

The `v:Path` variable is bound to the edges traversed:

```json
{"F":"Film/Night%20Shift+2022","P":"Person/GRvDskrQkF5cbFkM",
 "Path":[{"@type":"woql:Edge","woql:subject":"Film/Night%20Shift+2022",
          "woql:predicate":"@schema:cast","woql:object":"Person/GRvDskrQkF5cbFkM"}]}
```

Co-stars — people reachable from a person by going *back* up a cast edge and forward
down another:

```javascript
WOQL.path("v:P1", "<@schema:cast,@schema:cast", "v:P2", "v:Path")
```

At AST level these compile to `PathPredicate`, `InversePathPredicate`, `PathSequence`,
`PathOr`, `PathPlus`, `PathStar` and `PathTimes`.

## 10. Arithmetic and strings

Arithmetic goes inside `eval`:

```javascript
WOQL.eval(WOQL.plus("v:Y", 1), "v:Next")
WOQL.eval(WOQL.times(WOQL.minus("v:B", 1000), 2), "v:Adjusted")
```

Operators: `plus`, `minus`, `times`, `divide` (rational), `div` (integer), `exp`,
`floor`.

```javascript
WOQL.and(WOQL.triple("v:F","@schema:year","v:Y"),
         WOQL.eval(WOQL.plus("v:Y", 1), "v:Next"))
```
→ `{"Y":2022,"Next":2023}`, and so on. Note results come back as `xsd:decimal`.

Strings:

```javascript
WOQL.upper("v:T", "v:U")            WOQL.lower("v:T", "v:L")
WOQL.trim("v:T", "v:Trimmed")       WOQL.concat(["a", "v:B"], "v:Out")
WOQL.substring("v:T", 0, 3, 0, "v:Sub")
WOQL.split("v:T", " ", "v:Parts")   WOQL.join("v:Parts", "-", "v:Joined")
WOQL.pad("v:T", "0", 8, "v:Padded")
WOQL.re("regex", "v:T", "v:Matches")
WOQL.like("v:A", "v:B", "v:Similarity")
```

```javascript
WOQL.and(WOQL.triple("v:F","@schema:title","v:T"), WOQL.re(".*Tide.*","v:T","v:M"))
```
```json
[{"T":"The Tide","M":["The Tide"],"F":"Film/The%20Tide+2021"}]
```

Type conversion:

```javascript
WOQL.typecast("v:Y", "xsd:string", "v:S")   // 2022 → "2022"
```

Also available: `dot` (pull a field out of a document or JSON), `member` (list
membership), `length`, `size`, `slice`, and a family of temporal helpers —
`date_duration`, `day_of_week`, `iso_week`, `month_start_date`, `interval_relation`.

## 11. Writing data with WOQL

WOQL is not read-only. This is its real advantage: the *selection* and the *update* are
one atomic query, so "give everyone matching X a new field" needs no round trip.

```javascript
WOQL.add_triple("v:S", "@schema:p", "v:O")
WOQL.delete_triple("v:S", "@schema:p", "v:O")
WOQL.insert_document(doc, "v:Id")
WOQL.update_document(doc, "v:Id")
WOQL.delete_document("v:Id")
```

Delete every review with a rating below 7:

```javascript
WOQL.and(
  WOQL.triple("v:R", "rdf:type", "@schema:Review"),
  WOQL.triple("v:R", "@schema:rating", "v:Rating"),
  WOQL.less("v:Rating", 7),
  WOQL.delete_document("v:R")
)
```

Run it from the CLI (note it commits, so give it a message):

```bash
../00-setup/tdb.sh query admin/example "<query>" \
  --author me --message 'prune low ratings'
```

The response reports what changed:

```json
{"api:status":"api:success","inserts":0,"deletes":12,"transaction_retry_count":0}
```

Each WOQL write is one commit. If it fails, nothing is applied.

There are also `added_triple` / `removed_triple` (and quad forms), which match only what
changed *in this commit* — the basis for building change feeds.

## 12. Complete operator reference

Every query word in TerminusDB 12, taken from the server's own WOQL schema.

**Logic and control**
`And` `Or` `Not` `Optional` `Once` `Immediately` `If` `True` `Select` `Distinct`
`From` `Into` `Using` `Comment` `Pin` `Call` `Collect` `Sequence`

**Matching**
`Triple` `Quad` `AddTriple` `AddLink` `AddData` `DeleteTriple` `DeleteLink`
`AddedTriple` `AddedLink` `AddedData` `DeletedTriple` `DeletedLink` `Data` `Link`
`IsA` `Subsumption` `TypeOf` `Path` `Member` `SetMember`

**Documents**
`ReadDocument` `InsertDocument` `UpdateDocument` `DeleteDocument`

**Comparison**
`Equals` `Greater` `Less` `Gte` `Lte` `InRange`

**Result shaping**
`Limit` `Start` `OrderBy` `GroupBy` `Count` `Sum` `Length` `Size` `TripleCount`
`Dot` `Slice` `ListToSet`

**Sets**
`SetUnion` `SetIntersection` `SetDifference`

**Strings**
`Concatenate` `Join` `Split` `Substring` `Trim` `Upper` `Lower` `Pad` `Regexp` `Like`

**Arithmetic** (inside `Eval`)
`Plus` `Minus` `Times` `Divide` `Div` `Exp` `Floor`

**Keys and types**
`LexicalKey` `HashKey` `RandomKey` `Typecast`

**Temporal**
`DateDuration` `DayAfter` `DayBefore` `Interval` `IntervalRelation`
`IntervalRelationTyped` `IntervalDurationEnd` `IntervalStartDuration` `IsoWeek`
`MonthStartDate` `MonthStartDates` `MonthEndDate` `MonthEndDates` `RangeMin`
`RangeMax` `Weekday` `WeekdaySundayStart`

**External data**
`Get` `Put` `QueryResource` — CSV in and out, see [13-import-export](../13-import-export/).

**Path patterns**
`PathPredicate` `InversePathPredicate` `PathSequence` `PathOr` `PathPlus` `PathStar`
`PathTimes`

The JavaScript client exposes 110 helper functions, mostly snake_case versions of the
above (`read_document`, `order_by`, `triple_count`).

## 13. Traps

| Trap | Symptom | Fix |
|---|---|---|
| `v:X` in the CLI DSL | `unresolvable_prefix(v, v('X'))` | Capitalised bare variables: `X`. |
| `"@schema:title"` in the CLI DSL | zero rows, no error | Full IRI: `'terminusdb:///schema#title'`. |
| `order_by("v:Y","desc",q)` | ascending, plus a `desc: null` column | `order_by(["v:Y","desc"], q)`. |
| `distinct` alone | duplicates remain | Wrap in `select` with only the deduped variables. |
| Untyped literal comparison | zero rows | `WOQL.literal(v, "xsd:date")`. |
| Test without generator | `api:NoViableMode` | Add a `triple`/`isa` that binds the variable. |
| `triple_count("instance", …)` | `Badly formed ast` | Pass a resource path: `"admin/example"`. |
| Forgetting a message on a write | commit with a useless message | Pass `--author` / `--message`. |

---

## Files here

| File | What it does |
|---|---|
| [`examples.js`](examples.js) | Every query in this section, runnable. |
| [`query.json`](query.json) | A JSON-LD WOQL query for `curl`. |

```bash
cd 04-woql && npm install @terminusdb/terminusdb-client && node examples.js
```

## Exercises

1. Every person who has appeared in a film with Alice Murphy (excluding Alice).
2. Average rating per film. (`sum` and `length` are your friends.)
3. Every film whose producer is a `Studio` founded before 2000.
4. Give every film without a budget a budget of 0, in one query.

<details>
<summary>Hints</summary>

1. `path("v:Alice", "@schema:cast<,@schema:cast", "v:Other", "v:P")` — forwards then
   backwards — then exclude Alice with `not(eq(...))`.
2. `group_by` the ratings per film, then `sum` and `length`, then `eval(divide(...))`.
3. Join `Film → producer → Studio → founded`; `founded` is `xsd:gYear`, so compare with
   a typed literal.
4. `and(isa(v:F,"@schema:Film"), not(triple(v:F,"@schema:budget",v:B)), add_triple(v:F,"@schema:budget", literal(0,"xsd:decimal")))`.

</details>

**Next:** [05 — GraphQL](../05-graphql/)
