import ladybug

db = ladybug.Database("/data/tutorial.lbdb")
conn = ladybug.Connection(db)

# plain query
r = conn.execute("MATCH (k:Package) RETURN count(*) AS n")
print("packages:", r.get_next()[0])

# prepared statement / parameters
r = conn.execute(
    "MATCH (p:Person) WHERE p.karma > $min RETURN p.name ORDER BY p.name",
    {"min": 900},
)
print("high karma:", [row[0] for row in r])

# pandas
try:
    df = conn.execute(
        "MATCH (p:Person)-[c:ContributesTo]->(k:Package) "
        "RETURN p.name AS person, sum(c.commits) AS commits ORDER BY commits DESC LIMIT 3"
    ).get_as_df()
    print("dataframe:\n", df.to_string(index=False))
except Exception as e:
    print("get_as_df failed:", e)

# arrow
try:
    tbl = conn.execute("MATCH (k:Package) RETURN k.name, k.stars").get_as_arrow()
    print("arrow rows:", tbl.num_rows, "cols:", tbl.num_columns)
except Exception as e:
    print("get_as_arrow failed:", e)

# torch/networkx style export is optional; check what's available
print("QueryResult methods:", [m for m in dir(r) if m.startswith("get_")])
