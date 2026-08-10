# 05 — Matching

Pattern matching is where a graph database earns its keep. LadybugDB's recursive
traversal is its strongest feature — this is what the columnar CSR storage was built
for.

---

## 1. Basic patterns

```cypher
MATCH (p:Person) RETURN p.name LIMIT 3;
MATCH (p:Person)-[:ContributesTo]->(k:Package) RETURN p.name, k.name LIMIT 5;
MATCH (p:Person)-[c:ContributesTo]->(k:Package) RETURN p.name, c.commits, k.name LIMIT 5;
```

Bind the relationship (`c`) only when you need its properties.

Direction matters:

```cypher
(a)-[:DependsOn]->(b)     -- a depends on b
(a)<-[:DependsOn]-(b)     -- b depends on a
(a)-[:DependsOn]-(b)      -- either direction
```

Undirected matching costs more; be directional when you can.

## 2. Filtering in the pattern

Inline property equality works:

```cypher
MATCH (p:Person {country: 'Ireland'}) RETURN p.name;
```

Anything more than equality goes in `WHERE`:

```cypher
MATCH (k:Package) WHERE k.stars > 20000 RETURN k.name, k.stars ORDER BY k.stars DESC;
```
```
┌────────────┬─────────┐
│ k.name     │ k.stars │
├────────────┼─────────┤
│ ml-toolkit │ 31200   │
│ data-frame │ 24500   │
│ core-utils │ 21000   │
└────────────┴─────────┘
```

> Unlike Neo4j you **cannot** put a `WHERE` inside a node or relationship pattern.
> Separate it into its own clause.

## 3. Multiple labels and any label

```cypher
MATCH (n) RETURN label(n) AS lbl, count(*) AS n ORDER BY lbl;
```
```
┌─────────┬───────┐
│ lbl     │ n     │
├─────────┼───────┤
│ Company │ 4     │
│ Package │ 12    │
│ Person  │ 10    │
└─────────┴───────┘
```

Note `label(n)`, singular — Neo4j's `labels(n)` does not exist. An unlabelled `(n)`
scans every node table, so use it for introspection, not in hot queries.

## 4. Variable-length paths

```cypher
MATCH (a:Package {name: 'web-framework'})-[:DependsOn*1..3]->(b:Package)
RETURN DISTINCT b.name ORDER BY b.name;
```
```
┌─────────────┐
│ b.name      │
├─────────────┤
│ core-utils  │
│ http-client │
│ json-parse  │
└─────────────┘
```

`*1..3` means one to three hops. Key differences from Neo4j:

- **An upper bound is required** (the default cap is 30). Unbounded `*` is not allowed —
  it protects you from accidentally walking an enormous graph.
- **Walk semantics, not trail semantics.** A walk may repeat an edge. Neo4j's
  `MATCH` does not repeat relationships within a single path. If you need that, filter
  with `is_trail()` or `is_acyclic()`.

```cypher
MATCH p = (a:Package)-[:DependsOn*1..4]->(b:Package)
WHERE is_trail(p)
RETURN count(*) AS trails;
```
```
┌────────┐
│ trails │
├────────┤
│ 24     │
└────────┘
```

