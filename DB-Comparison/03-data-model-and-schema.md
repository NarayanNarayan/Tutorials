# 03 · Data Model & Schema

## The schema strictness spectrum

```
  schemaless ─────────────────────────────────────────────────────► rigid

     Neo4j              PostgreSQL          LadybugDB       TerminusDB
  (optional,          (mandatory,         (mandatory,      (mandatory,
   constraints         declared DDL,       typed, PK        versioned as
   bolted on)          rich constraints)   required)        data, no value
                                                            constraints)
```

The two ends are more interesting than the middle. **Neo4j** lets you write any node with
any properties and then bolt on constraints where you care — flexible, but nothing stops
drift. **TerminusDB** is the strictest about *shape* and the weakest about *values*: it
will reject a document with a missing mandatory field or a wrong cardinality, but it has
no concept of "this integer must be between 1 and 5". PostgreSQL, with `CHECK`
constraints, is the only one of the four that enforces value-level rules in the database.

---

## One domain, four schemas

A small open-source ecosystem: people work at companies and contribute commits to
packages; packages depend on other packages.

### PostgreSQL

```sql
CREATE TABLE company (
    id          BIGSERIAL PRIMARY KEY,
    name        TEXT NOT NULL UNIQUE,
    founded     DATE
);

CREATE TABLE person (
    id          BIGSERIAL PRIMARY KEY,
    name        TEXT NOT NULL UNIQUE,
    country     CHAR(2) NOT NULL,
    karma       INTEGER NOT NULL DEFAULT 0 CHECK (karma >= 0),
    languages   TEXT[] NOT NULL DEFAULT '{}',
    company_id  BIGINT REFERENCES company(id) ON DELETE SET NULL
);

CREATE TABLE package (
    id          BIGSERIAL PRIMARY KEY,
    name        TEXT NOT NULL UNIQUE,
    description TEXT,
    embedding   REAL[]
);

CREATE TABLE contributes_to (
    person_id   BIGINT NOT NULL REFERENCES person(id)  ON DELETE CASCADE,
    package_id  BIGINT NOT NULL REFERENCES package(id) ON DELETE CASCADE,
    commits     INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (person_id, package_id)
);

CREATE TABLE depends_on (
    package_id  BIGINT NOT NULL REFERENCES package(id) ON DELETE CASCADE,
    depends_id  BIGINT NOT NULL REFERENCES package(id) ON DELETE CASCADE,
    is_optional BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (package_id, depends_id),
    CHECK (package_id <> depends_id)
);

CREATE INDEX ON contributes_to (package_id);
CREATE INDEX ON depends_on (depends_id);
```

Note what only PostgreSQL gives you here: `CHECK` constraints on values, `ON DELETE`
referential actions, composite primary keys, and the need to hand-create reverse indexes
because a foreign key does not index itself.

### LadybugDB

```cypher
CREATE NODE TABLE Company (
    name    STRING PRIMARY KEY,
    founded DATE
);

CREATE NODE TABLE Person (
    name      STRING PRIMARY KEY,
    country   STRING,
    karma     INT64 DEFAULT 0,
    languages STRING[]
);

CREATE NODE TABLE Package (
    name        STRING PRIMARY KEY,
    description STRING,
    embedding   FLOAT[4]
);

CREATE REL TABLE WorksAt (FROM Person TO Company, since DATE, MANY_ONE);
CREATE REL TABLE ContributesTo (FROM Person TO Package, commits INT64 DEFAULT 0, MANY_MANY);
CREATE REL TABLE DependsOn (FROM Package TO Package, is_optional BOOLEAN DEFAULT false, MANY_MANY);
```

Structurally close to SQL DDL, which is the point — but with two graph-specific ideas.
The `FROM … TO` clause declares the endpoint types (note: **no comma between `FROM` and
`TO`**, a comma only between multiple endpoint pairs), and the multiplicity keyword is an
*enforced constraint*, not a hint. `MANY_ONE` means a person can work at only one
company, and a write that violates it is rejected.

A single relationship table can carry several endpoint pairs, which is how you model
something like `Sponsors` connecting `Company → Package` and `Company → Person` with
shared columns.

### Neo4j

There is no DDL. You write data and then add constraints:

```cypher
CREATE CONSTRAINT company_name IF NOT EXISTS
  FOR (c:Company) REQUIRE c.name IS UNIQUE;
CREATE CONSTRAINT person_name IF NOT EXISTS
  FOR (p:Person) REQUIRE p.name IS UNIQUE;
CREATE CONSTRAINT package_name IF NOT EXISTS
  FOR (k:Package) REQUIRE k.name IS UNIQUE;

// Enterprise only:
CREATE CONSTRAINT person_country IF NOT EXISTS
  FOR (p:Person) REQUIRE p.country IS NOT NULL;
CREATE CONSTRAINT person_karma_type IF NOT EXISTS
  FOR (p:Person) REQUIRE p.karma IS :: INTEGER;

CREATE INDEX package_desc IF NOT EXISTS FOR (k:Package) ON (k.description);
```

