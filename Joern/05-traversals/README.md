# 05 — Traversals

Node-type steps select a starting set. **Traversal steps** move from there along the
graph's edges. Chaining them is the whole query language.

---

## The single-use trap

Before anything else, because it silently corrupts results.

A traversal is a **lazy iterator**. Consuming it exhausts it:

```scala
val src = cpg.method.name("ping_host").parameter.name("host")
val snk = cpg.call.name("system").argument

snk.reachableBy(src).size     // 1
snk.reachableBy(src).size     // 0    <-- exhausted
```

Both numbers verified. The second query does not error — it reports **no findings**,
which in a security context is the worst possible failure mode.

Use `def`, which re-evaluates on each use:

```scala
def src = cpg.method.name("ping_host").parameter.name("host")
def snk = cpg.call.name("system").argument

snk.reachableBy(src).size     // 1
snk.reachableBy(src).size     // 1
```

**Rule: name traversals with `def`, never `val`.** If you must use `val`, store the
materialised list (`val xs = …​.l`) rather than the traversal.

## AST traversal

```scala
cpg.method.name("greet").ast.label.dedup.l
// List(METHOD, METHOD_PARAMETER_IN, BLOCK, LOCAL, CALL, IDENTIFIER,
//      LITERAL, METHOD_RETURN, METHOD_PARAMETER_OUT)
```

| Step | Moves to |
|---|---|
| `.ast` | All descendants |
| `.astChildren` | Direct children |
| `.astParent` | Parent |
| `.inAst` | Enclosing nodes |
| `.isCall`, `.isLiteral`, `.isIdentifier`, `.isReturn`, … | Filter by label |

```scala
cpg.method.name("greet").ast.isCall.name.l
cpg.method.name("ping_host").ast.isLiteral.code.l
```

`.ast` is how you ask "anything of this kind anywhere inside this method".

## Call graph

```scala
cpg.call.name("strcpy").method.name.l     // List(greet) — enclosing method
cpg.method.name("greet").caller.name.l    // List(main)  — who calls greet
cpg.method.name("main").callee.name.l     // what main calls
cpg.method.name("main").call.name.dedup.l
```
```
List(<operator>.assignment, <operator>.alloc, <operator>.arrayInitializer,
     <operator>.greaterThan, greet, ping_host, printf,
     <operator>.indirectIndexAccess, atoi, read_entry)
```

| Step | Meaning |
|---|---|
| `.caller` | Methods calling this method |
| `.callee` | Methods this one calls |
| `.callIn` | Call sites targeting this method |
| `.method` | Enclosing method of a node |

Transitive callers need `repeat` — see below.

## Filtering

```scala
cpg.method.filter(_.lineNumber.getOrElse(0) > 50).name.l
// List(greet_safe, sanitize, ping_host_safe, main)

cpg.call.filterNot(_.name.startsWith("<operator>")).name.dedup.l
cpg.method.where(_.call.name("strcpy")).name.l          // methods that call strcpy
cpg.method.whereNot(_.call.name("strcpy")).name.l       // and those that do not
```

| Step | Meaning |
|---|---|
| `.filter` / `.filterNot` | Scala predicate on the node |
| `.where` / `.whereNot` | Predicate expressed as a sub-traversal |
| `.and` / `.or` | Combine sub-traversals |
| `.dedup` | Remove duplicates |

`where` is the one to reach for when the condition is itself a graph question:

```scala
cpg.method
   .where(_.call.name("system"))
   .whereNot(_.call.name("sanitize"))
   .name.l
```

That is "methods that call `system` without calling `sanitize`" — a useful heuristic,
though [data flow](../08-data-flow/) answers it properly.

## repeat — transitive traversal

```scala
// everything reachable in the call graph from main
cpg.method.name("main").repeat(_.callee)(_.maxDepth(5)).name.dedup.l

// all transitive callers of strcpy
cpg.method.name("strcpy").repeat(_.caller)(_.emit.maxDepth(5)).name.dedup.l
```

| Modifier | Effect |
|---|---|
| `.times(n)` | Exactly n iterations |
| `.maxDepth(n)` | Up to n |
| `.emit` | Emit intermediate results, not just the last |
| `.until(...)` | Stop when a condition holds |

**Always bound `repeat`.** Cyclic call graphs will otherwise run until you lose
patience.

## Core steps

```scala
cpg.call.map(c => (c.name, c.lineNumber.getOrElse(0))).l
cpg.method.name.sorted
cpg.method.name.dedup.l
cpg.call.name("system").sideEffect(c => println(c.code)).size
cpg.method.name("greet").clone
```

## Putting it together

Every call to a dangerous function, with its enclosing method and location:

```scala
cpg.call.name("strcpy|strcat|sprintf|gets|system")
   .map(c => s"${c.method.name} ${c.location.filename}:${c.lineNumber.getOrElse(0)}  ${c.code}")
   .l
```

Methods that both read input and call an interpreter:

```scala
cpg.method
   .where(_.ast.isCall.name("atoi|scanf|getenv"))
   .where(_.ast.isCall.name("system|exec.*"))
   .name.l
```

## Gotchas

| Gotcha | Detail |
|---|---|
| `val` for a traversal | Single use. Use `def`. |
| Unbounded `repeat` | Add `maxDepth` or `until`. |
| `.ast` vs `.astChildren` | `.ast` is transitive; `.astChildren` is one level. |
| `where` vs `filter` | `where` takes a traversal, `filter` a Scala predicate. |
| Duplicates | `.dedup`, especially after `.ast` or `repeat`. |
| Operators everywhere | `filterNot(_.name.startsWith("<operator>"))`. |

**Next:** [06 — Syntax-tree queries](../06-syntax-tree/)
