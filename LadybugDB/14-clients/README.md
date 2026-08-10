# 14 — Clients

LadybugDB is a library, so "the client" is just the language binding. All of them open
the same directory and speak the same Cypher; the differences are ergonomic.

The toolbox image ships the Python and Node clients — both examples here were run
against the tutorial database.

---

## Available bindings

| Language | Package | Install |
|---|---|---|
| Python | `ladybug` | `pip install ladybug` |
| Node.js | `@ladybugdb/core` | `npm install @ladybugdb/core` |
| Java | `com.ladybugdb:lbug` | Maven |
| Rust | `lbug` | `cargo add lbug` |
| Go | `github.com/LadybugDB/go-ladybug` | `go get` |
| C / C++ | — | Binaries from releases |
| Swift, Ruby, Nim | community | — |
| Browser | `ladybug-wasm` | WebAssembly |
| CLI | `lbug` | `curl -s https://install.ladybugdb.com \| bash` |

Note the naming: the **package** is `ladybug`, the **binary** and Rust crate are `lbug`,
and the Node package is scoped `@ladybugdb/core`.

> On PyPI, `ladybug` is the graph database — check `Home-page: github.com/LadybugDB/ladybug`
> if you want to be sure, since the name is close to unrelated projects.

## Python

```bash
pip install ladybug
```

```python
import ladybug

db   = ladybug.Database("/data/tutorial.lbdb")
conn = ladybug.Connection(db)

result = conn.execute("MATCH (k:Package) RETURN count(*) AS n")
print(result.get_next()[0])          # 12
```

`Database` opens the directory; `Connection` runs queries. Use `":memory:"` for a
throwaway database.

### Iterating

```python
r = conn.execute("MATCH (p:Person) RETURN p.name, p.karma ORDER BY p.karma DESC")
while r.has_next():
    print(r.get_next())

# or just iterate
for row in conn.execute("MATCH (p:Person) RETURN p.name"):
    print(row[0])
```

### Parameters

```python
r = conn.execute(
    "MATCH (p:Person) WHERE p.karma > $min RETURN p.name ORDER BY p.name",
    {"min": 900},
)
print([row[0] for row in r])
# ['Ada Reyes', 'Chen Wei', 'Fay Ndlovu']
```

Always parameterise rather than formatting strings — it is safer and lets the engine
cache the plan. `conn.prepare()` gives you an explicit prepared statement to reuse.

### Getting data out

```python
df    = r.get_as_df()                 # pandas
pl    = r.get_as_pl()                 # polars
arrow = r.get_as_arrow()              # PyArrow
nx    = r.get_as_networkx()           # NetworkX
pyg   = r.get_as_torch_geometric()    # PyTorch Geometric
```

```python
df = conn.execute(
    "MATCH (p:Person)-[c:ContributesTo]->(k:Package) "
    "RETURN p.name AS person, sum(c.commits) AS commits "
    "ORDER BY commits DESC LIMIT 3"
).get_as_df()
print(df.to_string(index=False))
```
```
   person  commits
 Chen Wei   6770.0
Ada Reyes   6720.0
Hana Sato   4320.0
```

`get_as_networkx()` and `get_as_torch_geometric()` are the differentiators — the graph
lands in your ML stack without a conversion layer.

Also useful: `get_column_names()`, `get_column_data_types()`, `get_num_tuples()`,
`get_execution_time()`.

### Read-only and async

```python
db = ladybug.Database("/data/tutorial.lbdb", read_only=True)
```

`ladybug.AsyncConnection` exists for asyncio applications.

Full example: [`python/example.py`](python/example.py).

## Node.js

```bash
npm install @ladybugdb/core
```

```javascript
const ladybug = require("@ladybugdb/core");

const db   = new ladybug.Database("/data/tutorial.lbdb");
const conn = new ladybug.Connection(db);

const r = await conn.query("MATCH (k:Package) RETURN count(*) AS n");
console.log((await r.getAll())[0].n);      // 12
```

The API is promise-based, and rows come back as **objects keyed by column name** rather
than as arrays:

```javascript
const stmt = await conn.prepare(
  "MATCH (p:Person) WHERE p.karma > $min RETURN p.name AS name ORDER BY name"
);
const r = await conn.execute(stmt, { min: 900 });
console.log((await r.getAll()).map((x) => x.name));
// [ 'Ada Reyes', 'Chen Wei', 'Fay Ndlovu' ]
```

Note `conn.query()` for a plain string and `conn.prepare()` + `conn.execute()` for
parameters — unlike Python, `execute` takes a prepared statement, not a string.

Full example: [`javascript/example.js`](javascript/example.js).

## CLI

```bash
./lbug.sh                      # interactive
./lbug.sh -r                   # read-only
./lbug.sh -b -s < script.cypher
echo "MATCH (n) RETURN count(*);" | ./lbug.sh -b -s
```

Shell commands start with `:` — `:help`, `:quit`, `:mode`, `:max_rows`.

Output modes are handy for scripting:

```bash
./lbug.sh -b -s -m csv  < q.cypher
./lbug.sh -b -s -m json < q.cypher
```

## Choosing

| Task | Use |
|---|---|
| Data science, ML | Python — the DataFrame and PyG exports |
| Web backend | Node.js |
| Systems / performance | Rust or C++ |
| JVM services | Java |
| Scripts and admin | CLI |
| In the browser | WASM |

## Gotchas

| Gotcha | Detail |
|---|---|
| Two `Database` objects on one directory | Don't. One `Database`, many `Connection`s. |
| Second process opening read-write | Fails — single writer. Open read-only. |
| Node `execute` with a string | It wants a prepared statement. Use `query()` for strings. |
| Building queries with f-strings | Parameterise instead. |
| Writing to an indexed table | `LOAD fts;` / `LOAD vector;` in that session first. |
| Package vs binary naming | Package `ladybug`, binary `lbug`, npm `@ladybugdb/core`. |

**Next:** [15 — Performance](../15-performance/)
