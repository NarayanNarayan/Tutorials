# 02 — Importing code

Before you can query, you need a CPG. Joern builds one with a language frontend, stores
it in a **workspace**, and reloads it on demand.

---

## importCode

```scala
importCode("/sample/c")                 // guess the language
importCode.c("/sample/c")               // force the C/C++ frontend
importCode.java("/sample/java")
importCode.python("/sample/python")
importCode.jssrc("/path/to/js")
```

```
Code successfully imported. You can now query it using `cpg`.
For an overview of all imported code, type `workspace`.
Adding default overlays to base CPG
```

Language-guessing works on a directory with obvious extensions, but naming the frontend
is more predictable — especially for mixed repositories.

Give a project an explicit name so you can reopen it later:

```scala
importCode(inputPath = "/sample/c", projectName = "cdemo")
```

## What "default overlays" means

Import applies the overlays that make queries useful — control flow, type relations,
call graph and data flow. This is why a fresh import can immediately answer
`reachableBy` questions.

Watch the log and you will see the passes, ending with:

```
Pass io.joern.dataflowengineoss.passes.reachingdef.ReachingDefPass completed in 83 ms
```

That is the data-flow overlay. If you ever build a CPG without it,
`reachableBy` returns nothing — see [08](../08-data-flow/).

## The workspace

```scala
workspace
```

lists loaded projects, where their CPGs live, and which is open. The workspace directory
here is `/workspace`, mounted from `00-setup/workspace/`, so CPGs persist between
container restarts.

```scala
open("c")            // reopen a project without re-parsing
close("c")           // close it
delete("c")          // remove it from the workspace
save                 // persist in-memory changes
```

Re-importing the same path overwrites the existing project:

```
Project with name c already exists - overwriting
```

Reopening is much faster than re-parsing. For a large codebase this is the difference
between seconds and many minutes.

## joern-parse — build a CPG without the shell

```bash
docker compose exec joern joern-parse /sample/c --output /out/c.cpg.bin
```
```
[+] Applying default overlays
Successfully wrote graph to: /out/c.cpg.bin
To load the graph, type `joern /out/c.cpg.bin`
```

Then load it:

```scala
importCpg("/out/c.cpg.bin")
```

or start the shell against it directly:

```bash
docker compose exec joern joern /out/c.cpg.bin
```

This split matters for big jobs: parse once in CI, commit or cache the `.bin`, and let
everyone else load it in seconds.

## Memory on large codebases

Joern's own advice, printed on every import:

```
Invoking CPG generator in a separate process. Note that the new process will consume
additional memory. If you are importing a large codebase (and/or running into memory
issues), please try the following:
1) exit joern
2) invoke the frontend: /opt/joern/joern-cli/c2cpg.sh -J-Xmx3990m /sample/c --output …
3) start joern, import the cpg: `importCpg("path/to/cpg")`
```

That is the pattern for anything real: run the frontend as its own process with its own
heap, then load the result.

## Frontends directly

Each language has a standalone frontend binary:

```bash
docker compose exec joern c2cpg.sh -J-Xmx4g /sample/c --output /out/c.cpg.bin
docker compose exec joern javasrc2cpg /sample/java --output /out/java.cpg.bin
docker compose exec joern pysrc2cpg /sample/python --output /out/py.cpg.bin
```

Available: `c2cpg.sh`, `javasrc2cpg`, `jimple2cpg` (JVM bytecode), `jssrc2cpg.sh`,
`pysrc2cpg`, `gosrc2cpg`, `kotlin2cpg`, `php2cpg`, `rubysrc2cpg`, `swiftsrc2cpg.sh`,
`csharpsrc2cpg`, `rust2cpg`, `abap2cpg`, `ghidra2cpg` (binaries).

## What got imported

```scala
cpg.file.name.l
```
```
List(vuln.c, <includes>, <unknown>)
```

`<includes>` and `<unknown>` are placeholders for code Joern knows about but did not
parse from your tree — declarations pulled from headers, and nodes it could not
attribute to a file. Seeing only placeholders means the frontend did not find your
source.

```scala
cpg.metaData.language.l          // which frontend produced this CPG
cpg.method.size                  // rough size check
```

## Gotchas

| Gotcha | Detail |
|---|---|
| Re-importing overwrites | Same project name replaces the old CPG silently. |
| Import is slow | Parse once with `joern-parse`, then `importCpg`. |
| `cpg` is empty | Nothing imported, or the frontend failed — check the log. |
| Only `<unknown>` files | The frontend found no source at that path. |
| Killed mid-import | Heap. Run the frontend separately with `-J-Xmx`. |
| CPG gone after restart | Workspace not on a volume. Here it is `/workspace`. |

**Next:** [03 — The shell](../03-shell/)
