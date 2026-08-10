# 16 — Reference

Cheat sheet, glossary, and every trap in this tutorial.

---

## Cheat sheet

```bash
# --- stack ---------------------------------------------------------------
docker compose up -d
./joern.sh                                  # shell
./joern.sh --script /scripts/audit.sc       # run a script
docker compose exec joern joern-parse  /sample/c --output /out/c.cpg.bin
docker compose exec joern joern-export /out/c.cpg.bin --repr=ast --format=dot --out /out/dot
docker compose exec joern joern-scan   /sample/c --overwrite
docker compose exec joern joern-slice  data-flow /out/c.cpg.bin --out /out/slice.json
```

```scala
// --- import ---------------------------------------------------------------
importCode("/sample/c")            importCode.c("/sample/c")
importCode.java("/sample/java")    importCode.python("/sample/python")
importCpg("/out/c.cpg.bin")
workspace    open("c")    close("c")    delete("c")    save
run.ossdataflow                    // (re)apply the data-flow overlay

// --- node types -----------------------------------------------------------
cpg.method      cpg.call        cpg.literal      cpg.identifier
cpg.local       cpg.parameter   cpg.member       cpg.typeDecl
cpg.file        cpg.namespace   cpg.controlStructure
cpg.returns     cpg.comment     cpg.annotation   cpg.argument
cpg.assignment  cpg.tag         cpg.all

// --- execution ------------------------------------------------------------
.l  .toList   .p   .size   .head   .headOption
.toJson   .toJsonPretty   .browse   .dump

// --- filtering ------------------------------------------------------------
.name("regex")      .nameNot("regex")     .code("regex")
.filter(_.pred)     .filterNot(_.pred)
.where(_.trav)      .whereNot(_.trav)
.dedup              .sorted

// --- structure ------------------------------------------------------------
.ast   .astChildren   .astParent   .inAst
.isCall  .isLiteral  .isIdentifier  .isReturn  .isControlStructure
.method        // enclosing method
.location      // file + line
.dump          // source

// --- call graph -----------------------------------------------------------
.caller   .callee   .callIn   .argument   .argument(1)
.repeat(_.callee)(_.maxDepth(5).emit)

// --- control flow ---------------------------------------------------------
.cfgNext   .cfgPrev
.dominatedBy   .dominates   .postDominatedBy
.controlledBy  .controls

// --- data flow ------------------------------------------------------------
def src = cpg.method.name("main").parameter.name("argv")
def snk = cpg.call.name("system").argument
snk.reachableBy(src).size
snk.reachableByFlows(src).p
snk.reachableByFlows(src).passesNot(cpg.call.name("sanitize")).p

// --- introspection --------------------------------------------------------
cpg.method.help     help     cpg.metaData.language.l
```

## Common query recipes

```scala
// dangerous calls with location
cpg.call.name("strcpy|strcat|sprintf|gets|system")
   .map(c => s"${c.location.filename}:${c.lineNumber.getOrElse(0)}  ${c.code}").l

// tainted command execution
def src = cpg.method.name("main").parameter.name("argv")
cpg.call.name("system|popen|exec.*").argument.reachableByFlows(src).p

// hard-coded secrets
cpg.literal.code("\"(?i).*(password|secret|api[_-]?key|token).*\"").l

// unguarded array access
cpg.call.name("<operator>.indirectIndexAccess").filter(_.controlledBy.isEmpty).l

// format string not a literal
cpg.call.name("printf").filter(_.argument(1).isLiteral.isEmpty).l

// SQL built by concatenation
cpg.call.name("<operator>.addition")
   .where(_.argument.isLiteral.code(".*(SELECT|INSERT|UPDATE).*")).l

// methods that call a sink without calling the sanitiser
cpg.method.where(_.call.name("system")).whereNot(_.call.name("sanitize")).name.l

// transitive callers
cpg.method.name("strcpy").repeat(_.caller)(_.emit.maxDepth(5)).name.dedup.l
```

## Every trap in this tutorial

**The big one**

- **Traversals are single-use iterators.** `val src = cpg…` then two queries: the first
  returns 1, the second returns **0**, with no error. Use `def`. In security work this
  turns into "no vulnerabilities found", which is the worst way to be wrong.

**Setup**

- There is no `latest` image tag — only `master` and `nightly`. `docker pull
  ghcr.io/joernio/joern` fails.
- No version-tagged images at all, so pin by digest for reproducibility.
- The image is 5.79 GB.
- Joern is memory-hungry; raise `-Xmx` *and* Docker's memory limit.

**Querying**

- Forgetting `.l` gives you an iterator, not results.
- `cpg.call` includes operators — 85 calls in a 100-line file. Filter with
  `nameNot("<operator>.*")`.
- `.name(…)` is a **regex**: `name("str")` does not match `strcpy`.
- `.ast` is transitive; `.astChildren` is one level.
- Unbounded `repeat` on a cyclic call graph will not terminate on its own.

**Data flow**

- `sink.reachableBy(source)` — sink first.
- Sanitisers are not understood by default, so safe code is flagged too. The sample's
  `ping_host_safe` reports a flow exactly like the unsafe version.
- If flows come back empty: consumed `val`, missing overlay (`run.ossdataflow`),
  unresolved call, or an empty source/sink. Test each half alone.

**Tooling**

- `joern-scan` reported **no findings** on this tutorial's sample, even at
  `--min-score 0`, despite relevant queries existing in its database. Verify it engages
  with your codebase before relying on it.
- Server mode is remote code execution. Do not expose it.

## Glossary

| Term | Meaning |
|---|---|
| **CPG** | Code Property Graph — AST + CFG + PDG in one graph |
| **AST** | Abstract syntax tree — structure |
| **CFG** | Control flow graph — execution order |
| **PDG** | Program dependence graph — data and control dependence |
| **CDG** | Control dependence subgraph of the PDG |
| **DDG** | Data dependence subgraph of the PDG |
| **Frontend** | Language-specific parser producing the base CPG |
| **Overlay** | A pass adding nodes/edges to an existing CPG |
| **Step** | One traversal operation |
| **Source / Sink** | Where untrusted data enters / must not reach |
| **Flow** | A concrete source-to-sink path |
| **Semantics** | Rules for how a function propagates taint |
| **Slice** | The subgraph relevant to one point of interest |
| **Workspace** | Joern's on-disk project store |

## Troubleshooting

| Symptom | Check |
|---|---|
| Query returns nothing | `.l` present? `val` reused? Source/sink non-empty? |
| Data flow empty | `run.ossdataflow`; are calls resolved? |
| `latest: not found` | Use `:nightly`. |
| Killed during import | Heap and Docker memory. Parse with `joern-parse` separately. |
| Only `<unknown>` files | Frontend found no source at that path. |
| Too many results | Filter operators; narrow the source. |
| Safe code flagged | Expected — see [09-semantics](../09-semantics/). |
| Slow repeated runs | Parse once to `.bin`, then `importCpg`. |

## Further reading

- Documentation — <https://docs.joern.io/>
- Source — <https://github.com/joernio/joern>
- CPG specification — <https://cpg.joern.io/>
- The original CPG paper — Yamaguchi et al., *Modeling and Discovering Vulnerabilities
  with Code Property Graphs* (IEEE S&P 2014)

When docs and tool disagree, ask the tool:

```scala
cpg.method.help
cpg.call.help
help
```

**Back to:** [tutorial index](../README.md)
