/*
 * TerminusDB JavaScript client — a tour of the API.
 *
 *   npm install @terminusdb/terminusdb-client
 *   node example.js
 *
 * Requires the seeded `admin/example` database (see ../../00-setup).
 * The write section is guarded so re-running leaves the dataset unchanged.
 */

const TerminusClient = require("@terminusdb/terminusdb-client");
const { WOQL } = TerminusClient;

const client = new TerminusClient.WOQLClient("http://localhost:6363", {
  user: "admin",
  organization: "admin",
  key: "root",
});
client.db("example");

async function main() {
  // ---- server -----------------------------------------------------------
  const info = await client.info();
  console.log("server:", info["api:info"].terminusdb.version);

  // ---- read documents ---------------------------------------------------
  const films = await client.getDocument({
    type: "Film",
    as_list: true,
    unfold: false,
  });
  console.log("films:", films.map((f) => f.title).sort().join(", "));

  const ireland = await client.getDocument({ id: "Country/Ireland" });
  console.log("one document:", JSON.stringify(ireland));

  // ---- WOQL -------------------------------------------------------------
  const q = WOQL.select(
    "v:Title",
    "v:Year",
    WOQL.order_by(
      ["v:Year", "desc"], // NOTE: direction is a [var, dir] PAIR
      WOQL.and(
        WOQL.triple("v:F", "@schema:title", "v:Title"),
        WOQL.triple("v:F", "@schema:year", "v:Year")
      )
    )
  );
  const result = await client.query(q);
  console.log("woql, newest first:");
  for (const row of result.bindings) {
    console.log(`   ${row.Year["@value"]}  ${row.Title["@value"]}`);
  }

  // ---- schema -----------------------------------------------------------
  const classes = await client.getClasses();
  console.log("classes:", classes.map((c) => c["@id"]).join(", "));

  // ---- branches and history --------------------------------------------
  const branches = await client.getBranches();
  console.log("branches:", Object.keys(branches).join(", "));

  const log = await client.getCommitsLog(0, 3);
  console.log("last commits:", log.map((c) => c.message).join(" | "));

  // ---- GraphQL (no client helper — plain fetch) -------------------------
  const gql = await fetch("http://localhost:6363/api/graphql/admin/example", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: "Basic " + Buffer.from("admin:root").toString("base64"),
    },
    body: JSON.stringify({
      query: `query { Film(orderBy: { year: DESC }, limit: 2) {
                title year cast { name } } }`,
    }),
  });
  console.log("graphql:", JSON.stringify((await gql.json()).data));

  // ---- write, then undo -------------------------------------------------
  //
  // NOTE the signatures. These take POSITIONAL arguments, not an options
  // object, and the commit author comes from client.author():
  //
  //   addDocument(json, params, dbId, message)
  //   updateDocument(json, params, dbId, message, …, create)
  //   deleteDocument(params, dbId, message)
  //
  // Passing {author, message} where dbId belongs produces the memorable
  // error "Unknown database: admin/[object Object]".
  client.author("js-example");

  await client.addDocument(
    [{ "@type": "Country", name: "Portugal" }],
    {},
    "example",
    "add Portugal"
  );
  console.log("inserted Country/Portugal");

  await client.deleteDocument(
    { id: "Country/Portugal" },
    "example",
    "remove Portugal"
  );
  console.log("deleted Country/Portugal — dataset unchanged");
}

main().catch((e) => {
  console.error("ERROR:", e.message || e);
  if (e.data) console.error(JSON.stringify(e.data).slice(0, 400));
  process.exit(1);
});
