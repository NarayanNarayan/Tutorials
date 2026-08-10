# 07 — Control flow

The CFG answers ordering and guarding questions: what can run after what, and what is
protected by which condition.

---

## CFG steps

| Step | Meaning |
|---|---|
| `.cfgNext` | Possible successors |
| `.cfgPrev` | Possible predecessors |
| `.dominatedBy` | Nodes that must execute before this one |
| `.dominates` | Nodes this one must precede |
| `.postDominatedBy` / `.postDominates` | The same, backwards from the exit |
| `.controlledBy` | Conditions guarding this node |
| `.controls` | Nodes this condition guards |

```scala
cpg.method.name("greet").cfgNext.code.l
cpg.call.name("strcpy").cfgPrev.code.l
```

## controlledBy — is this use guarded?

The most useful step in the section. It answers "what conditions must hold for this
node to execute?"

```scala
cpg.method.name("read_entry_checked").ast.isReturn.controlledBy.code.l.take(3)
```
```
List(index < 0 || index >= len, index < 0 || index >= len)
```

The return inside `read_entry_checked` is controlled by the bounds check. The same query
against `read_entry` returns nothing, because there is no check — which is exactly the
bug.

That is the shape of "missing validation" queries: find a sensitive operation, then
assert that *no* condition mentioning the relevant variable controls it.

```scala
// array accesses not controlled by any condition mentioning the index
cpg.call.name("<operator>.indirectIndexAccess")
   .filter(_.controlledBy.isEmpty)
   .map(c => s"${c.method.name}: ${c.code}").l
```

## dominatedBy — ordering

Dominance is stronger than "appears earlier in the file": node A dominates B if **every**
path to B goes through A.

```scala
cpg.call.name("system").dominatedBy.isCall.name.l
```

lists the calls that must have executed before `system` — including, if present, your
sanitiser. Asserting that a check dominates a use is how you verify a guard is
unavoidable rather than merely present.

```scala
// does the sanitiser dominate this system() call?
cpg.call.name("system")
   .filter(_.dominatedBy.isCall.name("sanitize").isEmpty)
   .map(c => s"unsanitised at line ${c.lineNumber.getOrElse(0)}").l
```

## Combining with structure

"Every `if` whose body contains a dangerous call":

```scala
cpg.controlStructure.controlStructureType("IF")
   .where(_.ast.isCall.name("system|strcpy"))
   .code.l
```

"Loops containing an unbounded copy":

```scala
cpg.controlStructure.controlStructureType("FOR|WHILE")
   .where(_.ast.isCall.name("strcpy|memcpy"))
   .map(c => s"${c.method.name}:${c.lineNumber.getOrElse(0)}").l
```

## Reachability

Unreachable code, roughly:

```scala
cpg.method.internal.filter(_.caller.isEmpty).name.l
```

On the sample this returns `main` and the functions only called conditionally — a
reminder that "no caller in this CPG" means *within what was imported*, not "dead". If
you parse a library without its consumers, everything looks uncalled.

## Control flow vs data flow

They answer different questions and are strongest together:

| Question | Layer |
|---|---|
| Can this run after that? | CFG |
| Is this guarded by a check? | CFG (`controlledBy`, `dominatedBy`) |
| Where did this value come from? | PDG (`reachableBy`) |
| Is this value attacker-controlled *and* unguarded? | Both |

The last one is the real query:

```scala
def src = cpg.method.name("main").parameter.name("argv")
cpg.call.name("system").argument
   .reachableBy(src)
   .filter(_.method.ast.isControlStructure.isEmpty)   // no checks at all in that method
   .l
```

**Next:** [08 — Data flow](../08-data-flow/)
