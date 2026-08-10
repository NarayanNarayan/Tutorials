# Performance

Reading query plans, the rewrites that reliably help, and the small number of cases where you
should override the planner.

## Prerequisites

`00-setup/SampleDataset.cypher` loaded. All files are read-only and drop any index they create.

The sample graph is 85 nodes, so absolute timings here are meaningless. What transfers is the
**shape** of the plans and the **ratio** of db hits between two ways of asking the same question.

## Topics Covered

1. **EXPLAIN and PROFILE** - reading a plan, the operators that matter, db hits
2. **Query Optimization** - twelve before/after rewrites
3. **Planner and Hints** - how planning works, runtimes, hints, eagerness, monitoring

## Files

- `ExplainAndProfile.cypher` - plan anatomy and a workflow for a slow query
- `QueryOptimization.cypher` - paired slow/fast versions you can profile side by side
- `PlannerAndHints.cypher` - the cost model, `USING` hints, runtimes, memory, monitoring

## Key Concepts

### EXPLAIN vs PROFILE

| | EXPLAIN | PROFILE |
| --- | --- | --- |
| Runs the query | no | **yes** - writes really write |
| Row counts | estimated | estimated **and** actual |
| db hits | no | yes |
| Use for | sanity-checking a plan | finding where the time went |

Plans read **bottom-up**: the deepest operator runs first.

### The Two Numbers

1. **db hits** - storage accesses. This is the work. Optimizing means reducing it.
2. **estimated vs actual rows** - a divergence of orders of magnitude means the planner chose its
   plan from bad statistics. Run `CALL db.resampleOutdatedIndexes()` and re-profile.

### Starting-Point Operators, Best to Worst

| Operator | Meaning |
| --- | --- |
| `NodeIndexSeek` | direct index lookup - what you want |
| `NodeIndexSeekByRange` | index range scan - nearly as good |
| `NodeUniqueIndexSeek` | seek via a uniqueness constraint's index |
| `NodeIndexScan` | reads the whole index - narrower than the store, still a scan |
| `NodeByLabelScan` | every node of the label - fine when small, fatal when large |
| `AllNodesScan` | **every node in the database** - almost always a bug |

### Other Operators Worth Recognizing

| Operator | Watch for |
| --- | --- |
| `Expand(All)` | the cheap core operation; fine |
| `Expand(Into)` | both ends bound - checks rather than expands |
| `VarLengthExpand(All)` | row count grows exponentially with depth |
| `CartesianProduct` | two patterns with no shared variable - usually a bug |
| `NodeHashJoin` | joins two sides; often a hint that a better anchor exists |
| `Filter` high in the plan | rows produced then discarded - filter earlier |
| `Sort` | full sort; add a `LIMIT` to get the cheaper `Top` |
| `Eager` | buffers an entire intermediate result - the usual OOM cause |

### The Optimization Workflow

1. `PROFILE` the query
2. Find the operator with the most db hits
3. `AllNodesScan` / `NodeByLabelScan` on a big label → add a label or an index
4. `VarLengthExpand` → reduce the depth bound, or prune inside a quantified path pattern
5. `Filter` high in the plan discarding most rows → move the predicate earlier or index it
6. Estimated ≠ actual by orders of magnitude → `CALL db.resampleOutdatedIndexes()`
7. `Sort` dominating → add a `LIMIT`, or index the sort key
8. Re-profile, compare total db hits, repeat

### The Rewrites That Reliably Help

| Instead of | Do |
| --- | --- |
| `MATCH (n) WHERE n.x = $v` | `MATCH (n:Label {x: $v})` with an index |
| `WHERE toLower(n.name) = $v` | store a normalized copy and index it, or use full text |
| expand → filter | filter → expand |
| `LIMIT` at the end | `LIMIT` in a `WITH`, before the expansion |
| `COUNT { ... } > 0` | `EXISTS { ... }` |
| `OPTIONAL MATCH` + `count = 0` | `NOT EXISTS { ... }` |
| two expansions then `count(DISTINCT)` | `COUNT { }` per pattern, or comprehensions |
| `-[:REL*]->` | a bounded `-[:REL*1..3]->` |
| post-filtered variable-length | a quantified path pattern with an inline `WHERE` |
| `RETURN n` | `RETURN n.a, n.b` |
| string-concatenated literals | parameters (`$name`) |

### Hints Are a Last Resort

```cypher
USING INDEX m:Movie(released)
USING INDEX SEEK m:Movie(released)
USING SCAN m:Movie
USING JOIN ON m
```

A hint removes the planner's freedom to adapt as data changes, so it can only get worse over
time. Use one only after `PROFILE` has proved the planner is wrong, and revisit after upgrades.
A hint the planner cannot honour is an **error**, not a warning - which makes hints a useful
canary for a dropped index in a test suite.

### Runtimes

`pipelined` (default, fastest), `slotted` (fallback), `parallel` (read-only analytics, 5.13+),
`interpreted` (legacy). Do not pin a runtime in application code - you would keep the old
behaviour after an upgrade improves the default.

### Memory

| Pool | Holds | Symptom when too small |
| --- | --- | --- |
| Page cache | graph data read from disk | high disk I/O, slow traversals |
| Heap | query state: sorts, aggregation, transaction changes | OutOfMemory on large writes |

A write that runs out of heap needs a **smaller batch**, not a bigger heap. See chapter 11.

```bash
docker exec -it neo4j-tutorial neo4j-admin server memory-recommendation --memory=8g
```

### Monitoring

```cypher
SHOW TRANSACTIONS YIELD transactionId, currentQuery, elapsedTime, status;
TERMINATE TRANSACTION 'neo4j-transaction-123';
CALL db.clearQueryCaches();
```

Enable slow-query logging in `docker-compose.yml`:

```yaml
NEO4J_db_logs_query_enabled: "INFO"
NEO4J_db_logs_query_threshold: "1s"
```

Then `docker exec neo4j-tutorial tail -f /logs/query.log`.

## Best Practices

1. `PROFILE` before optimizing; never guess which operator is expensive
2. Anchor every query on a label plus an indexed property
3. Never wrap an indexed property in a function inside `WHERE`
4. Push `LIMIT` as early into the pipeline as correctness allows
5. Bound every variable-length pattern; prefer inline pruning in a QPP
6. Use parameters everywhere - plan cache reuse and injection safety
7. Prefer `EXISTS { }` to counting when the question is yes/no
8. Return properties rather than whole nodes over the wire
9. Watch for `Eager` in write plans - batch instead of enlarging the heap
10. Fix the model before micro-optimizing the query; supernodes and missing relationships cost
    more than any rewrite

## Next

[`../10-import-export/`](../10-import-export/) - getting data in and out.
