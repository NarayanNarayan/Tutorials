# 08 — Data flow

This is the section that justifies the tool. Everything before it is structural
querying — better than grep, but still "where does this token appear". Data flow answers
*"can attacker-controlled input reach this dangerous function?"*

All results below were produced against the C sample.

---

## 1. Sources and sinks

A data-flow query is three parts: a **source** (where untrusted data enters), a **sink**
(where it must not arrive), and `reachableBy`.

```scala
def src = cpg.method.name("main").parameter.name("argv")
def snk = cpg.call.name("system").argument
snk.reachableBy(src).size
```
```
1
```

Read it right to left: *sink `reachableBy` source*. A non-zero answer means a path
exists.

> Use `def`, not `val`. A `val` traversal is consumed by the first query and the second
> silently returns 0. See [05](../05-traversals/#the-single-use-trap).

## 2. Seeing the flow

`reachableBy` gives a yes/no. `reachableByFlows` gives the path:

```scala
def src = cpg.method.name("ping_host").parameter.name("host")
def snk = cpg.call.name("system").argument
snk.reachableByFlows(src).p
```
```
┌─────────────────┬──────────────────────────────────┬────┬─────────┬──────┐
│nodeType         │tracked                           │line│method   │file  │
├─────────────────┼──────────────────────────────────┼────┼─────────┼──────┤
│MethodParameterIn│ping_host(char *host)             │31  │ping_host│vuln.c│
│Identifier       │sprintf(cmd, "ping -c 1 %s", host)│33  │ping_host│vuln.c│
│Identifier       │sprintf(cmd, "ping -c 1 %s", host)│33  │ping_host│vuln.c│
│Identifier       │system(cmd)                       │34  │ping_host│vuln.c│
└─────────────────┴──────────────────────────────────┴────┴─────────┴──────┘
```

That is the whole finding: `host` arrives as a parameter on line 31, is formatted into
`cmd` on line 33, and `cmd` reaches `system` on line 34. A reviewer can act on this.

## 3. Interprocedural flows

Joern tracks across function boundaries. From `argv` in `main` all the way into
`strcpy` inside `greet`:

```scala
def argv   = cpg.method.name("main").parameter.name("argv")
def cpyArg = cpg.call.name("strcpy").argument
cpyArg.reachableByFlows(argv)
  .map(_.elements.map(e => s"${e.label}@${e.lineNumber.getOrElse(0)}").mkString(" -> ")).l
```
```
METHOD_PARAMETER_IN@84 -> CALL@88 -> METHOD_PARAMETER_IN@21 -> IDENTIFIER@23
METHOD_PARAMETER_IN@84 -> CALL@88 -> METHOD_PARAMETER_IN@21 -> IDENTIFIER@23 -> IDENTIFIER@23
```

`argv` at line 84 → the `greet(argv[1])` call at 88 → `greet`'s `name` parameter at 21 →
`strcpy` at 23. Two flows, because there are two paths through the argument.

The `argv → system` flow is longer still, passing through both `greet` and `ping_host`:

```
METHOD_PARAMETER_IN@84 -> CALL@88 -> METHOD_PARAMETER_IN@21 -> IDENTIFIER@23
  -> METHOD_PARAMETER_OUT@21 -> CALL@88 -> CALL@89 -> METHOD_PARAMETER_IN@31
  -> IDENTIFIER@33 -> IDENTIFIER@33 -> IDENTIFIER@34
```

Counts from the sample:

```scala
cpyArg.reachableBy(argv).size    // 2
sysArg.reachableBy(argv).size    // 1
idxArg.reachableBy(argv).size    // 4
```

## 4. Negative results are meaningful

A constant cannot be tainted:

```scala
cpg.call.name("system").argument.reachableBy(cpg.literal.code("32")).size
// 0
```

That zero is the query working correctly, which is worth checking deliberately —
build a query that *should* return nothing and confirm it does, before trusting a zero
elsewhere.

## 5. The false positive that motivates semantics

The sample has a safe variant, `ping_host_safe`, which passes its input through
`sanitize` before `system`. Ask Joern:

```scala
def hostU = cpg.method.name("ping_host").parameter.name("host")
def hostS = cpg.method.name("ping_host_safe").parameter.name("host")
cpg.call.name("system").argument.reachableBy(hostU).size   // 1
cpg.call.name("system").argument.reachableBy(hostS).size   // 1
```

**Both report a flow.** The safe version is flagged too.

Joern is not wrong — data really does flow from `host` through `sanitize` into `system`.
What Joern does not know is that `sanitize` *neutralises* it. Nothing in the code says
so; that is domain knowledge.

Teaching it is what [09-semantics](../09-semantics/) is for. Until then, every
sanitiser in your codebase is a false-positive generator, and this is the single
biggest reason naive taint queries produce noise.

## 6. Filtering flows

Exclude flows that pass through a sanitiser:

```scala
def src = cpg.method.name("main").parameter.name("argv")
def snk = cpg.call.name("system").argument
snk.reachableByFlows(src)
   .filter(f => !f.elements.exists(_.code.contains("sanitize")))
   .p
```

This is the pragmatic workaround: filter on the path rather than modelling the
semantics. Cruder than proper semantics, but it takes one line and works today.

`passes` and `passesNot` express the same idea:

```scala
snk.reachableByFlows(src).passesNot(cpg.call.name("sanitize")).p
```

## 7. Choosing sources and sinks

Sources — where untrusted data enters:

```scala
cpg.method.name("main").parameter.name("argv")     // command line
cpg.call.name("getenv|scanf|fgets|read|recv")      // C input
cpg.call.name("getParameter|getHeader|getInputStream")   // Java web input
cpg.method.parameter.where(_.method.name("handle.*"))    // handlers
```

Sinks — where it must not arrive:

```scala
cpg.call.name("system|exec.*|popen")               // command execution
cpg.call.name("strcpy|strcat|sprintf|gets")        // memory
cpg.call.name("executeQuery|execute")              // SQL
cpg.call.name("eval|exec")                         // interpreters
```

Joern's own convenience steps:

```scala
cpg.call.name("system").argument.sink
cpg.method.parameter.source
```

## 8. When data flow finds nothing

In order of likelihood:

1. **A consumed `val`.** Check this first, every time.
2. **The dataflow overlay is missing.** `importCode` applies it; a bare `importCpg` of
   a base CPG may not. Fix with:
   ```scala
   run.ossdataflow
   ```
3. **The call was not resolved.** If the frontend could not link a call site to a
   method body, taint stops there. Check `cpg.call.name("x").callee.name.l`.
4. **The source or sink selects nothing.** Test each half alone —
   `src.size` and `snk.size` before combining.
5. **The flow is genuinely absent.**

## 9. Practical query

Report every command-execution sink reachable from `argv`, with location:

```scala
def src = cpg.method.name("main").parameter.name("argv")
def snk = cpg.call.name("system|popen|exec.*").argument

snk.reachableByFlows(src).map { f =>
  val last = f.elements.last
  s"${last.method.name} at ${last.location.filename}:${last.lineNumber.getOrElse(0)}"
}.dedup.l
```

## Gotchas

| Gotcha | Detail |
|---|---|
| `val` source or sink | Silently zero on reuse. |
| Sanitisers not understood | Every safe path is flagged too. See [09](../09-semantics/). |
| Missing overlay | `run.ossdataflow`. |
| Unresolved calls | Taint stops at the boundary. Check `.callee`. |
| `reachableBy` direction | Sink first: `sink.reachableBy(source)`. |
| Huge flow counts | Add `passesNot`, or narrow the source. |

**Next:** [09 — Data-flow semantics](../09-semantics/)
