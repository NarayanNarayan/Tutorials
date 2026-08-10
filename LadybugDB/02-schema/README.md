# 02 — Schema & DDL

LadybugDB requires a schema. Every node table and relationship table is declared with
typed columns before any data goes in. This is the biggest departure from Neo4j and the
thing that makes the columnar engine possible.

The tutorial schema is [`../00-setup/dataset/schema.cypher`](../00-setup/dataset/schema.cypher);
this section takes it apart.

---

## 1. Node tables

```cypher
CREATE NODE TABLE Person (
    name      STRING PRIMARY KEY,
    country   STRING,
    joined    DATE,
    karma     INT64 DEFAULT 0,
    languages STRING[]
);
```

Rules:

- **A primary key is mandatory** on node tables. It may be `STRING`, a numeric type,
  `DATE`, `BLOB` or `SERIAL`.
- The primary key is automatically indexed. There are no other user-defined indexes on
  properties — see [09-indexes-search](../09-indexes-search/) for FTS and vector, which
  are a different mechanism.
- `DEFAULT` accepts literals and function calls (`current_timestamp()`).
- Columns may be scalars, `LIST`s (`STRING[]`), fixed `ARRAY`s (`FLOAT[4]`), `STRUCT`s,
  or `MAP`s.

The key can also be declared separately, which is the only way to spell a composite-
looking key (LadybugDB takes a single column):

```cypher
CREATE NODE TABLE User (
    name STRING,
    age  INT64,
    PRIMARY KEY (name)
);
```

`SERIAL` gives you auto-increment:

```cypher
CREATE NODE TABLE Event (id SERIAL PRIMARY KEY, what STRING);
CREATE (:Event {what: 'first'});
CREATE (:Event {what: 'second'});
MATCH (e:Event) RETURN e.id, e.what;
```
```
┌────────┬─────────┐
│ e.id   │ e.what  │
│ SERIAL │ STRING  │
├────────┼─────────┤
│ 0      │ first   │
│ 1      │ second  │
└────────┴─────────┘
```

## 2. Relationship tables

```cypher
CREATE REL TABLE ContributesTo (
    FROM Person TO Package,
    commits INT64 DEFAULT 0,
    since   DATE,
    MANY_MANY
);
```

- **No comma between `FROM` and `TO`.** There *is* a comma between pairs.
- Relationships have no primary key; the engine assigns internal edge ids.
- They are directional. `(a)-[:R]->(b)` is not `(b)-[:R]->(a)`.

### Multiplicity

`MANY_MANY` (default), `MANY_ONE`, `ONE_MANY`, `ONE_ONE`. It is a real constraint, not a
hint:

```cypher
CREATE REL TABLE WorksAt (FROM Person TO Company, role STRING, MANY_ONE);
```

`MANY_ONE` here means many people, one company each — a second `WorksAt` from the same
person is rejected. Declaring multiplicity lets the engine store and plan better, so
declare it when it is true.

### Multiple FROM–TO pairs

One relationship table can connect several table pairs:

```cypher
CREATE REL TABLE Sponsors (
    FROM Company TO Package,
    FROM Company TO Person,
    amount DECIMAL(10, 2),
    year   INT64
);
```

Both edges live in one table with one set of columns. Use it when the relationship
means the same thing regardless of endpoint type; use separate tables when it does not.

## 3. IF NOT EXISTS

```cypher
CREATE NODE TABLE IF NOT EXISTS Person (name STRING PRIMARY KEY);
CREATE REL TABLE  IF NOT EXISTS Follows (FROM Person TO Person);
```

Makes DDL scripts re-runnable, which is why the tutorial schema uses it throughout.

## 4. CREATE TABLE AS

Build a table from a query or a file in one statement.

From a query:

```cypher
CREATE NODE TABLE FromQuery AS
  MATCH (k:Package) WHERE k.stars > 20000
  RETURN k.name AS name, k.stars AS stars;

MATCH (f:FromQuery) RETURN f.name, f.stars ORDER BY f.stars DESC;
```
```
┌────────────┬─────────┐
│ f.name     │ f.stars │
├────────────┼─────────┤
│ ml-toolkit │ 31200   │
│ data-frame │ 24500   │
│ core-utils │ 21000   │
└────────────┴─────────┘
```

From a file — types are inferred:

```cypher
CREATE NODE TABLE Person AS LOAD FROM 'person.csv' RETURN *;
CREATE REL TABLE Knows (FROM Person TO Person) AS LOAD FROM 'knows.csv' RETURN *;
```

Convenient for exploration. For production loads prefer an explicit schema plus
`COPY FROM`, so types are yours rather than the inferencer's.

## 5. ALTER TABLE

```cypher
ALTER TABLE Demo ADD score INT64 DEFAULT 0;
ALTER TABLE Demo DROP score;
ALTER TABLE Demo RENAME title TO name;
ALTER TABLE Demo RENAME TO DemoRenamed;
COMMENT ON TABLE DemoRenamed IS 'a demo table';
```

