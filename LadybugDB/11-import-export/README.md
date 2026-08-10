# 11 — Import & export

LadybugDB is unusually good at moving data in and out — it reads and writes CSV,
Parquet, JSON and NumPy natively, and can scan files without importing them at all.

The container mounts `../00-setup/data` at `/data`, and `/tmp` inside the container is
handy for scratch files.

---

## 1. LOAD FROM — scan without importing

`LOAD FROM` reads a file as rows, like a table, without creating anything:

```cypher
LOAD FROM '/tmp/pkgs.csv' RETURN count(*) AS csv_rows;
LOAD FROM '/tmp/pkgs.parquet' RETURN count(*) AS parquet_rows;
```
```
┌──────────┐        ┌──────────────┐
│ csv_rows │        │ parquet_rows │
├──────────┤        ├──────────────┤
│ 12       │        │ 12           │
└──────────┘        └──────────────┘
```

This is Neo4j's `LOAD CSV FROM`, renamed because it is not CSV-specific.

Explore before committing to a schema:

```cypher
LOAD FROM '/data/extra-people.csv' RETURN * LIMIT 5;
```

Filter and transform as you scan:

```cypher
LOAD FROM '/data/extra-people.csv'
WHERE name STARTS WITH 'G'
RETURN name, birthDate;
```

Options go in a trailing parenthesis:

```cypher
LOAD FROM '/data/f.csv' (header = true, delim = ',') RETURN *;
```

## 2. COPY FROM — bulk load

`COPY` is the fast path: it writes straight into a table's storage.

```cypher
COPY Package FROM '/data/packages.csv';
COPY Package FROM '/data/packages.parquet';
COPY ContributesTo FROM '/data/contribs.csv';
```

The report includes duplicates it skipped:

```
┌──────────────────────────────┬────────────────────────────┬───────────────────────┐
│ result                       │ skipped_duplicate_pk_count │ skipped_duplicate_pks │
├──────────────────────────────┼────────────────────────────┼───────────────────────┤
│ 2 tuples have been copied... │ 0                          │ []                    │
└──────────────────────────────┴────────────────────────────┴───────────────────────┘
```

**`COPY` skips duplicate primary keys instead of failing.** Read that column, or a
partial load will pass silently.

### Order matters

1. Create the schema.
2. `COPY` node tables.
3. `COPY` relationship tables.

Relationship files reference the endpoints' primary keys:

```csv
from,to,commits,since
Ada Reyes,core-utils,4210,2014-01-15
```

### COPY FROM a query

The source can be a subquery, which is how you import from an attached database or
transform on the way in:

```cypher
COPY Rating FROM (LOAD FROM ext.ratings RETURN pkg, score);
```
```
┌──────────┐
│ imported │
├──────────┤
│ 3        │
└──────────┘
```

## 3. COPY TO — export

```cypher
COPY (MATCH (k:Package) RETURN k.name, k.language, k.downloads) TO '/tmp/pkgs.csv';
COPY (MATCH (k:Package) RETURN k.name, k.language, k.downloads) TO '/tmp/pkgs.parquet';
COPY (MATCH (k:Package) RETURN k.name AS name, k.stars AS stars) TO '/tmp/pkgs.json';
```

The format is chosen by file extension. Any query works, so export exactly the shape
you want:

```cypher
COPY (
  MATCH (p:Person)-[c:ContributesTo]->(k:Package)
  RETURN p.name AS person, k.name AS package, c.commits AS commits
  ORDER BY commits DESC
) TO '/data/contributions.csv';
```

Write to `/data` to get files onto your machine — `/tmp` disappears with the container.

Parquet is the right choice for anything large or destined for another analytical tool:
typed, compressed, and read directly by DuckDB, pandas and Arrow.

## 4. JSON

```cypher
INSTALL json; LOAD json;
COPY (MATCH (k:Package) RETURN k.name, k.stars) TO '/data/pkgs.json';
LOAD FROM '/data/pkgs.json' RETURN * LIMIT 3;
```

The extension also adds a `JSON` column type for genuinely variable-shaped data.

## 5. DataFrames and NumPy

