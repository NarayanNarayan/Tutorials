# 10 — Scanning

`joern-scan` runs a bundled database of ready-made queries over a codebase, so you get
findings without writing CPGQL.

---

## Running it

```bash
docker compose exec joern joern-scan /sample/c --overwrite
```

First run downloads the query database (~75 MB):

```
Wrote: 74777430 bytes to /tmp/joern-scan.../querydb.zip
Adding updated version of query database
```

Options:

| Flag | Effect |
|---|---|
| `--overwrite` | Rebuild the CPG rather than reuse a cached one |
| `--min-score N` | Report findings at or above this confidence |
| `--list-query-names` | Print every available query |
| `--src` | Source path |
| `--store` | Persist results |

## What is in the database

```bash
docker compose exec joern joern-scan --list-query-names
```

```
Spring-Expression-Language-Injection   broadcast-to-file-write
call-to-exec                           call-to-gets
call-to-getwd                          call-to-scanf
call-to-strcat                         call-to-strcpy
call-to-strcpy-ghidra                  call-to-strtok
constant-array-access-no-check         copy-loop
external-storage-to-dex-classloader    file-operation-race
format-controlled-printf               fragment-injection
free-field-no-reassign                 free-follows-value-reuse
free-returned-value                    getenv-to-strcpy
ineffective-certificate-check          insecure-load-url-to-exec
intent-redirection                     intent-to-runtime-exec
low-pbe-key-iterations                 ...
```

A mix of C memory-safety patterns, Android/Java issues, and crypto misuse.

> ### It reported nothing on this sample
> Running `joern-scan /sample/c --overwrite`, and again with `--min-score 0`, produced
> **no findings** on the tutorial's C file — despite `call-to-strcpy` and `call-to-exec`
> being in the database and the code plainly calling both. The run completes cleanly
> and the log is 18 lines with no results.
>
> I could not get it to fire on this sample, and I would rather say so than pretend.
> Treat `joern-scan` as a starting point that may or may not engage with your codebase,
> and treat hand-written queries (sections [04](../04-node-types/)–[08](../08-data-flow/))
> as the reliable path. On a large real codebase the built-in queries are more likely to
> match the shapes they were written for.

## Writing your own query

A query is a `Query` object with metadata and a traversal. The value of packaging it
this way is that it becomes reusable and reviewable.

```scala
import io.joern.scanners._
import io.shiftleft.semanticcpg.language._

object MyQueries extends QueryBundle {

  @q
  def unsafeStringCopy(): Query =
    Query.make(
      name = "unsafe-string-copy",
      author = "you",
      title = "Unbounded copy into a fixed buffer",
      description = "strcpy/strcat do not respect destination size.",
      score = 6.0,
      withStrRep({ cpg =>
        cpg.call.name("strcpy|strcat")
      }),
      tags = List("memory-safety")
    )
}
```

Load it into the shell:

```scala
import $file.MyQueries
```

In practice, most teams keep queries as plain `.sc` scripts (see
[13-scripting](../13-scripting/)) rather than as bundles, because scripts are easier to
run in CI and easier to read in review.

## A hand-rolled scan

The honest replacement for `joern-scan` on a small codebase — a script that runs your
checks and prints findings:

```scala
importCode.c("/sample/c")

case class Finding(rule: String, file: String, line: Int, code: String)

def dangerousCalls =
  cpg.call.name("strcpy|strcat|sprintf|gets|system")
     .map(c => Finding("dangerous-call", c.location.filename,
                       c.lineNumber.getOrElse(0), c.code)).l

def taintedExec = {
  def src = cpg.method.name("main").parameter.name("argv")
  def snk = cpg.call.name("system|exec.*").argument
  snk.reachableByFlows(src).map { f =>
    val last = f.elements.last
    Finding("tainted-exec", last.location.filename,
            last.lineNumber.getOrElse(0), last.code)
  }.l
}

(dangerousCalls ++ taintedExec).foreach(f =>
  println(s"[${f.rule}] ${f.file}:${f.line}  ${f.code}"))
```

Run it:

```bash
./joern.sh --script /scripts/scan.sc
```

This is thirty lines, it does exactly what you asked, and you can explain every finding
— which matters more than breadth when someone challenges a result.

## Scoring and triage

Findings need triage, whatever produced them. A workable order:

1. **Confirmed flows** — data flow from a real source to a real sink.
2. **Dangerous calls with tainted arguments** but an unclear source.
3. **Syntactic matches** — `strcpy` with a constant argument is not a bug.

Sections [08](../08-data-flow/) and [09](../09-semantics/) are what move a finding from
category 3 to category 1.

**Next:** [11 — Slicing](../11-slicing/)
