# 04 — Creating data

`CREATE`, `MERGE`, `SET`, `DELETE`, and the bulk loader `COPY`. If you know Neo4j this
is familiar, with a handful of sharp edges noted as they come up.

---

## 1. CREATE

```cypher
CREATE (:Person {name: 'Kim Alvarez', country: 'Chile', joined: date('2024-02-01'),
                 karma: 50, languages: ['Rust']});
```

Every property must exist in the schema. Anything omitted takes its `DEFAULT`, or
`NULL` if there is none. The primary key is required.

**Always give the label.** LadybugDB will try to infer it if you omit it, but with a
strict schema there is no reason to make it guess.

Relationships need both endpoints bound first:

```cypher
MATCH (p:Person {name: 'Kim Alvarez'}), (k:Package {name: 'cli-kit'})
CREATE (p)-[:ContributesTo {commits: 12, since: date('2024-03-01')}]->(k);
```

This is the pattern the tutorial dataset uses throughout: `MATCH` the two nodes, then
`CREATE` the edge between them.

Creating a duplicate primary key is an error:

```
Runtime exception: Found duplicated primary key value Kim Alvarez, which violates the
uniqueness constraint of the primary key column.
```

## 2. MERGE

`MERGE` is match-or-create:

```cypher
MERGE (p:Person {name: 'Kim Alvarez'})
ON CREATE SET p.karma = 0
ON MATCH  SET p.karma = p.karma + 1;
```

Merge on the **primary key** and nothing else. Merging on a non-key property means a
full scan, and — because there is no uniqueness constraint on non-key columns — it can
match several rows.

For relationships:

```cypher
MATCH (p:Person {name: 'Kim Alvarez'}), (k:Package {name: 'cli-kit'})
MERGE (p)-[r:ContributesTo]->(k)
ON CREATE SET r.commits = 1, r.since = current_date();
```

## 3. SET

```cypher
MATCH (p:Person {name: 'Kim Alvarez'}) SET p.karma = 100;
MATCH (p:Person {name: 'Kim Alvarez'}) SET p.karma = p.karma + 10;
```

Two restrictions that differ from Neo4j:

- **`SET n.prop = expression` only.** Map-style updates (`SET n += {…}`) are not
  supported; set each property.
- **There is no `REMOVE`.** To clear a property, assign `NULL`:

```cypher
MATCH (p:Person {name: 'Kim Alvarez'}) SET p.country = NULL;
```

You cannot change a node's label — labels are tables here. Move the row instead.

## 4. DELETE

```cypher
MATCH (p:Person {name: 'Kim Alvarez'})-[r:ContributesTo]->() DELETE r;
MATCH (p:Person {name: 'Kim Alvarez'}) DELETE p;
```

**Delete relationships before nodes.** A node still attached to edges cannot be
deleted:

```
Runtime exception: Node(nodeOffset: 10) has connected edges in table ContributesTo
in the fwd direction, which cannot be deleted. Please delete the edges first or try
DETACH DELETE.
```

The message names the offending relationship table and direction, which is handy when
you are not sure what is still attached.

`DETACH DELETE` does the same in one step:

```cypher
MATCH (p:Person {name: 'Kim Alvarez'}) DETACH DELETE p;
```

To empty a table without dropping it:

```cypher
MATCH (p:Person) DETACH DELETE p;
```

## 5. COPY — the bulk loader

`CREATE` is for handfuls of rows. For real volume use `COPY`, which bypasses the
per-statement machinery.

From a file:

```cypher
COPY Package FROM '/data/packages.csv';
COPY Package FROM '/data/packages.parquet';
COPY ContributesTo FROM '/data/contribs.csv';
```

From a query — including one that reads an external database:

```cypher
COPY Rating FROM (LOAD FROM ext.ratings RETURN pkg, score);
```

`COPY` reports what it did, including primary-key collisions it skipped:

```
┌──────────────────────────────┬────────────────────────────┬───────────────────────┐
│ result                       │ skipped_duplicate_pk_count │ skipped_duplicate_pks │
├──────────────────────────────┼────────────────────────────┼───────────────────────┤
│ 2 tuples have been copied... │ 0                          │ []                    │
└──────────────────────────────┴────────────────────────────┴───────────────────────┘
```

That `skipped_duplicate_pks` column is worth reading — `COPY` **skips** duplicate keys
rather than failing, so a silent partial load is possible if you do not look.

Relationship files reference the primary keys of the endpoints:

```csv
from,to,commits,since
Ada Reyes,core-utils,4210,2014-01-15
```

Full detail in [11-import-export](../11-import-export/).

## 6. Ordering for bulk loads

Load in dependency order:

1. Create the schema.
2. `COPY` every node table.
3. `COPY` every relationship table.

Relationships need their endpoints to exist. Loading edges first fails.

## 7. Practical notes

**Batch your writes.** Each statement is its own transaction unless you open one
explicitly. Thousands of single-row `CREATE`s are slow; wrap them in a transaction or
use `COPY`.

```cypher
BEGIN TRANSACTION;
CREATE (:Person {name: 'A'});
CREATE (:Person {name: 'B'});
COMMIT;
```

**Parameterise from client code** rather than building query strings — see
[14-clients](../14-clients/).

**Indexes make writes fail if the extension is not loaded.** Once a table carries an
FTS or vector index, inserting into it requires that extension loaded in the session:

```
Binder exception: Trying to insert into an index on table Package but its extension
is not loaded.
```

`LOAD fts;` / `LOAD vector;` first. This catches people out because the index was
created in a *previous* session.

## Exercises

1. Add yourself as a `Person` and a contribution to `cli-kit`.
2. Increment everyone's karma by 10 in one statement.
3. Delete the person you added, edges and all, in one statement.
4. Why does `SET p += {karma: 5}` fail?

<details>
<summary>Answers</summary>

1. `CREATE (:Person {name: 'You', country: '…', joined: current_date(), karma: 0, languages: ['…']});`
   then `MATCH (p:Person {name:'You'}), (k:Package {name:'cli-kit'}) CREATE (p)-[:ContributesTo {commits: 1, since: current_date()}]->(k);`
2. `MATCH (p:Person) SET p.karma = p.karma + 10;`
3. `MATCH (p:Person {name: 'You'}) DETACH DELETE p;`
4. Map-style updates are not supported. Assign each property with
   `SET p.karma = 5`.

</details>

**Next:** [05 — Matching](../05-matching/)
