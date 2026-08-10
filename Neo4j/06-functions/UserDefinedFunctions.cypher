// User-Defined Functions and Procedures
// Extending Cypher: APOC's custom functions, and writing your own in Java.
//
// Requires: APOC installed (the tutorial container has it)
// Writes: creates and drops custom functions/procedures registered in the
// database; creates no graph data.

// ---------------------------------------------------------------------------
// Functions vs procedures
// ---------------------------------------------------------------------------
//   FUNCTION    returns a single value; usable anywhere an expression is
//               RETURN myFunc(x), WHERE myFunc(x) > 1
//   PROCEDURE   returns a stream of rows; must be invoked with CALL
//               CALL myProc(x) YIELD a, b
//
// Both come from three places: built in, a plugin (APOC, GDS), or your own JAR.

// Example 1: What is available right now
SHOW FUNCTIONS
YIELD name, category, isBuiltIn
WHERE isBuiltIn
RETURN category, count(*) AS functions
ORDER BY functions DESC;

SHOW PROCEDURES
YIELD name
RETURN CASE
         WHEN name STARTS WITH 'apoc.' THEN 'apoc'
         WHEN name STARTS WITH 'gds.'  THEN 'gds'
         WHEN name STARTS WITH 'db.'   THEN 'db'
         WHEN name STARTS WITH 'dbms.' THEN 'dbms'
         ELSE 'other'
       END AS namespace,
       count(*) AS procedures
ORDER BY procedures DESC;

// Example 2: Look up the signature of something specific
SHOW PROCEDURES
YIELD name, signature, description
WHERE name = 'apoc.path.expandConfig'
RETURN signature, description;

SHOW FUNCTIONS
YIELD name, signature, description
WHERE name STARTS WITH 'apoc.text.lev'
RETURN name, signature;

// ---------------------------------------------------------------------------
// APOC custom functions - Cypher-defined, no Java required
// ---------------------------------------------------------------------------
// apoc.custom.* registers a named Cypher snippet as a function or procedure,
// stored in the database and surviving restarts.
//
// IMPORTANT: apoc.custom.* ships in APOC *Extended*, not APOC Core. The
// tutorial container installs Core only (NEO4J_PLUGINS: '["apoc", ...]'), so
// the examples in this section are shown but not executed. Confirm what you
// have with:
SHOW PROCEDURES YIELD name WHERE name STARTS WITH 'apoc.custom'
RETURN count(*) AS custom_procedures_available;

// To get them, download apoc-<version>-extended.jar from the APOC releases
// page into 00-setup/plugins/ (already bind-mounted to /plugins) and restart
// the container. Extended is not bundled with the official image and is not
// covered by Neo4j support, which is why it is not enabled here.
//
// Example 3: Register a scalar function.
//   CALL apoc.custom.declareFunction(
//     'profitMargin(revenue :: INTEGER, budget :: INTEGER) :: FLOAT',
//     'RETURN CASE WHEN $budget = 0 THEN null
//                  ELSE round(1.0 * ($revenue - $budget) / $revenue, 4) END AS result',
//     true,
//     'Fraction of revenue that is profit'
//   );
//
// Example 4: Use it like any other function
//   MATCH (m:Movie)
//   RETURN m.title, custom.profitMargin(m.revenue, m.budget) AS margin
//   ORDER BY margin DESC LIMIT 8;
//
// Example 5: Register a procedure - returns a stream of rows
//   CALL apoc.custom.declareProcedure(
//     'coActors(actorName :: STRING) :: (name :: STRING, sharedFilms :: INTEGER)',
//     'MATCH (p:Person {name: $actorName})-[:ACTED_IN]->(m:Movie)<-[:ACTED_IN]-(other:Person)
//      RETURN other.name AS name, count(m) AS sharedFilms
//      ORDER BY sharedFilms DESC, name',
//     'READ',
//     'Actors who share a film with the named actor'
//   );
//
// Example 6: Call it, list what is registered, remove them
//   CALL custom.coActors('Keanu Reeves') YIELD name, sharedFilms RETURN *;
//   CALL apoc.custom.list() YIELD type, name, description RETURN *;
//   CALL apoc.custom.removeFunction('profitMargin');
//   CALL apoc.custom.removeProcedure('coActors');
//
// Signatures for apoc.custom.* have changed between APOC versions. Check
// yours with SHOW PROCEDURES YIELD name, signature WHERE name STARTS WITH
// 'apoc.custom' before copying the above.

// ---------------------------------------------------------------------------
// Running a stored Cypher string - the Core alternative
// ---------------------------------------------------------------------------
// apoc.cypher.run IS in Core. It executes a Cypher string with parameters and
// returns its rows, which covers much of what a custom procedure is used for -
// without registering anything.

// Example 7: A reusable snippet, parameterized and run on demand
WITH 'RETURN CASE WHEN $budget = 0 THEN null
                  ELSE round(1.0 * ($revenue - $budget) / $revenue, 4) END AS margin' AS snippet
MATCH (m:Movie)
CALL apoc.cypher.run(snippet, {revenue: m.revenue, budget: m.budget})
YIELD value
RETURN m.title AS title, m.budget AS budget, m.revenue AS revenue,
       value.margin AS margin
ORDER BY margin DESC
LIMIT 8;

// The catch: the string is parsed on every call, so it does not get the plan
// reuse a real user-defined function would. Use it for flexibility, not for
// hot paths - for those, write a Java UDF (below).

