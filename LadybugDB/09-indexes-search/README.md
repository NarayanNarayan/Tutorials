# 09 — Indexes & search

LadybugDB has no user-defined B-tree indexes on ordinary properties — the primary key
is indexed, and that is it. What it does have are two *specialised* index types
delivered as extensions: **full-text search** and **vector search**.

`../00-setup/seed.sh` runs `INSTALL fts` and `INSTALL vector` for you, but it does
**not** create any indexes — that is what this section is for. Run the `CREATE_*_INDEX`
calls below before the queries that use them, and re-run them after
`./seed.sh --force`, which wipes the database and its indexes with it.

---

## 1. What indexes exist

| Index | Created by | Purpose |
|---|---|---|
| Primary key | automatic, per node table | Point lookups |
| Full-text | `CREATE_FTS_INDEX` | Keyword / relevance search |
| Vector | `CREATE_VECTOR_INDEX` | Nearest-neighbour on embeddings |

There is deliberately no `CREATE INDEX ON :Label(prop)`. With columnar storage, a
filtered scan over one column is fast enough that secondary indexes buy less than they
would in a row store.

If you find yourself wanting an index on a non-key column, ask whether that column
should be the primary key.

## 2. Full-text search

```cypher
LOAD fts;

CALL CREATE_FTS_INDEX('Package', 'pkg_fts', ['description', 'name']);
```

Arguments: table, index name, list of `STRING` columns.

Query it:

```cypher
LOAD fts;
CALL QUERY_FTS_INDEX('Package', 'pkg_fts', 'async http')
RETURN node.name AS pkg, score ORDER BY score DESC LIMIT 3;
```
```
┌───────────────┬──────────┐
│ pkg           │ score    │
│ STRING        │ DOUBLE   │
├───────────────┼──────────┤
│ http-client   │ 1.650290 │
│ web-framework │ 1.310191 │
└───────────────┴──────────┘
```

`http-client` — "Async HTTP client with connection pooling" — outranks
`web-framework` — "Ergonomic async web framework". Scoring is BM25, so rarer terms
weigh more and shorter documents score higher.

The result binds `node` (the whole matched node) and `score`. Join onward as usual:

```cypher
LOAD fts;
CALL QUERY_FTS_INDEX('Package', 'pkg_fts', 'data analysis')
WITH node AS k, score
MATCH (p:Person)-[:ContributesTo]->(k)
RETURN k.name, score, collect(p.name) AS contributors
ORDER BY score DESC LIMIT 3;
```

Manage indexes:

```cypher
CALL show_indexes() RETURN *;
CALL DROP_FTS_INDEX('Package', 'pkg_fts');
```

FTS indexes are **not** updated automatically as rows change — rebuild after a
substantial load.

## 3. Vector search

The column must be a **fixed-length array**, which is why the schema declares
`embedding FLOAT[4]`:

```cypher
CREATE NODE TABLE Package (
    …,
    embedding FLOAT[4]
);
```

Create the index:

```cypher
LOAD vector;
CALL CREATE_VECTOR_INDEX('Package', 'pkg_vec', 'embedding');
```

Query for nearest neighbours:

```cypher
LOAD vector;
CALL QUERY_VECTOR_INDEX('Package', 'pkg_vec',
                        CAST([0.20, 0.85, 0.45, 0.12] AS FLOAT[4]), 3)
RETURN node.name AS pkg, distance ORDER BY distance;
```
```
┌────────────┬──────────┐
│ pkg        │ distance │
│ STRING     │ DOUBLE   │
├────────────┼──────────┤
│ data-frame │ 0.001716 │
│ viz-plot   │ 0.004140 │
│ ml-toolkit │ 0.014228 │
└────────────┴──────────┘
```

The query vector sits near the data-science cluster, and the three nearest packages are
exactly `data-frame`, `viz-plot` and `ml-toolkit`. The embeddings in the tutorial are
hand-made four-dimensional stand-ins; real ones come from an embedding model and have
hundreds of dimensions.

Arguments: table, index name, query vector, `k`. Bindings are `node` and `distance`.

**The `CAST` is required.** A bare `[0.2, 0.85, …]` is a `DOUBLE[]` literal, not
`FLOAT[4]`, and the call will fail on type mismatch.

Exact distances without an index — fine for small tables:

```cypher
MATCH (a:Package {name: 'data-frame'}), (b:Package)
WHERE a.name <> b.name
RETURN b.name, array_cosine_similarity(a.embedding, b.embedding) AS sim
ORDER BY sim DESC LIMIT 3;
```

The index gives you approximate nearest neighbours in sublinear time; the function
gives you exact answers with a full scan.

## 4. Combining the two

Hybrid search — keyword filter, then vector rank — is just two calls and a `WITH`:

```cypher
LOAD fts; LOAD vector;
CALL QUERY_FTS_INDEX('Package', 'pkg_fts', 'data')
WITH node AS k, score AS text_score
WHERE text_score > 0.5
RETURN k.name, text_score,
       array_cosine_similarity(k.embedding,
         CAST([0.20,0.85,0.45,0.12] AS FLOAT[4])) AS vec_sim
ORDER BY vec_sim DESC;
```

This is the pattern behind graph-aware RAG: retrieve candidates by text or vector, then
*traverse* to pull in related context that a plain vector store could not reach.

## 5. The extension-loading trap

Once a table carries an FTS or vector index, **writes to that table require the
extension loaded in your session**:

```cypher
CREATE (:Package {name: 'x', …});
-- Binder exception: Trying to insert into an index on table Package but its
-- extension is not loaded.
```

The index was created in an earlier session, so this appears out of nowhere. Fix:

```cypher
LOAD fts;
LOAD vector;
```

Put `LOAD` at the top of any script that writes to an indexed table. `INSTALL` is
once per database; `LOAD` is once per session.

## 6. Choosing

| Need | Use |
|---|---|
| Exact lookup by identity | Primary key |
| "Find packages about async HTTP" | FTS |
| "Find packages similar to this one" | Vector |
| Small table, exact similarity | `array_cosine_similarity`, no index |
| Range filter on a number | Plain `WHERE` — the scan is columnar |

## Exercises

1. Build an FTS index over `Person.country` and find people in Africa.
2. Find the three packages most similar to `web-framework` by embedding.
3. Why must `embedding` be `FLOAT[4]` and not `FLOAT[]`?
4. You add 10,000 packages. What must you do to the indexes?

<details>
<summary>Answers</summary>

1. `CALL CREATE_FTS_INDEX('Person', 'person_fts', ['country']);` then
   `CALL QUERY_FTS_INDEX('Person', 'person_fts', 'Africa') RETURN node.name, score;`
2. Fetch its embedding first with `MATCH`, then compare with
   `array_cosine_similarity` — or pass the literal vector to `QUERY_VECTOR_INDEX`.
3. Vector indexes need a fixed, known dimensionality to build their structure. A
   variable-length list has none.
4. Rebuild them — `DROP_FTS_INDEX` / `CREATE_FTS_INDEX`. And `LOAD` the extensions
   before the bulk write, or it will fail.

</details>

**Next:** [10 — Graph algorithms](../10-graph-algorithms/)
