# 12 — Exporting graphs

Joern can write the CPG out for other tools — a graph database, a visualiser, or your
own pipeline.

---

## joern-export

```bash
docker compose exec joern joern-export /out/c.cpg.bin \
  --repr=ast --format=dot --out /out/dot
```
```
$ ls /out/dot
0-ast.dot   10-ast.dot   11-ast.dot   ...
```

One file per method — verified on the sample.

| Option | Values |
|---|---|
| `--repr` | `ast`, `cfg`, `cdg`, `ddg`, `pdg`, `cpg`, `all` |
| `--format` | `dot`, `graphml`, `graphson`, `neo4jcsv` |
| `--out` | Output directory |

Pick the representation that answers your question: `ast` for structure, `cfg` for
order, `ddg` for data dependence, `pdg` for both dependence kinds, `all` for everything.

## Visualising

DOT renders with Graphviz:

```bash
dot -Tpng out/dot/0-ast.dot -o method.png
```

For one method, this is the clearest way to see what the CPG actually contains — worth
doing once early, because it makes the node/edge model concrete.

From the shell, `.dot` gives you the DOT text directly:

```scala
cpg.method.name("greet").dotAst.l.head
cpg.method.name("greet").dotCfg.l.head
cpg.method.name("greet").dotPdg.l.head
```

## Neo4j

```bash
docker compose exec joern joern-export /out/c.cpg.bin \
  --format=neo4jcsv --out /out/neo4j
```

Produces CSV files for `neo4j-admin import`. Useful if you want Cypher over the CPG, or
to join it against other data — this repo's [Neo4j tutorial](../../Neo4j/) covers the
query side.

Bear in mind you lose Joern's steps (`reachableBy`, `controlledBy`) — those are Joern's
engine, not properties of the exported graph. Export when you want *storage and
sharing*; stay in Joern when you want *analysis*.

## GraphML and GraphSON

```bash
docker compose exec joern joern-export /out/c.cpg.bin --format=graphml --out /out/gml
```

GraphML is widely supported (Gephi, NetworkX, yEd); GraphSON suits TinkerPop tooling.

```python
import networkx as nx
g = nx.read_graphml("out/gml/export.graphml")
print(g.number_of_nodes(), g.number_of_edges())
```

## Exporting query results

Often you do not want the graph — you want findings:

```scala
cpg.call.name("strcpy|system")
   .map(c => Map(
      "rule" -> "dangerous-call",
      "file" -> c.location.filename,
      "line" -> c.lineNumber.getOrElse(0).toString,
      "code" -> c.code))
   .l
   .toJsonPretty
```

Write it to the shared folder:

```scala
import java.io.PrintWriter
val out = new PrintWriter("/out/findings.json")
out.write(cpg.call.name("strcpy|system").map(c =>
  s"""{"file":"${c.location.filename}","line":${c.lineNumber.getOrElse(0)}}""").l.mkString("[", ",", "]"))
out.close()
```

`/out` is mounted, so the file appears on your machine — this is how a scripted run
feeds CI.

## Choosing

| Goal | Use |
|---|---|
| See one method's graph | `--repr=ast --format=dot`, render with Graphviz |
| Query with Cypher | `--format=neo4jcsv` |
| Python graph analysis | `--format=graphml` + NetworkX |
| CI findings | Query in the shell, write JSON |
| Feed a model | [Slices](../11-slicing/), not the whole graph |

**Next:** [13 — Scripting](../13-scripting/)
