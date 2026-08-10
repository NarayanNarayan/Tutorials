const ladybug = require("@ladybugdb/core");

(async () => {
  const db = new ladybug.Database("/data/tutorial.lbdb");
  const conn = new ladybug.Connection(db);

  const r1 = await conn.query("MATCH (k:Package) RETURN count(*) AS n");
  console.log("packages:", (await r1.getAll())[0].n);

  const stmt = await conn.prepare(
    "MATCH (p:Person) WHERE p.karma > $min RETURN p.name AS name ORDER BY name"
  );
  const r2 = await conn.execute(stmt, { min: 900 });
  console.log("high karma:", (await r2.getAll()).map((x) => x.name));

  const r3 = await conn.query(
    "MATCH (a:Package {name:'web-framework'})-[:DependsOn*1..3]->(b:Package) RETURN DISTINCT b.name AS dep ORDER BY dep"
  );
  console.log("deps:", (await r3.getAll()).map((x) => x.dep));
})().catch((e) => {
  console.error("ERROR:", e.message || e);
  process.exit(1);
});