From Python, skip files entirely — scan a DataFrame directly:

```python
import ladybug, pandas as pd

db, conn = ladybug.Database("/data/tutorial.lbdb"), None
conn = ladybug.Connection(db)

df = pd.DataFrame({"name": ["zig-tools"], "language": ["Zig"], "downloads": [1000]})
conn.execute("COPY Package FROM df")     # the local variable is visible to the query
```

Going the other way:

```python
df    = conn.execute("MATCH (k:Package) RETURN k.name, k.stars").get_as_df()
arrow = conn.execute("MATCH (k:Package) RETURN k.name, k.stars").get_as_arrow()
pl    = conn.execute("MATCH (k:Package) RETURN k.name").get_as_pl()          # polars
nx    = conn.execute("MATCH (a)-[e]->(b) RETURN *").get_as_networkx()
pyg   = conn.execute("MATCH (a)-[e]->(b) RETURN *").get_as_torch_geometric()
```

Those last two are the reason people reach for LadybugDB in ML pipelines: the graph
lands in NetworkX or PyTorch Geometric without a manual conversion step.

`COPY … FROM` also accepts NumPy `.npy` files, which suits embedding matrices.

## 6. Whole-database export

```cypher
EXPORT DATABASE '/data/dump' (format="csv");
IMPORT DATABASE '/data/dump';
```

`EXPORT` writes the schema plus every table's data; `IMPORT` rebuilds into an empty
database. The output directory is self-describing:

```
Company.csv                        Person.csv
ContributesTo_Person_Package.csv   Sponsors_Company_Package.csv
DependsOn_Package_Package.csv      Sponsors_Company_Person.csv
Package.csv                        WorksAt_Person_Company.csv
schema.cypher                      copy.cypher                  index.cypher
```

Note the generated `schema.cypher` and `copy.cypher` — an `IMPORT` is really just
replaying those. Relationship files are named `<Rel>_<From>_<To>`, one per FROM–TO pair,
which is why `Sponsors` produces two.

This is the portable, version-tolerant backup; copying the `.lbdb` directory is faster
but tied to the storage format.

> ### `EXPORT DATABASE` defaults to Parquet, which cannot hold DECIMAL
> Without a `format` option, export writes Parquet and dies partway through on any
> `DECIMAL` column:
>
> ```cypher
> EXPORT DATABASE '/tmp/dump';
> -- Runtime exception: Writing a column with type: DECIMAL to parquet is not supported.
> ```
>
> Worse, it has already written some files by then, so you are left with a **partial
> export that looks like a backup**. The tutorial schema hits this via
> `Sponsors.amount DECIMAL(10,2)`.
>
> Pass `(format="csv")` and it succeeds. Check the exit message, not just the presence
> of files.

## 7. Choosing a method

| Need | Use |
|---|---|
| Bulk load a file | `COPY … FROM` |
| Peek at a file first | `LOAD FROM … LIMIT 10` |
| Transform while importing | `COPY … FROM (LOAD FROM … RETURN …)` |
| Export for another tool | `COPY … TO '…parquet'` |
| Export for a human | `COPY … TO '…csv'` |
| Move a whole database | `EXPORT DATABASE` / `IMPORT DATABASE` |
| Fast local snapshot | Copy the `.lbdb` directory while stopped |
| Python round trip | `get_as_df()` / `COPY FROM df` |

## 8. Gotchas

| Gotcha | Detail |
|---|---|
| Duplicate keys on `COPY` | Skipped silently. Check `skipped_duplicate_pk_count`. |
| Edges before nodes | Fails. Load node tables first. |
| Files in `/tmp` | Inside the container; lost on rebuild. Use `/data`. |
| CSV types | Everything arrives as text unless the target column types it. |
| `LOAD CSV FROM` | Renamed to `LOAD FROM`. |
| Writes to an indexed table | Need `LOAD fts;` / `LOAD vector;` first. |
| `EXPORT DATABASE` with `DECIMAL` | Fails mid-export in the default Parquet format. Use `(format="csv")`. |

**Next:** [12 — External databases](../12-external-databases/)
