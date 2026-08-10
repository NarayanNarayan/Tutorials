/*
 * Neo4j Java driver - a complete tour.
 *
 * Maven:
 *   <dependency>
 *     <groupId>org.neo4j.driver</groupId>
 *     <artifactId>neo4j-java-driver</artifactId>
 *     <version>5.26.0</version>
 *   </dependency>
 *
 * Gradle:
 *   implementation 'org.neo4j.driver:neo4j-java-driver:5.26.0'
 *
 * Run (with the tutorial container up and SampleDataset.cypher loaded):
 *   mvn compile exec:java -Dexec.mainClass=JavaExample
 *
 * Build tools are the sane path here because the driver has transitive
 * dependencies - Netty and reactive-streams. A classpath holding only
 * neo4j-java-driver.jar compiles but dies at runtime with
 * NoClassDefFoundError: io/netty/util/internal/logging/InternalLoggerFactory.
 *
 * To run it without Maven you need the driver plus reactive-streams and six
 * Netty modules (common, buffer, transport, resolver, codec, handler):
 *   java -cp "neo4j-java-driver-5.26.0.jar:reactive-streams-1.0.4.jar:netty-*.jar" JavaExample.java
 * Use ';' instead of ':' as the classpath separator on Windows. Note that
 * io.netty:netty-all is an empty aggregator in current versions - the
 * individual modules are what you need.
 *
 * Environment overrides: NEO4J_URI, NEO4J_USER, NEO4J_PASSWORD
 */

