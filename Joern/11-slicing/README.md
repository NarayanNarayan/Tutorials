# 11 — Slicing

A **slice** is the part of a program relevant to one point of interest. Instead of
reasoning about a whole codebase, you extract the statements that affect (or are
affected by) a particular variable or call.

---

## Why slice

- **Review**: hand a colleague the 20 lines that matter, not the 2,000-line file.
- **Feeding tools**: a slice is a much better LLM prompt or ML feature than a whole file.
- **Understanding**: "what actually influences this argument?"

## joern-slice

```bash
docker compose exec joern joern-slice data-flow /out/c.cpg.bin \
  --slice-depth 10 --out /out/slice.json
```

Two modes:

| Mode | Extracts |
|---|---|
| `data-flow` | Statements connected by data dependence |
| `usages` | Where a local or parameter is used |

Common options:

| Flag | Effect |
|---|---|
| `--slice-depth N` | How far to follow |
| `--source-file F` | Restrict to one file |
| `--out F` | Output JSON |
| `--dummy-types` | Include inferred types |

```bash
docker compose exec joern joern-slice usages /out/c.cpg.bin --out /out/usages.json
```

The output is JSON — designed to be consumed by another tool rather than read.

## Slicing in the shell

Often you want a slice as a *query*, not a file. Backwards from a sink — everything
that influences a `system` argument:

```scala
def snk = cpg.call.name("system").argument
snk.reachableByFlows(cpg.method.parameter)
   .map(_.elements.map(_.code).mkString(" <- "))
   .l
```

Forwards from a source — everything a parameter reaches:

```scala
def src = cpg.method.name("ping_host").parameter.name("host")
cpg.call.argument.reachableByFlows(src).map(_.elements.last.code).dedup.l
```

The method containing a finding, in full:

```scala
cpg.call.name("strcpy").method.dump
```

`.dump` prints source with the relevant lines marked — the fastest way to turn a node
into something a human can review.

## A review-ready slice

```scala
def snk = cpg.call.name("system").argument
def src = cpg.method.name("main").parameter.name("argv")

snk.reachableByFlows(src).foreach { flow =>
  println("=" * 60)
  flow.elements.foreach { e =>
    println(f"${e.lineNumber.getOrElse(0)}%4d  ${e.code}")
  }
}
```

That prints each flow as a numbered sequence of source lines — a self-contained
explanation of one finding.

## Slices as tool input

```bash
docker compose exec joern joern-slice data-flow /out/c.cpg.bin --out /out/slice.json
```

The JSON gives you nodes, edges and code fragments. Uses:

- Feed the minimal relevant code to a model instead of a whole repository.
- Generate a focused regression test around a fix.
- Compare slices before and after a patch to see whether the flow really closed.

`joern-vectors` takes this further, producing numeric feature vectors for ML over code.

**Next:** [12 — Exporting](../12-exporting/)