All four verified. Adding a column with `DEFAULT` backfills existing rows.

> ### Bug: renaming a table with a SERIAL column breaks DROP
>
> Reproducible in 0.19.1:
>
> ```cypher
> CREATE NODE TABLE SerialB (id SERIAL PRIMARY KEY, v STRING);
> ALTER TABLE SerialB RENAME TO SerialC;
> DROP TABLE SerialC;
> -- Catalog exception: SerialC_id_serial does not exist in catalog.
> ```
>
> `SERIAL` is backed by a sequence named `<table>_<column>_serial`. `RENAME TO` renames
> the table but **not** the sequence, so `DROP` looks for a sequence that was never
> created. `CALL show_sequences()` shows the old name still there:
>
> ```
> ┌───────────────────┐
> │ name              │
> ├───────────────────┤
> │ SerialB_id_serial │
> └───────────────────┘
> ```
>
> The table is now undroppable under its new name. **Workaround:** rename it back, then
> drop it.
>
> ```cypher
> ALTER TABLE SerialC RENAME TO SerialB;
> DROP TABLE SerialB;   -- succeeds
> ```
>
> Control cases confirm the scope: a `SERIAL` table that is never renamed drops fine,
> and a renamed table *without* `SERIAL` drops fine. It is specifically the combination.

## 6. DROP TABLE

```cypher
DROP TABLE Demo;
DROP TABLE IF EXISTS Demo;
```

Dropping a node table that relationship tables still reference fails — drop the
relationship tables first.

## 7. Inspecting the schema

```cypher
CALL show_tables() RETURN *;
CALL table_info('Package') RETURN *;
CALL show_connection('ContributesTo') RETURN *;
CALL show_sequences() RETURN *;
```

`table_info` is the useful one — it shows types, defaults and which column is the key:

```
┌─────────────┬───────────┬────────┬────────────────────┬─────────────┐
│ property id │ name      │ type   │ default expression │ primary key │
├─────────────┼───────────┼────────┼────────────────────┼─────────────┤
│ 0           │ name      │ STRING │ NULL               │ True        │
│ 1           │ language  │ STRING │ NULL               │ False       │
│ 2           │ downloads │ INT64  │ 0                  │ False       │
│ 3           │ released  │ DATE   │ NULL               │ False       │
└─────────────┴───────────┴────────┴────────────────────┴─────────────┘
```

> `CALL … RETURN … WHERE …` is a parse error — Cypher wants `WHERE` before `RETURN`.
> To filter a `CALL`, pipe it through `WITH`:
> ```cypher
> CALL show_tables() WITH * WHERE name = 'Package' RETURN name, type;
> ```

## 8. Reserved keywords

Column names are parsed as keywords when they collide. Two real examples:

```cypher
CREATE REL TABLE DependsOn (FROM Package TO Package, optional BOOL);
-- Parser exception: mismatched input 'optional'

MATCH (p:Person) RETURN 'Person' AS table, count(*);
-- Parser exception: mismatched input 'table'
```

`optional`, `table`, `key`, `count`, `graph`, `load`, `start`, `to`, `from` and others
are reserved. The error lists every token the parser expected, which is long and
unhelpful — recognise the shape and rename the identifier. The tutorial schema uses
`is_optional` for exactly this reason.

## 9. Modelling notes

**Node table or property?** If you will ever match on it, traverse from it, or attach
data to it, make it a node table. `Company` is a node because people work at it;
`country` stays a string property on `Person` because nothing hangs off it.

**One relationship table or several?** One table per *meaning*. `Sponsors` covers
company→package and company→person because sponsorship means the same thing either way.
`ContributesTo` and `WorksAt` are separate because they do not.

**Multiplicity is free performance.** Declare `MANY_ONE`/`ONE_ONE` where true.

**Primary keys are your only uniqueness constraint.** There is no `UNIQUE` on other
columns. If a value must be unique, it must be the key.

## Exercises

1. Add a `License` node table and a `HasLicense` relationship from `Package`.
2. Give `Person` an `email` column that defaults to the empty string, then remove it.
3. Why does `Sponsors` need two `FROM`–`TO` pairs rather than two tables?
4. Model "a person starred a package on a date". Node table or relationship table?

<details>
<summary>Answers</summary>

1. `CREATE NODE TABLE License (id STRING PRIMARY KEY, name STRING);` then
   `CREATE REL TABLE HasLicense (FROM Package TO License, MANY_ONE);` — a package has
   one licence.
2. `ALTER TABLE Person ADD email STRING DEFAULT '';` then
   `ALTER TABLE Person DROP email;`
3. Because it is one relationship with one set of columns (`amount`, `year`) that
   happens to point at two kinds of thing. Two tables would duplicate the schema and
   force every query to union them.
4. A relationship table: `CREATE REL TABLE Starred (FROM Person TO Package, on DATE);`
   — but `on` is likely reserved, so call it `starred_on`.

</details>

**Next:** [03 — Data types](../03-data-types/)
