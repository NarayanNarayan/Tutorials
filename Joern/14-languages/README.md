# 14 — Language frontends

The CPG schema is shared, so the same query shape works across languages. What differs
is how completely a frontend can populate the graph.

All three results below are from the tutorial samples.

---

## The frontends

| Language | Binary | `importCode` |
|---|---|---|
| C/C++ | `c2cpg.sh` | `importCode.c(...)` |
| Java source | `javasrc2cpg` | `importCode.java(...)` |
| JVM bytecode | `jimple2cpg` | `importCode.jvm(...)` |
| JavaScript/TypeScript | `jssrc2cpg.sh` | `importCode.jssrc(...)` |
| Python | `pysrc2cpg` | `importCode.python(...)` |
| Go | `gosrc2cpg` | `importCode.golang(...)` |
| Kotlin | `kotlin2cpg` | `importCode.kotlin(...)` |
| PHP | `php2cpg` | `importCode.php(...)` |
| Ruby | `rubysrc2cpg` | `importCode.ruby(...)` |
| Swift | `swiftsrc2cpg.sh` | `importCode.swift(...)` |
| C# | `csharpsrc2cpg` | `importCode.csharp(...)` |
| Rust | `rust2cpg` | — |
| ABAP | `abap2cpg` | — |
| Binaries | `ghidra2cpg` | `importCode.ghidra(...)` |

## C — the reference implementation

```scala
importCode.c("/sample/c")
cpg.method.size            // 34
cpg.call.size              // 85
```

Interprocedural data flow works well, as
[section 08](../08-data-flow/) demonstrates. C is where Joern started and remains the
most complete frontend.

## Java

```scala
importCode.java("/sample/java")
cpg.method.internal.name.l
```
```
List(findUser, findUserSafe, backup, readFile, handle, main, <init>)
```

Note `<init>` — constructors are methods. Finding the dangerous calls:

```scala
cpg.call.name("exec|executeQuery").map(c => c.name + "@" + c.lineNumber.getOrElse(0)).l
```
```
List(executeQuery@23, executeQuery@31, exec@36)
```

Two `executeQuery` calls — the string-concatenated one and the parameterised one — plus
`Runtime.exec`. Taint tracking works:

```scala
def jsrc = cpg.method.name("handle").parameter.name("args")
def jsnk = cpg.call.name("executeQuery").argument
jsnk.reachableBy(jsrc).size      // 2
```

The classic Java sink set:

```scala
cpg.call.name("executeQuery|executeUpdate|exec|getRuntime")
cpg.call.name("getParameter|getHeader|getCookies")        // sources
```

For a compiled application, `jimple2cpg` analyses bytecode — useful when you have a JAR
but no source.

## Python

```scala
importCode.python("/sample/python")
cpg.method.internal.name.l
```
```
List(<module>, run_report, run_report_safe, lookup, lookup_safe, evaluate, main)
```

`<module>` is module-level code, which has no equivalent in C or Java.

```scala
cpg.call.name("system|eval|execute").map(c => c.name + "@" + c.lineNumber.getOrElse(0)).l
```
```
List(system@17, execute@28, execute@35, eval@41)
```

All four sinks found. But Python's dynamic typing limits what the frontend can resolve:
`os.system` and a locally-defined `system` are hard to tell apart, method calls on
values of unknown type often go unresolved, and unresolved calls stop taint propagation.

Expect structural queries to work well and data-flow queries to be less complete than on
C or Java. That is a property of the language, not a bug in the query.

## Writing portable queries

Node types and steps are identical across languages; **names** are not.

```scala
// portable shape, language-specific names
def sinks = cpg.call.name("system|exec|executeQuery|eval|popen")
def sources = cpg.method.parameter
sinks.argument.reachableBy(sources).size
```

A practical pattern is to keep the sink list per language and share the query body:

```scala
val sinkPattern = cpg.metaData.language.l.headOption match {
  case Some("C") | Some("NEWC") => "system|popen|exec.*|strcpy"
  case Some("JAVA")             => "exec|executeQuery|executeUpdate"
  case Some("PYTHON")           => "system|eval|exec|execute"
  case _                        => "system|exec"
}
cpg.call.name(sinkPattern).l
```

`cpg.metaData.language` tells you which frontend built the CPG.

## Maturity, honestly

| Language | What to expect |
|---|---|
| C/C++ | Full structural and interprocedural data flow |
| Java / JVM | Strong; good type and call resolution |
| JavaScript/TS | Good structurally; dynamic dispatch limits flow |
| Python | Structural queries fine; flow limited by dynamic typing |
| Go, Kotlin, PHP, Ruby, Swift, C# | Varies; verify on your own code first |
| Binaries (Ghidra) | Specialised; no source-level niceties |

Before trusting results on a less-mature frontend, write a query you *know* should
match — like the tutorial's paired safe/unsafe functions — and check that it does.
That calibration takes ten minutes and tells you how much to believe the zeroes.

**Next:** [15 — Server mode](../15-server/)
