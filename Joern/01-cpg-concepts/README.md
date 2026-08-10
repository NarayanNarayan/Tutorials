# 01 — Code Property Graphs

Joern's whole design follows from one idea: merge the classical program representations
into a single graph, so that a query can cross between them.

---

## 1. The three layers

### AST — abstract syntax tree

The parse tree: what the code *says*.

```c
void greet(char *name) {
    char buf[32];
    strcpy(buf, name);
}
```

```
METHOD greet
 ├── PARAM name
 └── BLOCK
      ├── LOCAL buf
      └── CALL strcpy
           ├── IDENTIFIER buf
           └── IDENTIFIER name
```

The AST answers structural questions: which functions call `strcpy`, which methods are
longer than 200 lines, which catch blocks are empty.

It cannot answer *ordering* questions, because a tree has no notion of execution.

### CFG — control flow graph

Which statement can execute after which.

```
ENTRY ──> char buf[32] ──> strcpy(buf, name) ──> EXIT
```

Branches produce forks, loops produce back edges. This answers: is this code reachable?
does this check happen *before* that use? which statements are guarded by that `if`?

It cannot tell you what *value* moved from where to where.

### PDG — program dependence graph

What depends on what — data dependence (this value came from there) and control
dependence (this executes only because that was true).

```
name ──(data)──> strcpy(buf, name)
```

This is the layer that makes taint tracking possible.

## 2. Merging them

A CPG keeps all three edge sets over one shared set of nodes:

```
        ┌──────────── CALL strcpy ────────────┐
   AST  │  arguments, enclosing method        │
   CFG  │  what runs before and after it      │
   PDG  │  where its arguments came from      │
        └─────────────────────────────────────┘
```

Because the layers share nodes, one query can hop between them: *find every call to
`system` (AST), whose argument derives from `argv` (PDG), on a path that does not pass
through `sanitize` (CFG + PDG)*.

That query is a few lines of CPGQL. Written by hand against source text, it is a
research project.

## 3. Why this beats grep

`grep -r strcpy` finds every call, including the safe ones, and misses the unsafe copy
written through a function pointer or a macro. It has no idea where arguments come from.

Joern's model gives you:

- **Precision** — "calls to `strcpy` whose second argument is attacker-controlled",
  not "the string strcpy".
- **Reachability** — flows that actually exist along some executable path.
- **Language independence** — the same query shape works on C, Java and Python,
  because the graph schema is shared.

## 4. The node model

Every CPG node has a **label** (its type) and properties. The ones you will use daily:

| Node | Represents |
|---|---|
| `METHOD` | A function or method |
| `METHOD_PARAMETER_IN` | A parameter |
| `METHOD_RETURN` | The return |
| `CALL` | A call site — including operators |
| `IDENTIFIER` | A reference to a variable |
| `LITERAL` | A constant |
| `LOCAL` | A local declaration |
| `BLOCK` | A lexical block |
| `CONTROL_STRUCTURE` | `if`, `while`, `for`, `switch` |
| `TYPE_DECL` | A class or struct declaration |
| `MEMBER` | A field |
| `FILE` | A source file |
| `NAMESPACE_BLOCK` | A namespace or package |

The one that surprises people: **operators are calls**. `a + b` is a `CALL` to
`<operator>.addition`; `x[i]` is `<operator>.indirectIndexAccess`; an assignment is
`<operator>.assignment`. This is why you can query arithmetic and indexing the same way
you query function calls, and it is why `cpg.call.l` returns far more than you expect.

## 5. The edge model

| Edge | Meaning |
|---|---|
| `AST` | Parent to child in the syntax tree |
| `CFG` | Possible execution successor |
| `REACHING_DEF` | A definition reaching a use — data dependence |
| `CDG` | Control dependence |
| `CALL` | Call site to callee |
| `REF` | A use back to its declaration |
| `EVAL_TYPE` | A node to its type |
| `CONTAINS` | Containment, e.g. file to method |

Traversal steps in CPGQL are named after these: `.ast`, `.cfgNext`, `.callee`,
`.reachableBy`.

## 6. Overlays

Joern builds the CPG in passes. The **base** CPG comes from the language frontend
(syntax and structure); further **overlays** add semantics:

| Overlay | Adds |
|---|---|
| base | AST, files, methods, types |
| controlflow | CFG edges |
| typerel | Type hierarchy |
| callgraph | Call edges between methods |
| dataflow | Reaching definitions — needed for `reachableBy` |

`importCode` applies the default overlays for you. This matters when data-flow queries
return nothing: the dataflow overlay may not have run, which is what `run.ossdataflow`
is for. See [08-data-flow](../08-data-flow/).

## 7. Where the languages differ

The graph schema is shared, but frontends vary in completeness:

| Language | Maturity |
|---|---|
| C/C++ | Most mature — the original target |
| Java / JVM bytecode | Mature |
| JavaScript / TypeScript | Good |
| Python | Usable; dynamic typing limits type and call resolution |
| Go, Kotlin, PHP, Ruby, Swift, C# | Varying |
| Binaries (via Ghidra) | Specialised |

A query that works perfectly on C may return less on Python — not because the query is
wrong, but because the frontend could not resolve a call. The tutorial uses C as the
primary target for that reason, and [14-languages](../14-languages/) shows the
differences honestly.

## 8. Vocabulary

| Term | Meaning |
|---|---|
| **CPG** | The merged graph |
| **Frontend** | Language-specific parser producing the base CPG |
| **Overlay** | A pass adding edges/nodes to an existing CPG |
| **Step** | One traversal operation, e.g. `.method` |
| **Traversal** | A chain of steps — lazy until you force it |
| **Source / Sink** | Where tainted data enters / where it must not reach |
| **Flow** | A concrete path from source to sink |
| **Semantics** | Rules describing how a function propagates taint |
| **Workspace** | Joern's on-disk store of loaded projects |

## Check yourself

1. Which layer tells you a check happens before a use?
2. Why does `cpg.call.l` return so many more results than there are function calls?
3. Why might a data-flow query return nothing on code that clearly has a flow?
4. Which single layer would you need to answer "is this value attacker-controlled"?

<details>
<summary>Answers</summary>

1. The CFG. The AST knows the check exists but not that it executes first.
2. Operators are calls — assignment, arithmetic, indexing, field access all appear as
   `CALL` nodes.
3. The dataflow overlay may not have been applied, or the frontend could not resolve
   the call. Both are covered in [08](../08-data-flow/).
4. The PDG — data dependence. But you usually want the CFG too, to confirm the path is
   executable and that no sanitiser lies on it.

</details>

**Next:** [02 — Importing code](../02-importing/)
