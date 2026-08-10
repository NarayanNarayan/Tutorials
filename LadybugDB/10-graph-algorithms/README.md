# 10 — Graph algorithms

The `algo` extension provides the classic graph algorithms: PageRank, Louvain, connected
components, K-core and shortest paths. This is where the columnar engine pays off — the
algorithms run over the CSR adjacency structure directly.

```cypher
LOAD algo;
```

(`../00-setup/seed.sh` has already run `INSTALL algo`.)

---

## 1. Projected graphs

Algorithms run over a **projected graph** — a named subset of node and relationship
tables — not the whole database. Project once, then run as many algorithms as you like:

```cypher
CALL project_graph('DepGraph', ['Package'], ['DependsOn']);
```

Arguments: name, list of node tables, list of relationship tables.

```cypher
CALL show_projected_graphs() RETURN *;
CALL drop_projected_graph('DepGraph');
```

Projections live for the session. Re-create them after reconnecting.

A projection over several tables:

```cypher
CALL project_graph('People', ['Person', 'Package'], ['ContributesTo']);
```

## 2. PageRank

Importance by incoming links — here, the most depended-upon package.

```cypher
LOAD algo;
CALL project_graph('DepGraph', ['Package'], ['DependsOn']);
CALL page_rank('DepGraph') RETURN node.name AS pkg, rank ORDER BY rank DESC LIMIT 5;
```
```
┌───────────────┬──────────┐
│ pkg           │ rank     │
│ STRING        │ DOUBLE   │
├───────────────┼──────────┤
│ core-utils    │ 0.121984 │
│ json-parse    │ 0.029898 │
│ http-client   │ 0.028438 │
│ data-frame    │ 0.028438 │
│ web-framework │ 0.012500 │
└───────────────┴──────────┘
```

`core-utils` scores four times its nearest rival — correct, since almost everything
reaches it. This is the "which library would break the ecosystem" question.

Tunable parameters (damping factor, tolerance, max iterations) can be passed as extra
arguments; the defaults are the usual 0.85 / 1e-6.

## 3. Community detection — Louvain

```cypher
CALL louvain('DepGraph') RETURN louvain_id, count(*) AS n ORDER BY n DESC;
```
```
┌────────────┬───────┐
│ louvain_id │ n     │
├────────────┼───────┤
│ 0          │ 5     │
│ 1          │ 4     │
│ 2          │ 3     │
└────────────┴───────┘
```

Three communities. To see who is in each:

```cypher
CALL louvain('DepGraph') RETURN louvain_id, collect(node.name) AS members ORDER BY louvain_id;
```

Louvain maximises modularity — dense within groups, sparse between them. It is
non-deterministic in general, so ids and membership can shift between runs.

## 4. Connected components

**Weakly connected** — ignore direction:

```cypher
CALL weakly_connected_components('DepGraph')
RETURN group_id, count(*) AS n ORDER BY n DESC;
```
```
┌──────────┬───────┐
│ group_id │ n     │
├──────────┼───────┤
│ 0        │ 12    │
└──────────┴───────┘
```

One component of 12 — every package is reachable from every other if you ignore
direction. A second component would mean an isolated island, which is usually a data
quality signal.

**Strongly connected** — respect direction:

```cypher
CALL strongly_connected_components('DepGraph')
RETURN group_id, count(*) AS n ORDER BY n DESC LIMIT 3;
```

For a dependency DAG every SCC has size 1. An SCC larger than one **is a circular
dependency** — a genuinely useful check:

```cypher
CALL strongly_connected_components('DepGraph')
WITH group_id, collect(node.name) AS members
WHERE size(members) > 1
RETURN members;
```

Empty here, as it should be.

## 5. K-core decomposition

The k-core is the maximal subgraph where every node has degree at least k. It finds the
dense core of a network.

```cypher
CALL k_core_decomposition('DepGraph')
RETURN node.name AS pkg, k_degree ORDER BY k_degree DESC LIMIT 3;
```
```
┌─────────────┬──────────┐
│ pkg         │ k_degree │
├─────────────┼──────────┤
│ core-utils  │ 2        │
│ json-parse  │ 2        │
│ http-client │ 2        │
└─────────────┴──────────┘
```

## 6. Shortest paths

The `algo` extension has path procedures for whole-graph work, but for point-to-point
queries plain Cypher is usually clearer — see
[05-matching](../05-matching/#5-shortest-paths):

```cypher
MATCH p = (a:Package {name:'web-framework'})-[:DependsOn* SHORTEST 1..5]->(b:Package {name:'core-utils'})
RETURN length(p) AS hops;
```

Use the extension's single-source / all-pairs procedures when you need distances from
one node to *everything*, rather than between a specific pair.

## 7. Feeding results back

Algorithm output is just a result set, so persist it like any other:

```cypher
LOAD algo;
CALL project_graph('DepGraph', ['Package'], ['DependsOn']);

ALTER TABLE Package ADD pagerank DOUBLE DEFAULT 0.0;

CALL page_rank('DepGraph')
WITH node.name AS pkg, rank
MATCH (k:Package {name: pkg})
SET k.pagerank = rank;

MATCH (k:Package) RETURN k.name, k.pagerank ORDER BY k.pagerank DESC LIMIT 3;
```

Now rank is a column you can filter and sort on without re-running the algorithm.

## 8. The algorithm catalogue

| Procedure | Answers |
|---|---|
| `page_rank` | Which nodes are important? |
| `louvain` | What communities exist? |
| `weakly_connected_components` | Which parts are disconnected? |
| `strongly_connected_components` | Are there cycles? |
| `k_core_decomposition` | Where is the dense core? |
| shortest-path procedures | How far apart is everything? |

`CALL show_functions()` after `LOAD algo` lists them with their signatures.

## 9. Notes

- **Project the smallest graph that answers the question.** A projection over
  `['Package'], ['DependsOn']` is far cheaper than one including people and companies.
- **Projections are per session.** Scripts must re-project.
- **Direction matters** — WCC vs SCC give very different answers on a DAG.
- **Louvain is non-deterministic.** Do not assert exact community ids in tests.
- **Persist results** you will query repeatedly.

## Exercises

1. PageRank over the contributor graph — who is most central?
2. Detect circular dependencies. Then create one and confirm it shows up.
3. Store Louvain community ids on `Package`.
4. Why is WCC one group here while Louvain finds three?

<details>
<summary>Answers</summary>

1. `CALL project_graph('Contrib', ['Person','Package'], ['ContributesTo']);` then
   `CALL page_rank('Contrib') RETURN node, rank ORDER BY rank DESC;`
2. SCC with `size(members) > 1`. Create one with
   `MATCH (a:Package {name:'core-utils'}), (b:Package {name:'json-parse'}) CREATE (a)-[:DependsOn {version:'x'}]->(b);`
   then re-project and re-run — remember to drop the edge afterwards.
3. `ALTER TABLE Package ADD community INT64 DEFAULT -1;` then `CALL louvain(...) WITH … MATCH … SET k.community = louvain_id;`
4. WCC asks "is there any path at all, ignoring direction" — everything hangs off
   `core-utils`, so yes. Louvain asks "where is the linking *denser* than average",
   which splits the ecosystem into the systems, data-science and tooling clusters.

</details>

**Next:** [11 — Import & export](../11-import-export/)
