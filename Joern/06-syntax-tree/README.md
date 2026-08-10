# 06 — Syntax-tree queries

Structural queries: questions about what the code *says*, answered from the AST alone.
No data flow needed, and they run fast.

---

## Navigating the AST

```scala
cpg.method.name("greet").ast.label.dedup.l
// List(METHOD, METHOD_PARAMETER_IN, BLOCK, LOCAL, CALL, IDENTIFIER,
//      LITERAL, METHOD_RETURN, METHOD_PARAMETER_OUT)
```

| Step | Moves to |
|---|---|
| `.ast` | Every descendant |
| `.astChildren` | Direct children |
| `.astParent` | Parent |
| `.inAst` | Enclosing nodes |

Filter descendants by kind with `isCall`, `isLiteral`, `isIdentifier`, `isReturn`,
`isControlStructure`, `isBlock`, `isLocal`.

```scala
cpg.method.name("ping_host").ast.isLiteral.code.l
// List(128, "ping -c 1 %s")
```

## Structural patterns worth knowing

**Dangerous function used at all**

```scala
cpg.call.name("gets|strcpy|strcat|sprintf").map(c =>
  s"${c.location.filename}:${c.lineNumber.getOrElse(0)} ${c.code}").l
```

**Format string not a literal** — a classic format-string bug:

```scala
cpg.call.name("printf")
   .filter(_.argument(1).isLiteral.isEmpty)
   .map(c => s"${c.lineNumber.getOrElse(0)}: ${c.code}").l
```

**Long methods**

```scala
cpg.method.internal.filter(m =>
  m.lineNumberEnd.getOrElse(0) - m.lineNumber.getOrElse(0) > 40
).name.l
```

**Methods with no conditionals** — often stubs, sometimes missing validation:

```scala
cpg.method.internal.filter(_.controlStructure.isEmpty).name.l
```

**Empty catch blocks** (Java sample):

```scala
cpg.controlStructure.controlStructureType("CATCH")
   .filter(_.astChildren.isBlock.astChildren.isEmpty).code.l
```

**String concatenation into a query** — the SQL-injection shape, syntactically:

```scala
cpg.call.name("<operator>.addition")
   .where(_.argument.isLiteral.code(".*(SELECT|INSERT|UPDATE|DELETE).*"))
   .map(c => s"${c.lineNumber.getOrElse(0)}: ${c.code}").l
```

**Hard-coded secrets**

```scala
cpg.literal.code("\"(?i).*(password|passwd|secret|api[_-]?key|token).*\"")
   .map(l => s"${l.location.filename}:${l.lineNumber.getOrElse(0)} ${l.code}").l
```

## Control structures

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
cpg.controlStructure.controlStructureType("FOR").ast.isCall.name.dedup.l
```

Array access with no enclosing bounds check — a heuristic, but a productive one:

```scala
cpg.call.name("<operator>.indirectIndexAccess")
   .filter(_.method.controlStructure.isEmpty)
   .map(c => s"${c.method.name}: ${c.code}").l
```

On the sample this flags `read_entry` and not `read_entry_checked`, which is the
distinction the sample was built to test.

## Structure and limits

Syntactic queries are cheap and precise about *shape*. They cannot tell you whether a
value is attacker-controlled, whether a check actually guards the use, or whether a
sanitiser ran. Those need [control flow](../07-control-flow/) and
[data flow](../08-data-flow/).

A good workflow is to narrow syntactically first — cheap — then apply data flow to the
survivors.

```scala
def candidates = cpg.call.name("system").argument
def taint      = cpg.method.parameter
candidates.reachableBy(taint).size
```

**Next:** [07 — Control flow](../07-control-flow/)
