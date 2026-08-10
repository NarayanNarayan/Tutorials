# 03 — The interactive shell

Joern's shell is a Scala REPL with the CPG bound to `cpg`. That has two consequences:
everything is Scala, and **traversals are lazy**.

---

## Starting

```bash
./joern.sh                       # empty shell
./joern.sh /out/c.cpg.bin        # open a CPG directly
./joern.sh --script /scripts/x.sc
```

## Forcing results

A traversal does nothing until you consume it. The shell prints a lazy traversal as an
opaque object, which looks like a broken query:

```scala
cpg.method.name
// res: Iterator[String] = <iterator>
```

Add an execution directive:

| Directive | Effect |
|---|---|
| `.l` / `.toList` | Materialise as a list — the one you will use constantly |
| `.p` | Pretty-print (tables for flows) |
| `.size` | Count without materialising |
| `.head` / `.headOption` | First result |
| `.toJson` / `.toJsonPretty` | JSON |
| `.browse` | Pager for long output |
| `.dump` | Print the source of matched nodes |

```scala
cpg.method.name.l
cpg.method.size
cpg.call.name("strcpy").dump
```

**Forgetting `.l` is the single most common beginner confusion.** If a query "returns
nothing useful", check that first.

## Discovering the API

```scala
cpg.method.help
```

prints the steps available from that point, with descriptions. This is the fastest way
to learn the query language — it is generated from the schema, so it is always accurate
for your version.

Tab completion works on any traversal:

```scala
cpg.method.<TAB>
cpg.call.name("strcpy").<TAB>
```

Other useful bits:

```scala
help                        // top-level help
cpg.help                    // node-type steps
cpg.method.name("main").parameter.help
```

## Inspecting nodes

```scala
cpg.method.name("greet").l
```

prints the node with its properties. To see specific properties:

```scala
cpg.method.name("greet").map(m => (m.name, m.lineNumber, m.filename)).l
```

`.dump` shows source with the match highlighted, which is how you sanity-check a
finding:

```scala
cpg.call.name("strcpy").dump
```

## Shell mechanics

Multi-line input is fine; Scala continues until the expression is complete.

```scala
def dangerous = cpg.call.name("strcpy|strcat|sprintf|gets")
dangerous.method.name.l
```

Define reusable pieces with `def`, **not** `val` — see below.

| Command | Effect |
|---|---|
| `:reset` | Clear the session |
| `:quit` / `exit` | Leave |
| `:paste` | Paste a multi-line block |
| `save` | Persist CPG changes |
| `workspace` | List projects |

## The `val` trap, briefly

This bites everyone, so it appears here and again in
[05-traversals](../05-traversals/#the-single-use-trap):

```scala
val src = cpg.method.name("ping_host").parameter.name("host")
val snk = cpg.call.name("system").argument
snk.reachableBy(src).size     // 1
snk.reachableBy(src).size     // 0   <-- same objects, already consumed
```

Traversals are **iterators**. Consuming one exhausts it, and the second query silently
returns nothing. Use `def`:

```scala
def src = cpg.method.name("ping_host").parameter.name("host")
def snk = cpg.call.name("system").argument
snk.reachableBy(src).size     // 1
snk.reachableBy(src).size     // 1
```

Both behaviours verified. The dangerous part is that the wrong version does not error —
it just answers "no problems found".

## Scala you actually need

```scala
// filter with a predicate
cpg.method.filter(_.lineNumber.getOrElse(0) > 50).name.l

// map to a tuple
cpg.call.map(c => (c.name, c.lineNumber)).l

// regex matching on a property
cpg.call.name("str.*").name.dedup.l

// combine traversals
(cpg.call.name("strcpy").l ++ cpg.call.name("system").l).map(_.name)

// string interpolation for reporting
cpg.call.name("system").foreach(c => println(s"${c.location.filename}:${c.lineNumber.getOrElse(0)}"))
```

You do not need to know Scala well. You need `def`, `_` as the lambda placeholder,
`.map`/`.filter`, and string interpolation.

## Gotchas

| Gotcha | Detail |
|---|---|
| Missing `.l` | You get an iterator, not results. |
| `val` for a traversal | Single use, then silently empty. Use `def`. |
| `cpg` unbound | Nothing imported yet. |
| Huge output | Use `.take(20).l` or `.browse`. |
| Long-running query | `.size` before `.l` to see how much is coming. |

**Next:** [04 — Node types](../04-node-types/)