> Careful with the alias: `RETURN count(*) AS acyclic` is a **parser error**, because
> `acyclic` is reserved. The function `is_acyclic(p)` is fine — it is the alias name
> that collides. Name it `n_acyclic` and it works. Same family of trap as
> [`optional` and `table`](../02-schema/#8-reserved-keywords).

## 5. Shortest paths

```cypher
MATCH p = (a:Package {name: 'web-framework'})-[:DependsOn* SHORTEST 1..5]->(b:Package {name: 'core-utils'})
RETURN length(p) AS hops;
```
```
┌───────┐
│ hops  │
├───────┤
│ 2     │
└───────┘
```

`SHORTEST` returns one shortest path. `ALL SHORTEST` returns every path of that minimum
length:

```cypher
MATCH p = (a:Package {name: 'web-framework'})-[:DependsOn* ALL SHORTEST 1..5]->(b:Package {name: 'core-utils'})
RETURN count(*) AS num_shortest;
```
```
┌──────────────┐
│ num_shortest │
├──────────────┤
│ 2            │
└──────────────┘
```

Two, because `web-framework` reaches `core-utils` in two hops both via `http-client`
and via `json-parse`.

The keyword sits **inside** the relationship pattern — `-[:R* SHORTEST 1..5]->` — not
as a function wrapping the match, which is the Neo4j habit to unlearn.

## 6. Working with paths

Bind the path with `p =`:

```cypher
MATCH p = (a:Package {name: 'viz-plot'})-[:DependsOn*1..3]->(b:Package {name: 'core-utils'})
RETURN list_transform(nodes(p), x -> x.name) AS chain, length(p) AS hops;
```
```
┌──────────────────────────────────┬───────┐
│ chain                            │ hops  │
├──────────────────────────────────┼───────┤
│ [viz-plot,data-frame,core-utils] │ 2     │
└──────────────────────────────────┴───────┘
```

| Function | Returns |
|---|---|
| `nodes(p)` | `NODE[]` along the path |
| `rels(p)` | `REL[]` along the path |
| `length(p)` | number of hops |
| `is_trail(p)` | no repeated edge |
| `is_acyclic(p)` | no repeated node |

> ### List comprehensions do not exist
> Neo4j's `[n IN nodes(p) | n.name]` fails with
> `Binder exception: Variable n is not in scope.`
>
> Use `list_transform` with a lambda:
> ```cypher
> list_transform(nodes(p), x -> x.name)
> ```
> Or, for the common "pull one property from every node" case, `properties`:
> ```cypher
> properties(nodes(p), 'name')
> ```
> Both return `[viz-plot,data-frame,core-utils]`.

## 7. Filtering inside the traversal

Predicates can be pushed into a variable-length pattern, which prunes as it walks
rather than after:

```cypher
MATCH (a:Package)-[e:DependsOn*1..3 (r, n | WHERE r.is_optional = false)]->(b:Package)
RETURN DISTINCT a.name, b.name LIMIT 5;
```

The `(r, n | WHERE …)` form names the relationship and node at each step. On large
graphs this is dramatically faster than filtering afterwards.

## 8. OPTIONAL MATCH

Left join: keep the row, leave the missing side `NULL`.

```cypher
MATCH (p:Person)
OPTIONAL MATCH (p)-[:WorksAt]->(c:Company)
RETURN p.name, c.name AS company ORDER BY p.name LIMIT 5;
```

Everyone appears, including the two people with no employer.

## 9. Multiple patterns

Comma-separated patterns are joined:

```cypher
MATCH (p:Person)-[:WorksAt]->(c:Company), (p)-[:ContributesTo]->(k:Package)
RETURN p.name, c.name, k.name LIMIT 5;
```

Repeating `p` across both patterns is the join.

## 10. Performance notes

- **Anchor the pattern.** Start from a primary key or a filtered set, not a full scan.
- **Bound your recursion tightly.** `*1..3` beats `*1..10`.
- **Push filters into the traversal** with the `(r, n | WHERE …)` form.
- **Return properties, not nodes.** `RETURN p.name` reads one column; `RETURN p` reads
  all of them.
- **Be directional.**

## Exercises

1. Every package that transitively depends on `core-utils`.
2. The dependency chain from `ml-toolkit` to `core-utils`, as a list of names.
3. People who contribute to a package someone at their own company also contributes to.
4. Packages nothing depends on.

<details>
<summary>Hints</summary>

1. `MATCH (a:Package)-[:DependsOn*1..5]->(b:Package {name:'core-utils'}) RETURN DISTINCT a.name;`
2. `MATCH p = (:Package {name:'ml-toolkit'})-[:DependsOn* SHORTEST 1..5]->(:Package {name:'core-utils'}) RETURN list_transform(nodes(p), x -> x.name);`
3. Join `WorksAt` and `ContributesTo` twice over the same company, and exclude
   `p1.name = p2.name` in `WHERE`.
4. `MATCH (k:Package) WHERE NOT EXISTS { MATCH ()-[:DependsOn]->(k) } RETURN k.name;`

</details>

**Next:** [06 — Query clauses](../06-clauses/)
