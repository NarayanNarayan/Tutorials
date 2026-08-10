/*
 * Every WOQL query from 04-woql/README.md, runnable.
 *
 *   npm install @terminusdb/terminusdb-client
 *   node examples.js            # run all
 *   node examples.js 8          # run only example 8
 *
 * Requires the seeded `admin/example` database (see ../00-setup).
 * All examples are read-only except the last, which is commented out.
 */

const TerminusClient = require("@terminusdb/terminusdb-client");
const { WOQL } = TerminusClient;

const client = new TerminusClient.WOQLClient("http://localhost:6363", {
  user: "admin",
  organization: "admin",
  key: "root",
});
client.db("example");

const titleYear = WOQL.and(
  WOQL.triple("v:F", "@schema:title", "v:Title"),
  WOQL.triple("v:F", "@schema:year", "v:Y")
);

const examples = [
  ["Every title", WOQL.triple("v:F", "@schema:title", "v:Title")],

  ["Films with their year",
    WOQL.and(WOQL.isa("v:F", "@schema:Film"),
             WOQL.triple("v:F", "@schema:year", "v:Y"))],

  ["Whole documents with read_document",
    WOQL.and(WOQL.isa("v:V", "@schema:Venue"),
             WOQL.read_document("v:V", "v:Doc"))],

  ["Films released after 2020",
    WOQL.and(WOQL.triple("v:F", "@schema:year", "v:Y"),
             WOQL.greater("v:Y", 2020))],

  ["Newest three films (note the [var, direction] pair)",
    WOQL.limit(3,
      WOQL.select("v:Title", "v:Y",
        WOQL.order_by(["v:Y", "desc"], titleYear)))],

  ["Titles grouped by genre",
    WOQL.group_by("v:G", "v:Title", "v:Titles",
      WOQL.and(WOQL.triple("v:F", "@schema:genre", "v:G"),
               WOQL.triple("v:F", "@schema:title", "v:Title")))],

  ["How many films",
    WOQL.count("v:N", WOQL.triple("v:F", "@schema:title", "v:T"))],

  ["Film -> cast, with the path that was walked",
    WOQL.path("v:F", "@schema:cast", "v:P", "v:Path")],

  ["Optional budget (a left join)",
    WOQL.and(WOQL.triple("v:F", "@schema:title", "v:T"),
             WOQL.opt(WOQL.triple("v:F", "@schema:budget", "v:B")))],

  ["Films with NO budget recorded",
    WOQL.and(WOQL.triple("v:F", "@schema:title", "v:T"),
             WOQL.not(WOQL.triple("v:F", "@schema:budget", "v:B")))],

  ["Arithmetic inside eval",
    WOQL.and(WOQL.triple("v:F", "@schema:year", "v:Y"),
             WOQL.eval(WOQL.plus("v:Y", 1), "v:Next"))],

  ["Uppercase titles",
    WOQL.and(WOQL.triple("v:F", "@schema:title", "v:T"),
             WOQL.upper("v:T", "v:U"))],

  ["Regex match on the title",
    WOQL.and(WOQL.triple("v:F", "@schema:title", "v:T"),
             WOQL.re(".*Tide.*", "v:T", "v:M"))],

  ["Distinct genres (select is REQUIRED for distinct to dedupe)",
    WOQL.select("v:G",
      WOQL.distinct("v:G", WOQL.triple("v:F", "@schema:genre", "v:G")))],

  ["Total of all ratings",
    WOQL.and(
      WOQL.group_by("v:All", "v:R", "v:Ratings",
        WOQL.triple("v:Rev", "@schema:rating", "v:R")),
      WOQL.sum("v:Ratings", "v:Total"))],

  ["Cast year to a string",
    WOQL.and(WOQL.triple("v:F", "@schema:year", "v:Y"),
             WOQL.typecast("v:Y", "xsd:string", "v:S"))],

  ["Query the SCHEMA graph with quad",
    WOQL.limit(10, WOQL.quad("v:C", "rdf:type", "v:T", "schema"))],

  ["Triples in the database",
    WOQL.triple_count("admin/example", "v:N")],

  ["Size of the database in bytes",
    WOQL.size("admin/example", "v:S")],

  ["Co-stars: back up a cast edge, then down another",
    WOQL.limit(10,
      WOQL.path("v:P1", "<@schema:cast,@schema:cast", "v:P2", "v:Path"))],
];

// A write. Uncomment to run it — it creates a commit.
//
// const giveMissingBudgetsZero = WOQL.and(
//   WOQL.isa("v:F", "@schema:Film"),
//   WOQL.not(WOQL.triple("v:F", "@schema:budget", "v:B")),
//   WOQL.add_triple("v:F", "@schema:budget", WOQL.literal(0, "xsd:decimal"))
// );

async function main() {
  const only = process.argv[2] ? parseInt(process.argv[2], 10) : null;

  for (let i = 0; i < examples.length; i++) {
    const n = i + 1;
    if (only && only !== n) continue;
    const [label, query] = examples[i];
    try {
      const result = await client.query(query);
      const rows = result.bindings || [];
      console.log(`\n${n}. ${label}  —  ${rows.length} row(s)`);
      console.log(JSON.stringify(rows.slice(0, 5), null, 1));
      if (rows.length > 5) console.log(`   … ${rows.length - 5} more`);
    } catch (e) {
      console.log(`\n${n}. ${label}  —  ERROR`);
      console.log("   " + (e.message || e).toString().slice(0, 300));
    }
  }
}

main().catch((e) => console.error(e));