// ---------------------------------------------------------------------------
// apoc.cypher - running Cypher from Cypher
// ---------------------------------------------------------------------------

// Example 10: Run a dynamically-built query
CALL apoc.cypher.run(
  'MATCH (m:Movie) WHERE m.released > $year RETURN count(m) AS films',
  {year: 2000}
) YIELD value
RETURN value.films AS films_after_2000;

// Example 11: Run a query per row
MATCH (g:Genre)
CALL apoc.cypher.run(
  'MATCH (m:Movie)-[:IN_GENRE]->(g:Genre) WHERE elementId(g) = $gid RETURN count(m) AS c',
  {gid: elementId(g)}
) YIELD value
RETURN g.name AS genre, value.c AS films
ORDER BY films DESC;

// Prefer a plain CALL subquery over apoc.cypher.run when the query is static -
// it is planned once instead of parsed per row.

// Example 12: Conditional execution - the closest thing Cypher has to if/else
MATCH (m:Movie {title: 'The Matrix'})
CALL apoc.do.when(
  m.revenue > m.budget,
  'RETURN "profitable" AS verdict',
  'RETURN "loss-making" AS verdict',
  {m: m}
) YIELD value
RETURN m.title, value.verdict;

// Example 13: A multi-branch case
MATCH (m:Movie)
CALL apoc.case([
  m.runtime >= 150, 'RETURN "epic" AS band',
  m.runtime >= 120, 'RETURN "long" AS band',
  m.runtime >= 100, 'RETURN "standard" AS band'
], 'RETURN "short" AS band', {m: m}) YIELD value
RETURN m.title, m.runtime, value.band
ORDER BY m.runtime DESC
LIMIT 8;

// ---------------------------------------------------------------------------
// Writing a Java user-defined function
// ---------------------------------------------------------------------------
// For anything performance-sensitive or genuinely algorithmic, write Java.
// The dependency is `org.neo4j:neo4j` (provided scope) plus
// `org.neo4j.procedure:neo4j-procedure-api`.
//
//   package com.example;
//
//   import org.neo4j.procedure.Description;
//   import org.neo4j.procedure.Name;
//   import org.neo4j.procedure.UserFunction;
//
//   public class TextFunctions {
//       @UserFunction("example.initials")
//       @Description("example.initials('Ada Lovelace') - returns 'AL'")
//       public String initials(@Name("name") String name) {
//           if (name == null) return null;
//           StringBuilder sb = new StringBuilder();
//           for (String part : name.trim().split("\\s+")) {
//               if (!part.isEmpty()) sb.append(Character.toUpperCase(part.charAt(0)));
//           }
//           return sb.toString();
//       }
//   }
//
// A procedure looks similar but returns a Stream of a record class:
//
//   public class GraphProcedures {
//       @Context public Transaction tx;
//
//       @Procedure(name = "example.hubs", mode = Mode.READ)
//       @Description("example.hubs(limit) - highest-degree nodes")
//       public Stream<HubResult> hubs(@Name("limit") long limit) {
//           return tx.execute(
//               "MATCH (n) RETURN n, COUNT { (n)--() } AS d ORDER BY d DESC LIMIT $l",
//               Map.of("l", limit))
//             .stream()
//             .map(row -> new HubResult((Node) row.get("n"), (Long) row.get("d")));
//       }
//
//       public static class HubResult {
//           public Node node;
//           public Long degree;
//           public HubResult(Node node, Long degree) { this.node = node; this.degree = degree; }
//       }
//   }
//
// Modes: READ, WRITE, SCHEMA, DBMS - declared so the server can enforce them.

// ---------------------------------------------------------------------------
// Deploying a custom JAR to the tutorial container
// ---------------------------------------------------------------------------
//   1. mvn package                     (produces target/my-procs-1.0.jar)
//   2. cp target/my-procs-1.0.jar Neo4j/00-setup/plugins/
//   3. Add the namespace to docker-compose.yml so it is callable:
//        NEO4J_dbms_security_procedures_unrestricted: "apoc.*,gds.*,example.*"
//        NEO4J_dbms_security_procedures_allowlist:    "apoc.*,gds.*,example.*"
//   4. docker compose restart neo4j
//   5. Verify:
//        SHOW FUNCTIONS YIELD name WHERE name STARTS WITH 'example.' RETURN name;

// ---------------------------------------------------------------------------
// Security
// ---------------------------------------------------------------------------
// Two settings control what can be called:
//
//   dbms.security.procedures.allowlist     what is callable at all
//   dbms.security.procedures.unrestricted  what may bypass the security sandbox
//                                          (filesystem, threads, network)
//
// `unrestricted` is powerful - anything listed there runs with the database
// process's own privileges. In production, list only the specific namespaces
// you need rather than `apoc.*`.

// Example 14: What the running instance permits
SHOW SETTINGS
YIELD name, value
WHERE name CONTAINS 'procedures'
RETURN name, value;

// Example 15: Grant EXECUTE on a namespace to a role (Enterprise only)
//   GRANT EXECUTE PROCEDURE apoc.path.* ON DBMS TO analyst;
//   GRANT EXECUTE FUNCTION apoc.text.* ON DBMS TO analyst;
//   DENY  EXECUTE PROCEDURE apoc.trigger.* ON DBMS TO analyst;
