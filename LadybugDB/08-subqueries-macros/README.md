# 08 — Subqueries & macros

Two features for factoring queries: subqueries for existence and counting, and macros
for reusable expressions.

---

## 1. What is supported

LadybugDB supports exactly **two** subquery forms:

| Form | Purpose |
|---|---|
| `EXISTS { … }` | Does at least one match exist? |
| `COUNT { … }` | How many matches? |

Neo4j's general `CALL { … }` subquery is **not supported**. `CALL` here invokes
procedures only.

## 2. EXISTS

```cypher
MATCH (k:Package)
WHERE EXISTS { MATCH (k)-[:DependsOn]->(:Package {name: 'core-utils'}) }
RETURN count(*) AS direct_dependents;
```
```
┌───────────────────┐
│ direct_dependents │
├───────────────────┤
│ 8                 │
└───────────────────┘
```

Negate it for "nothing points here":

```cypher
MATCH (k:Package)
WHERE NOT EXISTS { MATCH ()-[:DependsOn]->(k) }
RETURN k.name ORDER BY k.name;
```
```
┌───────────────┐
│ k.name        │
├───────────────┤
│ auth-guard    │
│ cache-store   │
│ cli-kit       │
│ ml-toolkit    │
│ orm-lite      │
│ test-runner   │
│ viz-plot      │
│ web-framework │
└───────────────┘
```

Those are the packages nothing depends on — the leaves of the dependency graph, i.e.
the applications rather than the libraries.

Variables from the outer query (`k`) are visible inside the braces. That correlation is
the whole point.

`EXISTS` stops at the first match, so it is cheaper than counting when you only need a
yes or no.

## 3. COUNT

```cypher
MATCH (p:Person)
RETURN p.name, COUNT { MATCH (p)-[:ContributesTo]->(:Package) } AS pkgs
ORDER BY pkgs DESC, p.name LIMIT 3;
```
```
┌────────────┬───────┐
│ p.name     │ pkgs  │
├────────────┼───────┤
│ Ada Reyes  │ 3     │
│ Chen Wei   │ 3     │
│ Fay Ndlovu │ 3     │
└────────────┴───────┘
```

`COUNT { … }` in the `RETURN` avoids the `MATCH … WITH … count()` dance and keeps rows
that would otherwise be dropped by an inner join.

Compare — this aggregation loses people with no contributions:

```cypher
MATCH (p:Person)-[:ContributesTo]->(k:Package)
RETURN p.name, count(*) AS pkgs;          -- only contributors appear
```

while the `COUNT { }` version returns all ten people, with `0` where appropriate.

## 4. Macros

`CREATE MACRO` defines a reusable **scalar expression**.

```cypher
CREATE MACRO popularity(downloads, stars) AS downloads / 1000 + stars * 10;

MATCH (k:Package)
RETURN k.name, popularity(k.downloads, k.stars) AS score
ORDER BY score DESC LIMIT 3;
```
```
┌────────────┬────────┐
│ k.name     │ score  │
├────────────┼────────┤
│ ml-toolkit │ 318100 │
│ data-frame │ 253600 │
│ core-utils │ 219800 │
└────────────┴────────┘
```

Default arguments use `:=`:

```cypher
CREATE MACRO scaled(x, factor := 2) AS x * factor;
RETURN scaled(21) AS default_arg, scaled(21, 3) AS explicit_arg;
```
```
┌─────────────┬──────────────┐
│ default_arg │ explicit_arg │
├─────────────┼──────────────┤
│ 42          │ 63           │
└─────────────┴──────────────┘
```

> ### Macros are expressions, not queries
> A macro body is an **expression**. It cannot contain `MATCH`, `WITH` or `RETURN`:
>
> ```cypher
> CREATE MACRO busy_person(threshold) AS
>   (MATCH (p:Person)-[c:ContributesTo]->() WITH p, sum(c.commits) AS t
>    WHERE t > threshold RETURN count(*));
> -- Parser exception: Invalid input <(MATCH (p:Person>:
> --   expected rule oC_ComparisonExpression
> ```
>
> Macros are the equivalent of a SQL scalar function, not a view. For reusable
> *queries*, keep them in `.cypher` files, or build them in client code.

Macros persist in the database and appear in `CALL show_functions()`. Names are
upper-cased internally — `CREATE MACRO scaled` reports `Macro: SCALED has been created.`

## 5. Choosing between them

| Need | Use |
|---|---|
| "Does a match exist?" | `EXISTS { }` |
| "How many matches, per outer row?" | `COUNT { }` |
| A reusable calculation | `CREATE MACRO` |
| A reusable multi-clause query | A `.cypher` file or client code |
| Neo4j-style `CALL { }` | Not available; restructure with `WITH` |

## Exercises

1. People who contribute to a package their employer sponsors.
2. Each company with the number of packages it sponsors, including zeros.
3. A macro `commit_rate(commits, days)` guarding against divide-by-zero.
4. Why does `COUNT { }` keep rows an aggregation would drop?

<details>
<summary>Answers</summary>

1. ```cypher
   MATCH (p:Person)-[:WorksAt]->(c:Company)
   WHERE EXISTS { MATCH (p)-[:ContributesTo]->(k:Package)<-[:Sponsors]-(c) }
   RETURN p.name, c.name;
   ```
2. ```cypher
   MATCH (c:Company)
   RETURN c.name, COUNT { MATCH (c)-[:Sponsors]->(:Package) } AS sponsored
   ORDER BY sponsored DESC;
   ```
3. `CREATE MACRO commit_rate(commits, days) AS CASE WHEN days = 0 THEN 0 ELSE commits / days END;`
4. Because it is evaluated per outer row rather than joining. `MATCH (p)-[:R]->(x)`
   drops any `p` with no `x`; `COUNT { }` returns `0` for it.

</details>

**Next:** [09 — Indexes & search](../09-indexes-search/)