Relationships need no declaration at all. `(:Person)-[:CONTRIBUTES_TO {commits: 12}]->(:Package)`
just works, as does `(:Package)-[:CONTRIBUTES_TO]->(:Person)` if someone writes it by
mistake — nothing constrains endpoint types. Note how much of the useful enforcement
(existence, node key, property type) sits behind the Enterprise licence: on Community you
effectively get uniqueness and nothing else.

### TerminusDB

The schema is a set of JSON documents committed into the `schema` graph:

```json
[
  { "@type": "Class", "@id": "Company",
    "@key": { "@type": "Lexical", "@fields": ["name"] },
    "name": "xsd:string",
    "founded": { "@type": "Optional", "@class": "xsd:date" } },

  { "@type": "Class", "@id": "Person",
    "@key": { "@type": "Lexical", "@fields": ["name"] },
    "name": "xsd:string",
    "country": "xsd:string",
    "karma": { "@type": "Optional", "@class": "xsd:integer" },
    "languages": { "@type": "Set", "@class": "xsd:string" },
    "works_at": { "@type": "Optional", "@class": "Company" } },

  { "@type": "Class", "@id": "Package",
    "@key": { "@type": "Lexical", "@fields": ["name"] },
    "name": "xsd:string",
    "description": { "@type": "Optional", "@class": "xsd:string" },
    "depends_on": { "@type": "Set", "@class": "Package" } },

  { "@type": "Class", "@id": "Contribution",
    "@key": { "@type": "Hash", "@fields": ["person", "package"] },
    "person": "Person",
    "package": "Package",
    "commits": "xsd:integer" }
]
```

Two things are worth noticing. First, a bare property is **mandatory and single-valued**;
you opt out with `Optional`. There is no `null` — you omit the key. Second, an edge with
properties has to be **reified** into its own class (`Contribution`), exactly as a join
table in SQL, because a triple has no room for attributes. Neo4j and LadybugDB both let
you hang properties directly on the relationship; TerminusDB and PostgreSQL do not.

The `@key` strategy determines the document's identity:

| Strategy | Id derived from | Same content → same id | Human-readable |
|---|---|---|---|
| `Random` (default) | nothing | no | no |
| `Lexical` | chosen `@fields` | yes — enables upsert | yes |
| `Hash` | SHA-256 of chosen fields | yes | no |
| `ValueHash` | all properties | yes | no |

`Lexical` is what makes idempotent re-import work: re-inserting the same document
produces the same IRI and replaces rather than duplicates. Key strategy is **not
inherited**, and changing it requires a `ChangeKey` migration that rewrites every id in
the class.

---

## Where relationship properties can live

| | Property on the edge itself? | If not, what then |
|---|---|---|
| Neo4j | Yes, natively | — |
| LadybugDB | Yes, natively (typed columns on the rel table) | — |
| PostgreSQL | No | Columns on the join table |
| TerminusDB | No | Reify into an intermediate class |

This one difference drives a surprising amount of modelling. In Neo4j and LadybugDB,
`(p)-[c:ContributesTo {commits: 40}]->(k)` is one hop and the property is right there. In
TerminusDB and PostgreSQL the same fact is a separate entity you must traverse *through*,
which doubles the hop count for any query that touches it.

Neo4j's modelling chapter gives the rule for when to reify anyway, even where you do not
have to: when the connection involves more than two entities, when something else needs
to reference the connection, or when the same pair can be connected repeatedly with
distinct identity.

---

## Type systems