import org.neo4j.driver.AuthTokens;
import org.neo4j.driver.Config;
import org.neo4j.driver.Driver;
import org.neo4j.driver.GraphDatabase;
import org.neo4j.driver.QueryConfig;
import org.neo4j.driver.Record;
import org.neo4j.driver.Result;
import org.neo4j.driver.Session;
import org.neo4j.driver.SessionConfig;
import org.neo4j.driver.Transaction;
import org.neo4j.driver.Value;
import org.neo4j.driver.Values;
import org.neo4j.driver.exceptions.ClientException;
import org.neo4j.driver.exceptions.ServiceUnavailableException;
import org.neo4j.driver.summary.ResultSummary;
import org.neo4j.driver.summary.SummaryCounters;
import org.neo4j.driver.types.Node;
import org.neo4j.driver.types.Relationship;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class JavaExample implements AutoCloseable {

    private static final String URI =
            System.getenv().getOrDefault("NEO4J_URI", "bolt://localhost:7687");
    private static final String USER =
            System.getenv().getOrDefault("NEO4J_USER", "neo4j");
    private static final String PASSWORD =
            System.getenv().getOrDefault("NEO4J_PASSWORD", "tutorialpass");
    private static final String DATABASE =
            System.getenv().getOrDefault("NEO4J_DATABASE", "neo4j");

    private final Driver driver;

    // -----------------------------------------------------------------------
    // Connecting
    // -----------------------------------------------------------------------
    // One Driver per application. It is thread-safe, owns a connection pool,
    // and should be closed on shutdown. Creating one per request is the
    // classic performance mistake.
    //
    // URI schemes: bolt://, bolt+s://, bolt+ssc://, neo4j://, neo4j+s://
    public JavaExample() {
        Config config = Config.builder()
                .withMaxConnectionPoolSize(50)
                .withConnectionAcquisitionTimeout(60, java.util.concurrent.TimeUnit.SECONDS)
                .withMaxTransactionRetryTime(30, java.util.concurrent.TimeUnit.SECONDS)
                .build();
        this.driver = GraphDatabase.driver(URI, AuthTokens.basic(USER, PASSWORD), config);
    }

    @Override
    public void close() {
        driver.close();
    }

    // -----------------------------------------------------------------------
    // 1. The simple path: executableQuery
    // -----------------------------------------------------------------------
    // Added in driver 5.8. Handles the session, transaction, and retries.
    void simpleQuery() {
        var result = driver.executableQuery("""
                        MATCH (m:Movie)<-[:ACTED_IN]-(p:Person)
                        WHERE m.released = $year
                        RETURN m.title AS title, collect(p.name) AS cast
                        ORDER BY title
                        """)
                .withParameters(Map.of("year", 1999))
                .withConfig(QueryConfig.builder().withDatabase(DATABASE).build())
                .execute();

        System.out.printf("%n[1] %d film(s) from 1999%n", result.records().size());
        for (Record record : result.records()) {
            List<String> cast = record.get("cast").asList(Value::asString);
            System.out.printf("    %s: %s%n", record.get("title").asString(), String.join(", ", cast));
        }
        System.out.printf("    query ran in %d ms%n",
                result.summary().resultAvailableAfter(java.util.concurrent.TimeUnit.MILLISECONDS));
    }

    // -----------------------------------------------------------------------
    // 2. Parameters
    // -----------------------------------------------------------------------
    // Always parameterize: plan-cache reuse plus injection safety.
    void parameters() {
        var result = driver.executableQuery("""
                        MATCH (m:Movie)
                        WHERE m.released >= $minYear AND m.title IN $titles
                        RETURN m.title AS title, m.released AS year
                        ORDER BY year
                        """)
                .withParameters(Map.of(
                        "minYear", 1995,
                        "titles", List.of("The Matrix", "Apollo 13", "Cast Away", "Top Gun")))
                .withConfig(QueryConfig.builder().withDatabase(DATABASE).build())
                .execute();

        System.out.println("\n[2] parameterized");
        result.records().forEach(r ->
                System.out.printf("    %s (%d)%n", r.get("title").asString(), r.get("year").asInt()));

        // A whole batch as one parameter - one round trip for many rows.
        List<Map<String, Object>> rows = List.of(
                Map.of("name", "java-one", "score", 1),
                Map.of("name", "java-two", "score", 2),
                Map.of("name", "java-three", "score", 3));

        var write = driver.executableQuery("""
                        UNWIND $rows AS row
                        MERGE (d:JavaDemo {name: row.name})
                          ON CREATE SET d.score = row.score
                        """)
                .withParameters(Map.of("rows", rows))
                .withConfig(QueryConfig.builder().withDatabase(DATABASE).build())
                .execute();

        System.out.printf("    created %d node(s) in one round trip%n",
                write.summary().counters().nodesCreated());
    }

    // -----------------------------------------------------------------------
    // 3. Sessions and managed transactions
    // -----------------------------------------------------------------------
    // executeWrite/executeRead retry automatically on transient errors, so the
    // lambda may run MORE THAN ONCE - it must be idempotent.
    void managedTransactions() {
        try (Session session = driver.session(SessionConfig.forDatabase(DATABASE))) {

            session.executeWrite(tx -> {
                tx.run("""
                        MERGE (u:User {name: $user})
                        WITH u
                        MATCH (m:Movie {title: $title})
                        MERGE (u)-[r:RATED]->(m)
                          SET r.stars = $stars, r.at = datetime()
                        """, Values.parameters("user", "javademo", "title", "The Matrix", "stars", 5));
                return null;
            });

            List<Map<String, Object>> top = session.executeRead(tx -> {
                Result result = tx.run("""
                        MATCH (u:User)-[r:RATED]->(m:Movie)
                        RETURN m.title AS title, avg(r.stars) AS avgStars, count(r) AS votes
                        ORDER BY avgStars DESC, votes DESC
                        LIMIT 5
                        """);
                // Materialize INSIDE the transaction - the result is invalid once it closes.
                List<Map<String, Object>> rows = new ArrayList<>();
                while (result.hasNext()) {
                    Record r = result.next();
                    Map<String, Object> row = new HashMap<>();
                    row.put("title", r.get("title").asString());
                    row.put("avgStars", r.get("avgStars").asDouble());
                    row.put("votes", r.get("votes").asLong());
                    rows.add(row);
                }
                return rows;
            });

            System.out.println("\n[3] managed transactions - top rated");
            top.forEach(row -> System.out.printf("    %s: %.2f (%d votes)%n",
                    row.get("title"), row.get("avgStars"), row.get("votes")));
        }
    }

    // -----------------------------------------------------------------------
    // 4. Explicit transactions
    // -----------------------------------------------------------------------
    // No automatic retry - you own that.
    void explicitTransaction() {
        try (Session session = driver.session(SessionConfig.forDatabase(DATABASE))) {
            try (Transaction tx = session.beginTransaction()) {
                tx.run("MERGE (:JavaDemo {name: 'explicit-a'})");
                tx.run("MERGE (:JavaDemo {name: 'explicit-b'})");
                long count = tx.run("MATCH (d:JavaDemo) RETURN count(d) AS c")
                        .single().get("c").asLong();
                System.out.printf("%n[4] inside the transaction, %d JavaDemo node(s)%n", count);
                tx.commit();
            }

            // Rollback
            try (Transaction tx = session.beginTransaction()) {
                tx.run("CREATE (:JavaDemo {name: 'rolled-back'})");
                tx.rollback();
                System.out.println("    rolled back");
            }
        }
    }

    // -----------------------------------------------------------------------
    // 5. Result types
    // -----------------------------------------------------------------------
    // Neo4j -> Java:
    //   INTEGER -> long        FLOAT -> double      STRING -> String
    //   BOOLEAN -> boolean     LIST -> List         MAP -> Map
    //   NODE -> Node           RELATIONSHIP -> Relationship   PATH -> Path
    //   DATE -> LocalDate      DATETIME -> ZonedDateTime
    //   LOCAL DATETIME -> LocalDateTime             DURATION -> IsoDuration
    //   POINT -> Point
    void resultTypes() {
        var result = driver.executableQuery("""
                        MATCH (p:Person {name: $name})-[r:ACTED_IN]->(m:Movie)
                        RETURN p, r, m,
                               m {.title, .released,
                                  genres: [(m)-[:IN_GENRE]->(g:Genre) | g.name]} AS projection
                        ORDER BY m.released
                        LIMIT 1
                        """)
                .withParameters(Map.of("name", "Keanu Reeves"))
                .withConfig(QueryConfig.builder().withDatabase(DATABASE).build())
                .execute();

        System.out.println("\n[5] result types");
        Record record = result.records().get(0);

        Node node = record.get("p").asNode();
        Relationship rel = record.get("r").asRelationship();

        System.out.printf("    node labels=%s name=%s%n",
                node.labels(), node.get("name").asString());
        System.out.printf("    rel type=%s roles=%s%n",
                rel.type(), rel.get("roles").asList(Value::asString));
        System.out.printf("    projection=%s%n", record.get("projection").asMap());

        // Temporal
        var users = driver.executableQuery(
                        "MATCH (u:User) RETURN u.name AS name, u.joined AS joined ORDER BY joined LIMIT 1")
                .withConfig(QueryConfig.builder().withDatabase(DATABASE).build())
                .execute();
        Record u = users.records().get(0);
        System.out.printf("    %s joined %s%n",
                u.get("name").asString(), u.get("joined").asLocalDate());
    }

    // -----------------------------------------------------------------------
    // 6. Streaming
    // -----------------------------------------------------------------------
    // executableQuery buffers everything. For a large result, iterate the
    // stream inside a session so rows are consumed lazily.
    void streaming() {
        try (Session session = driver.session(SessionConfig.forDatabase(DATABASE))) {
            Result result = session.run("MATCH (m:Movie) RETURN m.title AS title ORDER BY title");
            long count = result.stream().count();
            ResultSummary summary = result.consume();
            System.out.printf("%n[6] streamed %d rows in %d ms%n", count,
                    summary.resultAvailableAfter(java.util.concurrent.TimeUnit.MILLISECONDS));
        }
    }

    // -----------------------------------------------------------------------
    // 7. Batched writes
    // -----------------------------------------------------------------------
    void batchedWrite() {
        List<Map<String, Object>> rows = new ArrayList<>();
        for (int i = 1; i <= 2000; i++) {
            rows.add(Map.of("id", i, "value", (long) i * i));
        }

        int batchSize = 500;
        try (Session session = driver.session(SessionConfig.forDatabase(DATABASE))) {
            for (int start = 0; start < rows.size(); start += batchSize) {
                List<Map<String, Object>> chunk =
                        rows.subList(start, Math.min(start + batchSize, rows.size()));
                session.executeWrite(tx -> {
                    tx.run("""
                            UNWIND $rows AS row
                            MERGE (n:JavaBatch {id: row.id})
                              SET n.value = row.value
                            """, Values.parameters("rows", chunk));
                    return null;
                });
            }
        }

        var count = driver.executableQuery("MATCH (n:JavaBatch) RETURN count(n) AS c")
                .withConfig(QueryConfig.builder().withDatabase(DATABASE).build())
                .execute();
        System.out.printf("%n[7] batched write created %d nodes%n",
                count.records().get(0).get("c").asLong());
    }

    // -----------------------------------------------------------------------
    // 8. Error handling
    // -----------------------------------------------------------------------
    // Error code shape: Neo.<Classification>.<Category>.<Title>
    //   Neo.ClientError.*     your fault - do NOT retry
    //   Neo.TransientError.*  retryable - managed transactions handle it
    //   Neo.DatabaseError.*   server fault
    void errorHandling() {
        System.out.println("\n[8] error handling");

        driver.executableQuery(
                        "CREATE CONSTRAINT java_demo_unique IF NOT EXISTS "
                                + "FOR (d:JavaUnique) REQUIRE d.name IS UNIQUE")
                .withConfig(QueryConfig.builder().withDatabase(DATABASE).build())
                .execute();

        driver.executableQuery("MERGE (:JavaUnique {name: 'only-one'})")
                .withConfig(QueryConfig.builder().withDatabase(DATABASE).build())
                .execute();

        try {
            driver.executableQuery("CREATE (:JavaUnique {name: 'only-one'})")
                    .withConfig(QueryConfig.builder().withDatabase(DATABASE).build())
                    .execute();
        } catch (ClientException e) {
            System.out.printf("    caught %s%n", e.code());
        }

        try {
            driver.executableQuery("MATCH (n RETURN n")
                    .withConfig(QueryConfig.builder().withDatabase(DATABASE).build())
                    .execute();
        } catch (ClientException e) {
            System.out.printf("    caught %s%n", e.code());
        }
    }

    // -----------------------------------------------------------------------
    // 9. Summary and counters
    // -----------------------------------------------------------------------
    void summaries() {
        var result = driver.executableQuery(
                        "MERGE (d:JavaDemo {name: 'summary-demo'}) SET d.touched = datetime()")
                .withConfig(QueryConfig.builder().withDatabase(DATABASE).build())
                .execute();

        SummaryCounters c = result.summary().counters();
        System.out.println("\n[9] counters");
        System.out.printf("    nodesCreated=%d propertiesSet=%d containsUpdates=%b%n",
                c.nodesCreated(), c.propertiesSet(), c.containsUpdates());
        result.summary().notifications()
                .forEach(n -> System.out.printf("    notification: %s%n", n.title()));
    }

    // -----------------------------------------------------------------------
    void cleanup() {
        var cfg = QueryConfig.builder().withDatabase(DATABASE).build();
        driver.executableQuery(
                        "MATCH (n) WHERE n:JavaDemo OR n:JavaBatch OR n:JavaUnique DETACH DELETE n")
                .withConfig(cfg).execute();
        driver.executableQuery("MATCH (u:User {name: 'javademo'}) DETACH DELETE u")
                .withConfig(cfg).execute();
        driver.executableQuery("DROP CONSTRAINT java_demo_unique IF EXISTS")
                .withConfig(cfg).execute();
        System.out.println("\ncleaned up");
    }

    public static void main(String[] args) {
        try (JavaExample app = new JavaExample()) {
            app.driver.verifyConnectivity();
            System.out.printf("connected to %s as %s%n", URI, USER);

            app.simpleQuery();
            app.parameters();
            app.managedTransactions();
            app.explicitTransaction();
            app.resultTypes();
            app.streaming();
            app.batchedWrite();
            app.errorHandling();
            app.summaries();
            app.cleanup();
        } catch (ServiceUnavailableException e) {
            System.err.printf("could not reach Neo4j at %s. Is the container running?%n", URI);
            System.err.println("  cd Neo4j/00-setup && docker compose up -d");
        }
    }
}
