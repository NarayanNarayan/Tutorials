# 15 — Performance

LadybugDB is built for analytical graph workloads. Most tuning is about letting the
columnar, vectorised engine do what it is good at, and not accidentally forcing it into
a row-at-a-time pattern.

---

## 1. Where the speed comes from

| Design choice | Consequence for you |
|---|---|
| Columnar storage | Reading two properties costs two columns, not whole rows. |
| CSR adjacency indices | Traversal is a sequential scan, not a pointer chase. |
| Vectorised execution | Work happens in batches; per-row overhead is amortised. |
| Factorised intermediates | Many-to-many joins stay compressed instead of exploding. |
| Multi-core | One query uses many threads without you asking. |

The corollary: **return fewer columns, bound your traversals, and batch your writes.**

## 2. EXPLAIN and PROFILE

```cypher
EXPLAIN MATCH (p:Person)-[:ContributesTo]->(k:Package) RETURN p.name, k.name;
```

shows the plan. `PROFILE` runs it and annotates each operator with actual row counts —
which is what you want when a query is slow:

```cypher
PROFILE MATCH (p:Person)-[c:ContributesTo]->(k:Package)
WHERE c.commits > 1000
RETURN p.name, k.name;
```

Read it bottom-up. Look for an operator whose output row count is far larger than the
final result: that is where the work is being wasted.

## 3. Query patterns

**Return properties, not nodes.**

```cypher
MATCH (k:Package) RETURN k;              -- reads every column
MATCH (k:Package) RETURN k.name;         -- reads one
```

`RETURN k` materialises the whole node including the `FLOAT[4]` embedding.

**Anchor on the primary key.** It is the only indexed column:

```cypher
MATCH (k:Package {name: 'core-utils'})-[:DependsOn]->(d) RETURN d.name;
```

**Bound recursion tightly.** `*1..3` beats `*1..10`; unbounded is not permitted at all
(default cap 30).

**Push predicates into the traversal** so pruning happens during the walk:

```cypher
MATCH (a:Package)-[e:DependsOn*1..3 (r, n | WHERE r.is_optional = false)]->(b:Package)
RETURN DISTINCT a.name, b.name;
```

**Be directional.** `-[:R]->` beats `-[:R]-`.

**Filter early.** Cut the set before the expensive join, not after.

**Use `EXISTS` for existence.** It stops at the first match; `COUNT { }` does not.

## 4. Write performance

Ranked, fastest first:

1. **`COPY FROM` a file** — bypasses per-statement machinery.
2. **One transaction around many statements.**
3. **`UNWIND $rows AS row CREATE (…)`** from client code — one statement, many rows.
4. **Individual auto-commit `CREATE`s** — slowest by a wide margin.

```cypher
BEGIN TRANSACTION;
-- … many writes …
COMMIT;
```

Load node tables before relationship tables.

## 5. Memory

The buffer pool is the main lever, defaulting to about 80% of available memory.

```bash
./lbug.sh -d 4096            # 4 GB buffer pool
```

```python
db = ladybug.Database("/data/tutorial.lbdb", buffer_pool_size=4 * 1024**3)
```

Explorer reads `LBUG_BUFFER_POOL_SIZE` in bytes.

If the working set fits in the buffer pool, queries run at memory speed. If it does not,
you are reading from disk — so give Docker Desktop enough memory (the 2 GB default on
Windows and macOS is the usual culprit behind "LadybugDB is slow").

## 6. Storage

```cypher
CALL disk_info() RETURN *;
CALL file_info() RETURN *;
CALL fsm_info() RETURN *;
CHECKPOINT;
```

`CHECKPOINT` folds the WAL into the main files. Deleting data does not immediately
shrink the files; space is reused.

## 7. Measuring

The shell prints compile and execution time unless you pass `-s`:

```
Time: 10.12ms (compiling), 1.93ms (executing)
```

A large compile time relative to execution means you are paying to plan a query you run
often — use prepared statements from client code.

From Python:

```python
r = conn.execute("MATCH (k:Package) RETURN count(*)")
print(r.get_compiling_time(), r.get_execution_time())
```

## 8. A checklist

Slow reads:

1. `PROFILE` it. Which operator emits far too many rows?
2. Returning whole nodes instead of properties?
3. Is the traversal bounded, and directional?
4. Can the filter move into the traversal?
5. Is the buffer pool big enough for the working set?
6. Is Docker capped at 2 GB?

Slow writes:

1. Auto-commit per statement? Wrap in a transaction.
2. Could this be `COPY FROM` instead?
3. Loading edges before nodes?
4. Is an FTS or vector index being maintained on every insert? Bulk load, then rebuild.

Unexpected results rather than slowness:

1. Walk semantics — is a repeated edge inflating counts? Try `is_trail()`.
2. `count_if` used as an aggregate?

**Next:** [16 — Reference](../16-reference/)
