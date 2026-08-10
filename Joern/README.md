# Joern Tutorial

A complete, hands-on tutorial for **Joern** — the open-source code analysis platform
built on **Code Property Graphs**. Everything runs in Docker.

Joern parses source code (or bytecode, or binaries) into a queryable graph, then lets
you interrogate it with a Scala-based query language. It is the tool of choice for
finding bug patterns and tracing tainted data through a codebase you own.

---

## What a Code Property Graph is

Three classical program representations, merged into one graph:

| Layer | Answers |
|---|---|
| **AST** — abstract syntax tree | What does the code *say*? |
| **CFG** — control flow graph | In what *order* can it execute? |
| **PDG** — program dependence graph | What *depends* on what? |

Separately, each answers a narrow question. Together they answer the one that matters:
*"can attacker-controlled input reach this dangerous function, along some executable
path?"*

That question — data flow, not pattern matching — is what separates Joern from grep.

```
   source code  ──parse──>  CPG  ──query──>  findings
                             │
                    AST + CFG + PDG in one graph
```

## What you can do with it

- Find call sites of dangerous functions, with their arguments and context.
- Trace tainted input from a source (`argv`, a request parameter) to a sink
  (`system`, `executeQuery`) — and prove that no sanitiser sits in between.
- Query structure: "every method over 200 lines", "every empty catch block".
- Export the graph to Neo4j, GraphML or DOT for other tooling.
- Run and write reusable scans over a whole codebase.

---

## Learning path

| # | Section | What you learn |
|---|---|---|
| 00 | [Setup](00-setup/) | Docker, helper scripts, sample code, first query |
| 01 | [Code Property Graphs](01-cpg-concepts/) | AST, CFG, PDG, and the node/edge model |
| 02 | [Importing code](02-importing/) | `importCode`, workspaces, CPG lifecycle |
| 03 | [The shell](03-shell/) | Interactive shell, `help`, completion, `.l` and friends |
| 04 | [Node types](04-node-types/) | `method`, `call`, `literal`, `identifier`, `typeDecl`, … |
| 05 | [Traversals](05-traversals/) | `ast`, `caller`/`callee`, `filter`, `where`, `repeat` |
| 06 | [Syntax-tree queries](06-syntax-tree/) | Structural pattern matching |
| 07 | [Control flow](07-control-flow/) | `cfgNext`, `dominatedBy`, `controlledBy` |
| 08 | [Data flow](08-data-flow/) | `reachableBy`, taint tracking, sources and sinks |
| 09 | [Data-flow semantics](09-semantics/) | Teaching Joern about sanitisers |
| 10 | [Scanning](10-scanning/) | `joern-scan`, the query database, writing queries |
| 11 | [Slicing](11-slicing/) | Extracting the relevant subgraph |
| 12 | [Exporting](12-exporting/) | DOT, GraphML, Neo4j, GraphSON |
| 13 | [Scripting](13-scripting/) | Non-interactive runs and automation |
| 14 | [Language frontends](14-languages/) | C/C++, Java, Python, JS, binaries |
| 15 | [Server mode](15-server/) | Joern as a service |
| 16 | [Reference](16-reference/) | Cheat sheet, troubleshooting, glossary |

Short on time: **00 → 01 → 04 → 08**. That is enough to trace a taint flow, which is
the point of the tool.

---

## Quick start

```bash
cd 00-setup
./joern.sh
```

```scala
importCode("/sample/c")
cpg.method.name.l
cpg.call.name("strcpy").l
```

Details, including the helper scripts, are in [00-setup](00-setup/).

---

## The sample code

The tutorial analyses a deliberately flawed sample in three languages, under
[`00-setup/sample/`](00-setup/sample/):

| File | Contains |
|---|---|
| `c/vuln.c` | Unbounded `strcpy`, `argv` → `system` command injection, missing bounds check — plus safe counterparts |
| `java/Service.java` | SQL injection, command injection, path traversal — plus parameterised counterparts |
| `python/app.py` | `os.system` injection, `eval`, string-built SQL — plus safe counterparts |

Each file pairs an unsafe function with a safe one, so you can check that a query
finds the real problem and *not* the correct code beside it. A query that flags both is
a query with a false positive, and you can see it immediately.

> This code exists to be analysed. It is not a library, it should not be built, and it
> should not be copied into anything.

---

## Conventions

- `./joern.sh` opens the Joern shell in the container with the sample mounted at `/sample`.
- Query results are shown as the shell actually prints them.
- CPGQL is Scala, so `.l` (or `.toList`) is what turns a lazy traversal into results —
  forgetting it is the most common beginner confusion.

## Version note

Written against the `ghcr.io/joernio/joern:nightly` image.

> Joern publishes **no version-tagged images** — the registry carries only `master` and
> `nightly`, and there is no `latest`. `docker pull ghcr.io/joernio/joern` fails.
> That means the image is a moving target: pin by digest if you need reproducibility.
> See [00-setup](00-setup/#pinning).
