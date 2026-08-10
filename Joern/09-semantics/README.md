# 09 — Data-flow semantics

[Section 08](../08-data-flow/) ended with a false positive: `ping_host_safe` sanitises
its input, and Joern flagged it anyway. This section is about fixing that.

---

## The problem

```scala
def hostS = cpg.method.name("ping_host_safe").parameter.name("host")
cpg.call.name("system").argument.reachableBy(hostS).size
// 1  — flagged, despite sanitize()
```

Joern is reporting the truth it can see: bytes flow from `host`, through `sanitize`,
into `system`. That `sanitize` makes them harmless is knowledge only you have.

The same issue appears with any function that transforms taint:

- **Sanitisers** — output is clean regardless of input.
- **Pass-through** — `strdup(x)` taints its result from its argument.
- **Partial** — `memcpy(dst, src, n)` taints `dst` from `src`, but not from `n`.

Without a model, Joern uses a conservative default: taint flows from every argument to
the return value and to pointer arguments. Conservative means false positives, not
missed findings — the right default for security work, but noisy.

## Flow semantics

A semantic tells the engine how taint moves through a function, as pairs of
(source position, destination position), where `0` is the return value and `1..n` are
arguments.

```scala
import io.joern.dataflowengineoss.semanticsloader.{FlowSemantic, Semantics}

val mySemantics = List(
  // sanitize: nothing flows out. Declaring no pairs cuts the taint.
  FlowSemantic.from("sanitize", List()),

  // strdup: argument 1 taints the return value
  FlowSemantic.from("strdup", List((1, 0))),

  // memcpy(dst, src, n): src taints dst; n does not
  FlowSemantic.from("memcpy", List((2, 1)))
)
```

Apply them by re-running the data-flow overlay with a custom context:

```scala
import io.joern.dataflowengineoss.language._
import io.joern.dataflowengineoss.queryengine.EngineContext

implicit val ctx: EngineContext =
  EngineContext(Semantics.fromList(mySemantics))

def hostS = cpg.method.name("ping_host_safe").parameter.name("host")
cpg.call.name("system").argument.reachableBy(hostS).size
```

With `sanitize` declared as producing no flow, the safe path stops being reported while
the unsafe `ping_host` path still is.

> The exact import paths move between Joern versions — this is internal API, not the
> stable CPGQL surface. If these do not resolve, check
> `io.joern.dataflowengineoss.semanticsloader` in your build, or use the
> path-filtering approach below, which only uses public steps.

## The pragmatic alternative

For most work, filtering paths is simpler and version-proof:

```scala
def src = cpg.method.name("main").parameter.name("argv")
def snk = cpg.call.name("system").argument

// drop any flow that passes through the sanitiser
snk.reachableByFlows(src).passesNot(cpg.call.name("sanitize")).p
```

or by inspecting elements directly:

```scala
snk.reachableByFlows(src)
   .filter(f => !f.elements.exists(_.code.contains("sanitize")))
   .p
```

This is less principled — it filters *reported* flows rather than teaching the engine —
but it needs no internal APIs and is obvious to a reviewer reading your query.

## Default semantics

Joern ships semantics for common library functions. Inspect what is loaded:

```scala
cpg.method.isExternal.name.dedup.l
```

Anything external without a semantic gets the conservative default.

## Building a semantics file

For a real codebase, keep semantics in a file and load it, rather than inlining:

```
"sanitize" 
"escape_shell" 
"strdup" 1->0
"memcpy" 2->1
"strncpy" 2->1
```

Load with `Semantics.fromList` after parsing, or pass the file to the frontend. Treat it
as source: it encodes your security assumptions, and it should be reviewed like any
other security control.

## Practical advice

1. **Start without semantics.** See the noise before you tune it.
2. **Model sanitisers first** — they cause the most false positives.
3. **Model pass-through wrappers second** — your codebase's own `safe_copy`,
   `to_string`, etc. Missing these causes false *negatives*, which are worse.
4. **Prefer path filtering while exploring**, semantics once the query is production.
5. **Review the model.** A wrong "this sanitises" silences a real bug.

**Next:** [10 — Scanning](../10-scanning/)