| | LadybugDB | Neo4j | TerminusDB | PostgreSQL |
|---|---|---|---|---|
| Integers | `INT8/16/32/64/128`, `UINT8/16/32/64` | `INTEGER` (64-bit) only | `xsd:integer`, sized xsd variants | `SMALLINT`/`INTEGER`/`BIGINT` |
| Exact decimal | `DECIMAL(p,s)` | **None** — store minor units | `xsd:decimal` (exact rationals) | `NUMERIC`/`DECIMAL` |
| Float | `FLOAT`, `DOUBLE` | `FLOAT` (64-bit) | `xsd:float`, `xsd:double` | `REAL`, `DOUBLE PRECISION` |
| String | `STRING` | `STRING` | `xsd:string` | `CHAR`/`VARCHAR`/`TEXT` |
| Boolean | `BOOL` | `BOOLEAN` | `xsd:boolean` | `BOOLEAN` |
| Temporal | `DATE`, `TIMESTAMP` (+`_TZ`/`_NS`/`_MS`/`_SEC`), `INTERVAL` | `DATE`, `TIME`, `DATETIME`, local variants, `DURATION` | `xsd:date`, `xsd:dateTime`, … | `DATE`, `TIME`, `TIMESTAMP`, `TIMESTAMPTZ`, `INTERVAL` |
| UUID | `UUID` | via `STRING` | via string | `UUID` |
| Binary | `BLOB`/`BYTEA` | **Not storable** | — | `BYTEA` |
| Lists | `LIST` (homogeneous), `ARRAY` (fixed length) | `LIST` — homogeneous, no nulls, **no nesting** | `Set`/`List`/`Array` families | Arrays, incl. multidimensional |
| Structs / nesting | `STRUCT`, `MAP`, `UNION` | **No maps, no nested lists** | Subdocuments, inheritance, tagged unions | Composite types, `JSONB` |
| JSON | `JSON` (extension) | Only as a string | `sys:JSON` (opaque, not queryable per-field) | **`JSON`/`JSONB`** with operators and GIN indexes |
| Spatial | **None** | `POINT` (WGS-84 + Cartesian, 2D/3D) | via coordinate classes | **PostGIS** — the industry standard |
| Vectors | `FLOAT[n]` + ANN index | `LIST<FLOAT>` + HNSW index (5.13+) | needs external indexer | `pgvector` extension |
| Ranges | — | — | — | `INT4RANGE`, `TSRANGE`, … with GiST |
| Auto-increment | `SERIAL` (PK only) | internal ids only | key strategies | `SERIAL`/`IDENTITY`/sequences |
| Enums | — | — | **`Enum` class** | `CREATE TYPE … AS ENUM` |

Three things jump out.

**Neo4j's type system is the thinnest.** No decimal (store money as integer minor units),
no maps, no nested lists, no binary. The tutorial lists four workarounds for the no-maps
rule — flatten to prefixed properties, promote to a related node, serialise to a JSON
string, or keep parallel key/value lists — none of them pleasant. On the other hand it
has the best temporal model of the four, with proper calendar-aware durations carrying
separate month, day and second components.

**LadybugDB's is the richest for analytics.** `INT128`, unsigned integers, `DECIMAL`,
`STRUCT`, `MAP`, fixed-width `ARRAY` — this is a column store's type system, and it maps
cleanly onto Parquet and Arrow. That is not a coincidence; it is what makes the
zero-friction DataFrame interop work.

**PostgreSQL's is the richest overall**, and the gap widens with extensions. `JSONB` with
containment operators and GIN indexes is a genuinely excellent semi-structured store, and
PostGIS is not merely "PostgreSQL's spatial option", it is the reference implementation
for spatial SQL. Neither LadybugDB nor TerminusDB has anything comparable in either area.

### Type gotchas worth memorising

- **LadybugDB** — lists must be homogeneous (Neo4j allows mixed); `sum()` over `INT64`
  returns `INT128`; `CAST(3.7 AS INT64)` **rounds** to 4 rather than truncating;
  `NULL = NULL` is `NULL`; there is no `REMOVE`, use `SET n.prop = NULL`.
- **Neo4j** — `null` is absence, never a stored value; lists cannot contain nulls or other
  lists; `point.distance` silently returns null across mismatched coordinate systems.
- **TerminusDB 12.0.6** — the `xdd:` extended types (coordinate, email, and friends) are
  accepted on insert but **the values are silently never stored**. This is verified engine
  behaviour, not a doc quirk, and it is the nastiest single trap in the comparison because
  nothing errors.
- **PostgreSQL** — `TIMESTAMP` without time zone is almost never what you want;
  `CHAR(n)` pads; `NUMERIC` is exact but slow compared to `BIGINT`.

---

## Identity

| | How a record is identified | Stable across reload? |
|---|---|---|
| PostgreSQL | Whatever you declare as `PRIMARY KEY` | Yes, if it is a business key |
| LadybugDB | Mandatory single-column PK per node table; relationships get internal ids | Yes for nodes; internal edge ids are not stable |
| Neo4j | Internal `elementId()`, plus whatever you constrain to be unique | **No** — never persist internal ids externally |
| TerminusDB | An IRI produced by the `@key` strategy | `Lexical`/`Hash`/`ValueHash`: yes. `Random`: no |

The Neo4j one is a well-known footgun: internal ids can be reused after deletion, so
storing them in another system is a latent correctness bug. Always constrain a business
key. LadybugDB removes the temptation by requiring a primary key up front, and its lack
of composite keys — `PRIMARY KEY (a, b)` parses but only a single column is honoured —
occasionally forces you to synthesise a concatenated key.

---

## Integrity guarantees

