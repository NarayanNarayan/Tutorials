# 04 — Node types

Every query starts by selecting nodes of some type. These are the **node-type steps**,
the entry points from `cpg`.

Counts below are real, from the C sample:

```scala
cpg.method.size          // 34
cpg.call.size            // 85
cpg.literal.size         // 43
cpg.identifier.size      // 74
cpg.parameter.size       // 64
cpg.typeDecl.size        // 20
cpg.local.size           // 10
cpg.controlStructure.size // 5
```

Note 85 calls in a 100-line file with a handful of function calls. That is operators
being calls.

---

## The steps

| Step | Selects |
|---|---|
| `cpg.method` | Functions and methods |
| `cpg.call` | Call sites, **including operators** |
| `cpg.literal` | Constants |
| `cpg.identifier` | Variable references |
| `cpg.local` | Local declarations |
| `cpg.parameter` | Parameters |
| `cpg.member` | Fields |
| `cpg.typeDecl` | Classes, structs |
| `cpg.file` | Source files |
| `cpg.namespace` / `cpg.namespaceBlock` | Namespaces, packages |
| `cpg.controlStructure` | `if`, `for`, `while`, `switch` |
| `cpg.returns` | Return statements |
| `cpg.comment` | Comments |
| `cpg.annotation` | Annotations / attributes |
| `cpg.argument` | Call arguments |
| `cpg.assignment` | Assignments |
| `cpg.tag` | Tags you attached |
| `cpg.all` | Everything |

## method

```scala
cpg.method.name.l
cpg.method.name("greet").l
cpg.method.name("str.*").name.l                  // name takes a regex
cpg.method.filter(_.lineNumber.getOrElse(0) > 50).name.l
```
```
List(greet_safe, sanitize, ping_host_safe, main)
```

Useful properties and steps:

```scala
cpg.method.name("greet").parameter.name.l        // List(name)
cpg.method.name("greet").local.name.l            // List(buf)
cpg.method.name("greet").call.name.l             // what it calls
cpg.method.name("greet").caller.name.l           // who calls it
cpg.method.name("greet").signature.l
cpg.method.name("greet").fullName.l
cpg.method.isExternal.name.dedup.l               // library functions
cpg.method.internal.name.l                       // your code
```

`isExternal` separates functions Joern has a body for from ones it only knows by name —
`strcpy` is external, `greet` is internal.

## call

```scala
cpg.call.name("strcpy").l
cpg.call.name("strcpy").method.name.l            // List(greet) — enclosing method
cpg.call.name("strcpy").argument.code.l          // its arguments
cpg.call.name("strcpy").argument(1).code.l       // 1-indexed
cpg.call.name("system").map(c => (c.name, c.lineNumber.getOrElse(0))).l
```
```
List((system,34), (system,81))
```

Two `system` calls — the unsafe one and the "safe" one. Both are real call sites;
distinguishing them is a data-flow question, not a syntactic one.

Filter operators out when you want real function calls:

```scala
cpg.call.nameNot("<operator>.*").name.dedup.l
```

## literal, identifier, local

```scala
cpg.literal.code.l.take(10)
// List(32, "Hello, %s\n", 128, "ping -c 1 %s", 0, 1, 32, 1, 1, '\0')

cpg.identifier.name.dedup.l
cpg.local.name.l                    // List(buf, cmd, clean, i, j, table, idx, ...)
cpg.literal.code(".*ping.*").l      // find a format string
```

Hard-coded credentials are a literal query:

```scala
cpg.literal.code("\"(?i).*(password|secret|api[_-]?key).*\"").l
```

## typeDecl and member

```scala
cpg.typeDecl.name.l
cpg.typeDecl.name("Service").member.name.l       // fields (Java sample)
cpg.typeDecl.name("Service").method.name.l       // methods
```

## controlStructure

```scala
cpg.controlStructure.controlStructureType.dedup.l
// List(IF, FOR)

cpg.method.name("read_entry_checked").controlStructure.code.l
// List(if (index < 0 || index >= len) {
//         return -1;
//     })
```

```scala
cpg.controlStructure.controlStructureType("IF").condition.code.l
```

Finding missing checks starts here — which functions contain *no* `IF` at all:

```scala
cpg.method.internal.filter(_.controlStructure.isEmpty).name.l
```

## file and location

```scala
cpg.file.name.l                                  // List(vuln.c, <includes>, <unknown>)
cpg.call.name("strcpy").location.map(l => l.filename + ":" + l.lineNumber.getOrElse(0)).l
// List(vuln.c:23)
```

`.location` is the step that turns a finding into something you can act on — file, line,
method.

## Combining

Most real queries start with a node type and filter down:

```scala
// every call to a dangerous string function, with location
cpg.call.name("strcpy|strcat|sprintf|gets")
   .map(c => s"${c.location.filename}:${c.lineNumber.getOrElse(0)} ${c.code}")
   .l
```

## Gotchas

| Gotcha | Detail |
|---|---|
| `cpg.call` includes operators | Filter with `nameNot("<operator>.*")`. |
| `name` is a regex | `name("str")` will not match `strcpy`; use `name("str.*")`. |
| `argument(1)` is 1-indexed | For instance methods, argument 0 is the receiver. |
| External vs internal | `strcpy` has no body. Use `isExternal` / `internal`. |
| Missing `.l` | You get an iterator. |

**Next:** [05 — Traversals](../05-traversals/)
