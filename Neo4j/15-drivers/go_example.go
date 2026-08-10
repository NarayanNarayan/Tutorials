// Neo4j Go driver - a complete tour.
//
// Setup:
//   go mod init neo4j-tutorial
//   go get github.com/neo4j/neo4j-go-driver/v5
//
// Run (with the tutorial container up and SampleDataset.cypher loaded):
//   go run go_example.go
//
// Environment overrides: NEO4J_URI, NEO4J_USER, NEO4J_PASSWORD

package main

import (
	"context"
	"errors"
	"fmt"
	"os"
	"time"

	"github.com/neo4j/neo4j-go-driver/v5/neo4j"
)

func env(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}

var (
	uri      = env("NEO4J_URI", "bolt://localhost:7687")
	user     = env("NEO4J_USER", "neo4j")
	password = env("NEO4J_PASSWORD", "tutorialpass")
	database = env("NEO4J_DATABASE", "neo4j")
)

// ---------------------------------------------------------------------------
// Connecting
// ---------------------------------------------------------------------------
// One DriverWithContext per application. It is goroutine-safe, owns a
// connection pool, and must be closed on shutdown.
//
// URI schemes: bolt://, bolt+s://, bolt+ssc://, neo4j://, neo4j+s://

func makeDriver() (neo4j.DriverWithContext, error) {
	return neo4j.NewDriverWithContext(
		uri,
		neo4j.BasicAuth(user, password, ""),
		func(c *neo4j.Config) {
			c.MaxConnectionPoolSize = 50
			c.ConnectionAcquisitionTimeout = 60 * time.Second
			c.MaxTransactionRetryTime = 30 * time.Second
		},
	)
}

// ---------------------------------------------------------------------------
// 1. The simple path: ExecuteQuery
// ---------------------------------------------------------------------------
// Handles the session, transaction, and retries for you.

func simpleQuery(ctx context.Context, driver neo4j.DriverWithContext) error {
	result, err := neo4j.ExecuteQuery(ctx, driver,
		`MATCH (m:Movie)<-[:ACTED_IN]-(p:Person)
		 WHERE m.released = $year
		 RETURN m.title AS title, collect(p.name) AS cast
		 ORDER BY title`,
		map[string]any{"year": 1999},
		neo4j.EagerResultTransformer,
		neo4j.ExecuteQueryWithDatabase(database),
		neo4j.ExecuteQueryWithReadersRouting(),
	)
	if err != nil {
		return err
	}

	fmt.Printf("\n[1] %d film(s) from 1999\n", len(result.Records))
	for _, record := range result.Records {
		title, _ := record.Get("title")
		cast, _ := record.Get("cast")
		fmt.Printf("    %v: %v\n", title, cast)
	}
	fmt.Printf("    query ran in %v\n", result.Summary.ResultAvailableAfter())
	return nil
}

// ---------------------------------------------------------------------------
// 2. Parameters
// ---------------------------------------------------------------------------
// Always parameterize: plan-cache reuse plus injection safety.

func parameters(ctx context.Context, driver neo4j.DriverWithContext) error {
	result, err := neo4j.ExecuteQuery(ctx, driver,
		`MATCH (m:Movie)
		 WHERE m.released >= $minYear AND m.title IN $titles
		 RETURN m.title AS title, m.released AS year
		 ORDER BY year`,
		map[string]any{
			"minYear": 1995,
			"titles":  []string{"The Matrix", "Apollo 13", "Cast Away", "Top Gun"},
		},
		neo4j.EagerResultTransformer,
		neo4j.ExecuteQueryWithDatabase(database),
	)
	if err != nil {
		return err
	}

	fmt.Println("\n[2] parameterized")
	for _, record := range result.Records {
		title, _ := record.Get("title")
		year, _ := record.Get("year")
		fmt.Printf("    %v (%v)\n", title, year)
	}

	// A whole batch as one parameter - one round trip for many rows.
	rows := []map[string]any{
		{"name": "go-one", "score": 1},
		{"name": "go-two", "score": 2},
		{"name": "go-three", "score": 3},
	}
	write, err := neo4j.ExecuteQuery(ctx, driver,
		`UNWIND $rows AS row
		 MERGE (d:GoDemo {name: row.name})
		   ON CREATE SET d.score = row.score`,
		map[string]any{"rows": rows},
		neo4j.EagerResultTransformer,
		neo4j.ExecuteQueryWithDatabase(database),
	)
	if err != nil {
		return err
	}
	fmt.Printf("    created %d node(s) in one round trip\n",
		write.Summary.Counters().NodesCreated())
	return nil
}

