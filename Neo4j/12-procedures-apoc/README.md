# Procedures and APOC

The built-in `db.*` / `dbms.*` procedures, and the APOC library that fills the gaps Cypher
deliberately leaves.

## Prerequisites

`00-setup/SampleDataset.cypher` loaded, APOC installed (the tutorial container has it).
`ApocEssentials.cypher` creates `:Apoc*` nodes and deletes them at the end.

## Topics Covered

1. **Built-In Procedures** - schema inspection, server info, transactions, statistics
2. **APOC Essentials** - path expansion, refactoring, metadata, virtual graphs, triggers

## Files

- `BuiltInProcedures.cypher` - everything shipped with the database
- `ApocEssentials.cypher` - the APOC namespaces worth knowing

See also `../06-functions/UserDefinedFunctions.cypher` for writing your own, and
`../10-import-export/ApocImportExport.cypher` for `apoc.load.*` / `apoc.export.*` /
`apoc.periodic.*`.

## Key Concepts

### Procedures vs Functions

| | Function | Procedure |
| --- | --- | --- |
| Returns | one value | a stream of rows |
| Called with | any expression position | `CALL ... YIELD` |
| Discover with | `SHOW FUNCTIONS` | `SHOW PROCEDURES` |

`YIELD` names the columns you want. Without it, a `CALL` returns every column and must be the
last clause in the query.

### Procedure Modes

`READ`, `WRITE`, `SCHEMA`, `DBMS`. The mode decides which privileges a caller needs and whether
the procedure can run on a read replica. `SHOW PROCEDURES YIELD name, mode` tells you which is
which.

### Schema Inspection on an Unfamiliar Database

These four tell you what the data actually looks like, rather than what someone documented:

```cypher
CALL db.schema.visualization()            -- the label/type graph
CALL db.schema.nodeTypeProperties()       -- observed property types per label
CALL db.schema.relTypeProperties()        -- the same for relationships
CALL apoc.meta.schema()                   -- APOC's richer version, with counts
```

### Removed in Neo4j 5

| Old | New |
| --- | --- |
| `db.indexes()` | `SHOW INDEXES` |
| `db.constraints()` | `SHOW CONSTRAINTS` |
| `dbms.procedures()` | `SHOW PROCEDURES` |
| `dbms.functions()` | `SHOW FUNCTIONS` |
| `dbms.listTransactions()` | `SHOW TRANSACTIONS` |
| `dbms.killTransaction()` | `TERMINATE TRANSACTION` |
| `db.createIndex()` | `CREATE INDEX` |
| `id(n)` | `elementId(n)` |
| `exists(n.prop)` | `n.prop IS NOT NULL` |
| `USING PERIODIC COMMIT` | `CALL { } IN TRANSACTIONS` |

If a tutorial you find online uses the left column, it predates Neo4j 5 and its other advice may
be stale too.

### APOC Namespaces Worth Knowing

| Namespace | For |
| --- | --- |
| `apoc.path.*` | expansion with per-level and termination control |
| `apoc.refactor.*` | merge nodes, retype/invert/move relationships, rename |
| `apoc.meta.*` | inferred schema, statistics, runtime type checks |
| `apoc.create.v*` | virtual nodes and relationships (result-only) |
| `apoc.coll.*` / `apoc.text.*` / `apoc.map.*` | collection, string, map helpers |
| `apoc.load.*` / `apoc.export.*` | JSON, XML, CSV, GraphML, JDBC |
| `apoc.periodic.*` | batching and background jobs |
| `apoc.do.*` / `apoc.case` | conditional execution |
| `apoc.trigger.*` | transaction event handlers (**Enterprise**) |
| `apoc.util.*` | hashing, validation, sleep |

APOC **Core** is bundled and covers everything above. APOC **Extended** (ML, cloud storage, more
integrations) is a separate install.

### Path Expansion Filters

`relationshipFilter`:

| Syntax | Meaning |
| --- | --- |
| `ACTED_IN` | either direction |
| `ACTED_IN>` | outgoing only |
| `<ACTED_IN` | incoming only |
| `A>\|B>` | several types |
| `>` | any type, outgoing |

`labelFilter`:

| Syntax | Meaning |
| --- | --- |
| `+Label` | whitelist - only these may be traversed |
| `-Label` | blacklist |
| `>Label` | end node must have this label |
| `/Label` | terminate the branch here |

`uniqueness`: `NODE_GLOBAL` (each node once overall), `NODE_PATH` (simple paths),
`RELATIONSHIP_PATH` (Cypher's default), `NONE`.

### Choosing an APOC Path Procedure

| Need | Use |
| --- | --- |
| every route, with filters | `apoc.path.expandConfig` |
| the set of reachable nodes | `apoc.path.subgraphNodes` |
| a neighbourhood to draw | `apoc.path.subgraphAll` |
| one shortest path per node | `apoc.path.spanningTree` |

### Refactoring

Things plain Cypher cannot express:

```cypher
apoc.refactor.mergeNodes(nodes, {properties: 'combine', mergeRels: true})
apoc.refactor.setType(rel, 'NEW_TYPE')       -- types are immutable in Cypher
apoc.refactor.invert(rel)
apoc.refactor.from(rel, node) / .to(rel, node)
apoc.refactor.extractNode([rel], ['Label'], 'OUT_TYPE', 'IN_TYPE')
apoc.refactor.collapseNode([node], 'TYPE')
apoc.refactor.rename.label / .type / .nodeProperty
```

`mergeNodes` is the one you will want most - it relinks every relationship onto the survivor,
which is otherwise a fiddly hand-written query.

### Virtual Nodes and Relationships

`apoc.create.vNode` / `vRelationship` build graph elements that exist only in the result and are
never written. Ideal for returning an aggregated or derived view to a visualization tool -
"co-starred" edges computed on the fly, or a summary node per group.

### Security

Two settings gate everything:

```yaml
NEO4J_dbms_security_procedures_allowlist: "apoc.*,gds.*"      # what is callable
NEO4J_dbms_security_procedures_unrestricted: "apoc.*,gds.*"   # what bypasses the sandbox
```

`unrestricted` grants the database process's own privileges - filesystem, threads, network. In
production, list specific namespaces rather than `apoc.*`.

## Best Practices

1. Use `SHOW ...` commands, not the removed `db.indexes()`-style procedures
2. Start on an unfamiliar database with `apoc.meta.schema()` and `db.schema.visualization()`
3. Prefer plain Cypher when it expresses the query - APOC is for what Cypher cannot do
4. Use `apoc.path.subgraphNodes` over `expandConfig` when you only need the node set
5. Prefer a `CALL` subquery to `apoc.cypher.run` for static queries - it is planned once
6. Always check `failedOperations` from `apoc.periodic.iterate`; it does not throw
7. Use `apoc.refactor.mergeNodes` for deduplication rather than hand-written relinking
8. Return virtual nodes for derived views instead of writing summary nodes to the store
9. Keep `dbms.security.procedures.unrestricted` as narrow as the workload allows
10. Check `SHOW PROCEDURES` before assuming a procedure exists - editions differ

## Next

[`../13-graph-algorithms/`](../13-graph-algorithms/) - the Graph Data Science library.
