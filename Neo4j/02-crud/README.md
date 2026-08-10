# CRUD - Writing to the Graph

Creating, updating, and deleting nodes and relationships. The chapter that decides whether your
data ends up clean or full of duplicates.

## Prerequisites

The container is running. These files create nodes under a `:Demo` label and delete them at the
end, so the sample graph from `00-setup` is never modified.

## Topics Covered

1. **CREATE** - unconditional insertion, bulk creation, the unmatched-endpoint trap
2. **MERGE** - match-or-create, `ON CREATE` / `ON MATCH`, and why it duplicates data
3. **SET and REMOVE** - properties, labels, `=` vs `+=`, conditional updates
4. **DELETE** - relationships, nodes, `DETACH DELETE`, cascades, batched deletion
5. **FOREACH** - the write-only loop, and the CASE idiom for conditional writes

## Files

- `Create.cypher` - CREATE for nodes, relationships, chains, and bulk loads
- `Merge.cypher` - MERGE semantics, the duplicate-node trap, idempotent load patterns
- `SetAndRemove.cypher` - property and label updates, map merge vs replace
- `Delete.cypher` - DELETE vs DETACH DELETE, cascades, batching, orphan cleanup
- `Foreach.cypher` - FOREACH vs UNWIND, nesting, conditional writes

## Key Concepts

### CREATE vs MERGE

| | CREATE | MERGE |
| --- | --- | --- |
| Existing data | ignored | matched if the pattern exists |
| Re-running | duplicates | idempotent (if used correctly) |
| Speed | fastest | needs an index lookup first |
| Needs an index | no | yes, at any real scale |
| Use for | initial bulk load | incremental / re-runnable loads |

### The MERGE Rule

> MERGE matches the **entire** pattern. If any part of it is missing, it creates the **whole**
> pattern.

This is why the following is almost always wrong:

```cypher
-- WRONG: creates two new Person nodes if the KNOWS relationship is absent,
-- even when both people already exist.
MERGE (a:Person {name: 'Ada'})-[:KNOWS]->(b:Person {name: 'Alan'})
```

And this is right:

```cypher
-- CORRECT: merge each node on its business key, then merge the relationship.
MERGE (a:Person {name: 'Ada'})
MERGE (b:Person {name: 'Alan'})
MERGE (a)-[r:KNOWS]->(b)
  ON CREATE SET r.since = date()
```

Second rule: **merge on the business key only**. Every property inside the `MERGE` pattern is
part of what must match, so `MERGE (p:Person {name: 'Ada', born: 1815})` will not find a node
created as `{name: 'Ada'}` - it will create a second one. Put the key in the pattern and
everything else in `ON CREATE SET` / `ON MATCH SET`.

### SET: `=` vs `+=`

```cypher
SET n  = {a: 1}    // REPLACES the whole property map - everything else is deleted
SET n += {a: 1}    // MERGES - keys not mentioned survive
SET n.a = 1        // one property
SET n.a = null     // removes the property, same as REMOVE n.a
```

Reaching for `=` when you meant `+=` is a quiet way to lose data.

### DELETE vs DETACH DELETE

Neo4j never allows a dangling relationship, so deleting a node that still has relationships is an
error:

```cypher
MATCH (n:Person {name: 'Ada'}) DELETE n;         // fails if Ada has relationships
MATCH (n:Person {name: 'Ada'}) DETACH DELETE n;  // deletes the relationships, then the node
```

`DETACH DELETE` only detaches the node you named - neighbours survive.

### Conditional Writes

Cypher has no `IF`. Three options, in order of preference:

1. **Filter with `WHERE`** before the write - the row never reaches the write clause
2. **`CASE` in the value** - `SET n.tier = CASE WHEN n.score > 9 THEN 'gold' ELSE 'silver' END`
3. **`FOREACH` over a conditional list** - the only way to conditionally `CREATE`/`MERGE`/`DELETE`:

```cypher
FOREACH (_ IN CASE WHEN n.level >= 5 THEN [1] ELSE [] END |
  MERGE (n)-[:IN_GROUP]->(:Group {name: 'Executives'})
)
```

### FOREACH vs UNWIND

| | FOREACH | UNWIND |
| --- | --- | --- |
| Produces rows | no | yes |
| Allowed inside | CREATE, MERGE, SET, REMOVE, DELETE, FOREACH | anything |
| Can MATCH | no | yes |
| Can RETURN | no | yes |

If the loop body needs to read anything, use `UNWIND`.

### Query Statistics

Writes report what changed even without a `RETURN`: nodes created, relationships created,
properties set, labels added, nodes deleted. In `cypher-shell` use `--format verbose` to see the
summary; drivers expose it as the result's counters.

## Best Practices

1. `MERGE` on the business key alone; put everything else in `ON CREATE SET` / `ON MATCH SET`
2. Never `MERGE` a multi-node pattern in one clause - merge the nodes, then the relationship
3. Create a uniqueness constraint on every merge key *before* loading, not after
4. Use `MATCH` rather than `MERGE` for endpoints that must already exist - it fails loudly on typos
5. Prefer `SET n += {...}` unless you genuinely intend to wipe the property map
6. Batch large writes with `CALL { ... } IN TRANSACTIONS OF n ROWS` (chapter 11)
7. Use `UNWIND $rows AS row` with a parameter list instead of one statement per record
8. Capture any property you need to report on *before* deleting the node
9. Use `OPTIONAL MATCH` in cascade deletes so parents with no children are still removed
10. Remember `DETACH DELETE` on a huge label will exhaust the heap - batch it

## Next

[`../03-matching/`](../03-matching/) - pattern matching, optional matches, and path traversal.