// ---------------------------------------------------------------------------
// 3. Sessions and managed transactions
// ---------------------------------------------------------------------------
// ExecuteWrite/ExecuteRead retry automatically on transient errors, so the
// callback may run MORE THAN ONCE - it must be idempotent.

type ratedMovie struct {
	Title    string
	AvgStars float64
	Votes    int64
}

func managedTransactions(ctx context.Context, driver neo4j.DriverWithContext) error {
	session := driver.NewSession(ctx, neo4j.SessionConfig{DatabaseName: database})
	defer session.Close(ctx)

	_, err := session.ExecuteWrite(ctx, func(tx neo4j.ManagedTransaction) (any, error) {
		return tx.Run(ctx,
			`MERGE (u:User {name: $user})
			 WITH u
			 MATCH (m:Movie {title: $title})
			 MERGE (u)-[r:RATED]->(m)
			   SET r.stars = $stars, r.at = datetime()`,
			map[string]any{"user": "godemo", "title": "The Matrix", "stars": 5})
	})
	if err != nil {
		return err
	}

	top, err := session.ExecuteRead(ctx, func(tx neo4j.ManagedTransaction) (any, error) {
		res, err := tx.Run(ctx,
			`MATCH (u:User)-[r:RATED]->(m:Movie)
			 RETURN m.title AS title, avg(r.stars) AS avgStars, count(r) AS votes
			 ORDER BY avgStars DESC, votes DESC
			 LIMIT 5`, nil)
		if err != nil {
			return nil, err
		}
		// Materialize INSIDE the transaction - the result is invalid after it closes.
		var out []ratedMovie
		for res.Next(ctx) {
			rec := res.Record()
			title, _ := rec.Get("title")
			avg, _ := rec.Get("avgStars")
			votes, _ := rec.Get("votes")
			out = append(out, ratedMovie{
				Title:    title.(string),
				AvgStars: avg.(float64),
				Votes:    votes.(int64),
			})
		}
		return out, res.Err()
	})
	if err != nil {
		return err
	}

	fmt.Println("\n[3] managed transactions - top rated")
	for _, m := range top.([]ratedMovie) {
		fmt.Printf("    %s: %.2f (%d votes)\n", m.Title, m.AvgStars, m.Votes)
	}
	return nil
}

// ---------------------------------------------------------------------------
// 4. Explicit transactions
// ---------------------------------------------------------------------------
// No automatic retry - you own that.

func explicitTransaction(ctx context.Context, driver neo4j.DriverWithContext) error {
	session := driver.NewSession(ctx, neo4j.SessionConfig{DatabaseName: database})
	defer session.Close(ctx)

	tx, err := session.BeginTransaction(ctx)
	if err != nil {
		return err
	}
	if _, err := tx.Run(ctx, "MERGE (:GoDemo {name: 'explicit-a'})", nil); err != nil {
		_ = tx.Rollback(ctx)
		return err
	}
	if _, err := tx.Run(ctx, "MERGE (:GoDemo {name: 'explicit-b'})", nil); err != nil {
		_ = tx.Rollback(ctx)
		return err
	}
	res, err := tx.Run(ctx, "MATCH (d:GoDemo) RETURN count(d) AS c", nil)
	if err != nil {
		_ = tx.Rollback(ctx)
		return err
	}
	rec, err := res.Single(ctx)
	if err != nil {
		_ = tx.Rollback(ctx)
		return err
	}
	count, _ := rec.Get("c")
	fmt.Printf("\n[4] inside the transaction, %v GoDemo node(s)\n", count)
	if err := tx.Commit(ctx); err != nil {
		return err
	}

	// Rollback
	tx2, err := session.BeginTransaction(ctx)
	if err != nil {
		return err
	}
	if _, err := tx2.Run(ctx, "CREATE (:GoDemo {name: 'rolled-back'})", nil); err != nil {
		return err
	}
	if err := tx2.Rollback(ctx); err != nil {
		return err
	}
	fmt.Println("    rolled back")
	return nil
}

// ---------------------------------------------------------------------------
// 5. Result types
// ---------------------------------------------------------------------------
// Neo4j -> Go:
//   INTEGER -> int64        FLOAT -> float64       STRING -> string
//   BOOLEAN -> bool         LIST -> []any          MAP -> map[string]any
//   NODE -> neo4j.Node      RELATIONSHIP -> neo4j.Relationship
//   PATH -> neo4j.Path      DATE -> neo4j.Date     DATETIME -> time.Time
//   DURATION -> neo4j.Duration   POINT -> neo4j.Point2D / Point3D

