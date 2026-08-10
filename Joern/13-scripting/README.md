# 13 — Scripting

The shell is for exploration. Scripts are for anything you want to repeat, review, or
run in CI.

---

## Running a script

```bash
./joern.sh --script /scripts/probe1.sc
```

A `.sc` file is Scala, executed in the same context as the shell — `cpg` and every step
is available.

```scala
// /scripts/audit.sc
importCode.c("/sample/c")

println("=== dangerous calls ===")
cpg.call.name("strcpy|strcat|sprintf|gets|system")
   .foreach(c => println(s"${c.location.filename}:${c.lineNumber.getOrElse(0)}  ${c.code}"))

println("=== tainted execution ===")
def src = cpg.method.name("main").parameter.name("argv")
def snk = cpg.call.name("system").argument
snk.reachableByFlows(src).foreach { f =>
  println(f.elements.map(e => s"${e.lineNumber.getOrElse(0)}:${e.code}").mkString(" -> "))
}
```

Scripts in `00-setup/scripts/` are mounted at `/scripts`.

## Parameters

Scripts take arguments via `--param`:

```bash
./joern.sh --script /scripts/audit.sc --param inputPath=/sample/java
```

```scala
// inside the script
val inputPath = if (args.length > 0) args(0) else "/sample/c"
importCode(inputPath)
```

## Working with an existing CPG

Re-parsing on every run is wasteful. Parse once:

```bash
docker compose exec joern joern-parse /sample/c --output /out/c.cpg.bin
```

then load it in the script:

```scala
importCpg("/out/c.cpg.bin")
```

or pass it on the command line:

```bash
docker compose exec joern joern /out/c.cpg.bin --script /scripts/audit.sc
```

For a large codebase this turns a multi-minute job into a few seconds — the difference
between a check that runs per-commit and one that does not.

## A CI-shaped script

Exit non-zero when findings appear, so a pipeline fails:

```scala
// /scripts/ci.sc
importCpg("/out/c.cpg.bin")

def src = cpg.method.name("main").parameter.name("argv")
def snk = cpg.call.name("system|exec.*|popen").argument

val findings = snk.reachableByFlows(src).map { f =>
  val last = f.elements.last
  s"${last.location.filename}:${last.lineNumber.getOrElse(0)}  ${last.code}"
}.l

if (findings.isEmpty) {
  println("no tainted command execution found")
} else {
  println(s"${findings.size} finding(s):")
  findings.foreach(f => println("  " + f))
  System.exit(1)
}
```

```bash
docker compose exec joern joern /out/c.cpg.bin --script /scripts/ci.sc
echo "exit code: $?"
```

## Writing findings to a file

`/out` is mounted, so anything written there lands on your machine:

```scala
import java.io.PrintWriter
val w = new PrintWriter("/out/findings.txt")
cpg.call.name("strcpy").foreach(c =>
  w.println(s"${c.location.filename}:${c.lineNumber.getOrElse(0)}"))
w.close()
```

## Reusable helpers

Factor common definitions into a file and import it:

```scala
// /scripts/lib.sc
def dangerousCalls = cpg.call.name("strcpy|strcat|sprintf|gets|system")
def cliSources     = cpg.method.name("main").parameter.name("argv")
```

```scala
// /scripts/audit.sc
import $file.lib
```

Keep helpers as `def`. A `val` here would be consumed on first use and every later
script would report nothing — the [single-use trap](../05-traversals/#the-single-use-trap)
at file scope, which is harder to spot.

## Piping

For one-liners:

```bash
echo 'cpg.method.name.l' | ./joern.sh
```

Note that the shell prints banners and log lines around your output, so filter when
scripting against it:

```bash
echo 'cpg.call.name("strcpy").size' | ./joern.sh 2>&1 | grep -v '^\[INFO'
```

## Practical pipeline

```bash
# 1. parse once
docker compose exec joern joern-parse /sample/c --output /out/c.cpg.bin

# 2. run checks
docker compose exec joern joern /out/c.cpg.bin --script /scripts/ci.sc

# 3. export findings for the build system
docker compose exec joern joern /out/c.cpg.bin --script /scripts/report.sc
```

Each step is independently cacheable, which is what makes this viable per-commit.

**Next:** [14 — Language frontends](../14-languages/)