| Guarantee | LadybugDB | Neo4j | TerminusDB | PostgreSQL |
|---|---|---|---|---|
| Declared types enforced | Yes | Enterprise only | Yes | Yes |
| Mandatory field enforced | Non-PK columns nullable | Enterprise only | **Yes, by default** | `NOT NULL` |
| Uniqueness | PK only | Yes (Community) | Only via key strategy | `UNIQUE`, incl. partial and composite |
| Endpoint types of an edge | **Yes** — declared in the rel table | No | Yes — the property's `@class` | `FOREIGN KEY` |
| Cardinality of an edge | **Yes** — `MANY_ONE`, `ONE_ONE` … | No | `@min/@max_cardinality` on `Set` | Via `UNIQUE` on the join table |
| Referential integrity on delete | Detach/cascade semantics | `DETACH DELETE` | **No cascade — dangling refs allowed** | `ON DELETE CASCADE`/`SET NULL`/`RESTRICT` |
| Value constraints (ranges, patterns) | No | No | **No** | **`CHECK`** |
| Cross-row / cross-table rules | No | No | No | `CHECK`, triggers, exclusion constraints |
| Custom logic on write | No | No | No | **Triggers** |

Two entries deserve emphasis.

**Only PostgreSQL enforces values.** If "rating must be 1 to 5" or "end date must follow
start date" has to hold, the other three will not hold it for you. TerminusDB's tutorial
is explicit: the schema checks shape and type, not values, and your options are `Enum`,
application logic, or WOQL test queries run after the fact.

**TerminusDB allows dangling references.** Deleting a document does not cascade and does
not prevent other documents from still pointing at it. Subdocuments are the exception —
they are owned by their parent and deleted with it. `Foreign` references to other
databases are stored entirely unchecked.

---

## The distinctive modelling constructs

Each database has constructs the others simply do not have.

**PostgreSQL** — `CHECK` and exclusion constraints, `ON DELETE` referential actions,
triggers (before/after/instead-of, plus event triggers on DDL), views and materialised
views, generated columns, table partitioning by range/list/hash, row-level security
policies, domains, and composite and range types.

**Neo4j** — multiple labels per node (`(:Person:Employee)`), which is genuinely useful for
modelling roles and lifecycle states and which LadybugDB cannot express at all. Also
relationship indexes, and full spatial point types with distance and bounding-box
predicates.

**LadybugDB** — enforced relationship multiplicity, multiple `FROM…TO` pairs on one
relationship table, fixed-width `ARRAY` types made for embeddings, and `STRUCT`/`MAP`
columns. Also `CREATE GRAPH`, an open-typed escape hatch when you genuinely do not know
the schema in advance.

**TerminusDB** — the richest *document* modelling of the four: class inheritance
(multiple inheritance allowed, must form a DAG), `@abstract` classes, `TaggedUnion` and
`@oneOf` for "exactly one of these", `@subdocument` for owned composition, `@unfoldable`
for classes that expand inline wherever referenced, and `Enum` as a first-class class
type. And because the schema is itself versioned data, you can diff and branch a schema
change alongside the data migration that accompanies it. Nothing else here can do that.

### TerminusDB modelling traps

- `@subdocument` requires a `Random` or `ValueHash` key, cannot be inserted, updated or
  deleted independently, and **cannot be shared** between parents.
- `@unfoldable` applies to the class being pointed at, not the pointer, and is not
  recursive by default. Property-level `@unfold` is accepted by validation but did not
  work in 12.0.6.
- `ValueHash` keys cannot be used on cyclic structures.
- `raw_json=true` documents bypass the schema entirely: no validation, no referential
  integrity, no GraphQL.

---

## Schema evolution

| | Mechanism | Online? | The catch |
|---|---|---|---|
| PostgreSQL | `ALTER TABLE` | Mostly — adding a nullable column is metadata-only | Some rewrites take an `ACCESS EXCLUSIVE` lock |
| Neo4j | No DDL; write the new shape with Cypher/APOC | Yes | Refactoring is a data migration you write yourself, batched with `CALL IN TRANSACTIONS` |
| LadybugDB | `ALTER TABLE ADD/DROP/RENAME COLUMN`, `RENAME TO` | Single writer, so no | Cannot move a node between tables; renaming a table with a `SERIAL` column breaks `DROP` in 0.19.1 |
| TerminusDB | Schema documents + a migration API | Yes | Changing `@key` rewrites every id; migrations are versioned like everything else |

Neo4j's answer is the most flexible and the most work: since there is no schema to alter,
the standard pattern is to write the new shape alongside the old, verify it, migrate the
application, and drop the old shape last. TerminusDB's is the most interesting, because a
schema migration is a commit — you can branch it, test against the branch, diff the
result, and merge.

---

Next: [04 · Query languages](04-query-languages.md)