func resultTypes(ctx context.Context, driver neo4j.DriverWithContext) error {
	result, err := neo4j.ExecuteQuery(ctx, driver,
		`MATCH (p:Person {name: $name})-[r:ACTED_IN]->(m:Movie)
		 RETURN p, r, m,
		        m {.title, .released,
		           genres: [(m)-[:IN_GENRE]->(g:Genre) | g.name]} AS projection
		 ORDER BY m.released
		 LIMIT 1`,
		map[string]any{"name": "Keanu Reeves"},
		neo4j.EagerResultTransformer,
		neo4j.ExecuteQueryWithDatabase(database),
	)
	if err != nil {
		return err
	}

	fmt.Println("\n[5] result types")
	record := result.Records[0]

	rawNode, _ := record.Get("p")
	node := rawNode.(neo4j.Node)
	rawRel, _ := record.Get("r")
	rel := rawRel.(neo4j.Relationship)
	projection, _ := record.Get("projection")

	fmt.Printf("    node labels=%v name=%v\n", node.Labels, node.Props["name"])
	fmt.Printf("    rel type=%s roles=%v\n", rel.Type, rel.Props["roles"])
	fmt.Printf("    projection=%v\n", projection)

	// Temporal
	users, err := neo4j.ExecuteQuery(ctx, driver,
		"MATCH (u:User) RETURN u.name AS name, u.joined AS joined ORDER BY joined LIMIT 1",
		nil, neo4j.EagerResultTransformer, neo4j.ExecuteQueryWithDatabase(database))
	if err != nil {
		return err
	}
	name, _ := users.Records[0].Get("name")
	joined, _ := users.Records[0].Get("joined")
	fmt.Printf("    %v joined %v (%T)\n", name, joined, joined)
	return nil
}

// ---------------------------------------------------------------------------
// 6. Streaming
// ---------------------------------------------------------------------------
// ExecuteQuery with EagerResultTransformer buffers everything. For a large
// result, iterate the stream inside a session so rows are consumed lazily.

func streaming(ctx context.Context, driver neo4j.DriverWithContext) error {
	session := driver.NewSession(ctx, neo4j.SessionConfig{DatabaseName: database})
	defer session.Close(ctx)

	res, err := session.Run(ctx, "MATCH (m:Movie) RETURN m.title AS title ORDER BY title", nil)
	if err != nil {
		return err
	}
	count := 0
	for res.Next(ctx) {
		count++
	}
	if err := res.Err(); err != nil {
		return err
	}
	summary, err := res.Consume(ctx)
	if err != nil {
		return err
	}
	fmt.Printf("\n[6] streamed %d rows in %v\n", count, summary.ResultAvailableAfter())
	return nil
}

// ---------------------------------------------------------------------------
// 7. Batched writes
// ---------------------------------------------------------------------------

func batchedWrite(ctx context.Context, driver neo4j.DriverWithContext) error {
	rows := make([]map[string]any, 0, 2000)
	for i := 1; i <= 2000; i++ {
		rows = append(rows, map[string]any{"id": i, "value": i * i})
	}

	const batchSize = 500
	session := driver.NewSession(ctx, neo4j.SessionConfig{DatabaseName: database})
	defer session.Close(ctx)

	for start := 0; start < len(rows); start += batchSize {
		end := start + batchSize
		if end > len(rows) {
			end = len(rows)
		}
		chunk := rows[start:end]
		if _, err := session.ExecuteWrite(ctx, func(tx neo4j.ManagedTransaction) (any, error) {
			return tx.Run(ctx,
				`UNWIND $rows AS row
				 MERGE (n:GoBatch {id: row.id})
				   SET n.value = row.value`,
				map[string]any{"rows": chunk})
		}); err != nil {
			return err
		}
	}

	result, err := neo4j.ExecuteQuery(ctx, driver,
		"MATCH (n:GoBatch) RETURN count(n) AS c", nil,
		neo4j.EagerResultTransformer, neo4j.ExecuteQueryWithDatabase(database))
	if err != nil {
		return err
	}
	c, _ := result.Records[0].Get("c")
	fmt.Printf("\n[7] batched write created %v nodes\n", c)
	return nil
}

// ---------------------------------------------------------------------------
// 8. Error handling
// ---------------------------------------------------------------------------
// Error code shape: Neo.<Classification>.<Category>.<Title>
//   Neo.ClientError.*     your fault - do NOT retry
//   Neo.TransientError.*  retryable - managed transactions handle it
//   Neo.DatabaseError.*   server fault

func errorHandling(ctx context.Context, driver neo4j.DriverWithContext) error {
	fmt.Println("\n[8] error handling")

	if _, err := neo4j.ExecuteQuery(ctx, driver,
		`CREATE CONSTRAINT go_demo_unique IF NOT EXISTS
		 FOR (d:GoUnique) REQUIRE d.name IS UNIQUE`,
		nil, neo4j.EagerResultTransformer, neo4j.ExecuteQueryWithDatabase(database)); err != nil {
		return err
	}
	if _, err := neo4j.ExecuteQuery(ctx, driver,
		"MERGE (:GoUnique {name: 'only-one'})", nil,
		neo4j.EagerResultTransformer, neo4j.ExecuteQueryWithDatabase(database)); err != nil {
		return err
	}

	_, err := neo4j.ExecuteQuery(ctx, driver,
		"CREATE (:GoUnique {name: 'only-one'})", nil,
		neo4j.EagerResultTransformer, neo4j.ExecuteQueryWithDatabase(database))
	var neoErr *neo4j.Neo4jError
	if errors.As(err, &neoErr) {
		fmt.Printf("    caught %s\n", neoErr.Code)
	}

	_, err = neo4j.ExecuteQuery(ctx, driver, "MATCH (n RETURN n", nil,
		neo4j.EagerResultTransformer, neo4j.ExecuteQueryWithDatabase(database))
	if errors.As(err, &neoErr) {
		fmt.Printf("    caught %s\n", neoErr.Code)
	}
	return nil
}

// ---------------------------------------------------------------------------
// 9. Summary and counters
// ---------------------------------------------------------------------------

func summaries(ctx context.Context, driver neo4j.DriverWithContext) error {
	result, err := neo4j.ExecuteQuery(ctx, driver,
		"MERGE (d:GoDemo {name: 'summary-demo'}) SET d.touched = datetime()", nil,
		neo4j.EagerResultTransformer, neo4j.ExecuteQueryWithDatabase(database))
	if err != nil {
		return err
	}
	c := result.Summary.Counters()
	fmt.Println("\n[9] counters")
	fmt.Printf("    nodesCreated=%d propertiesSet=%d containsUpdates=%v\n",
		c.NodesCreated(), c.PropertiesSet(), c.ContainsUpdates())
	for _, n := range result.Summary.Notifications() {
		fmt.Printf("    notification: %s\n", n.Title())
	}
	return nil
}

// ---------------------------------------------------------------------------

func cleanup(ctx context.Context, driver neo4j.DriverWithContext) error {
	statements := []string{
		"MATCH (n) WHERE n:GoDemo OR n:GoBatch OR n:GoUnique DETACH DELETE n",
		"MATCH (u:User {name: 'godemo'}) DETACH DELETE u",
		"DROP CONSTRAINT go_demo_unique IF EXISTS",
	}
	for _, stmt := range statements {
		if _, err := neo4j.ExecuteQuery(ctx, driver, stmt, nil,
			neo4j.EagerResultTransformer, neo4j.ExecuteQueryWithDatabase(database)); err != nil {
			return err
		}
	}
	fmt.Println("\ncleaned up")
	return nil
}

func main() {
	ctx := context.Background()

	driver, err := makeDriver()
	if err != nil {
		fmt.Fprintf(os.Stderr, "could not create driver: %v\n", err)
		os.Exit(1)
	}
	defer driver.Close(ctx)

	if err := driver.VerifyConnectivity(ctx); err != nil {
		fmt.Fprintf(os.Stderr, "could not reach Neo4j at %s: %v\n", uri, err)
		fmt.Fprintln(os.Stderr, "  cd Neo4j/00-setup && docker compose up -d")
		os.Exit(1)
	}
	fmt.Printf("connected to %s as %s\n", uri, user)

	steps := []func(context.Context, neo4j.DriverWithContext) error{
		simpleQuery, parameters, managedTransactions, explicitTransaction,
		resultTypes, streaming, batchedWrite, errorHandling, summaries, cleanup,
	}
	for _, step := range steps {
		if err := step(ctx, driver); err != nil {
			fmt.Fprintf(os.Stderr, "step failed: %v\n", err)
			os.Exit(1)
		}
	}
}
