"""Neo4j Python driver - a complete tour.

Install:
    pip install neo4j

Run (with the tutorial container up and SampleDataset.cypher loaded):
    python python_example.py

Environment overrides:
    NEO4J_URI, NEO4J_USER, NEO4J_PASSWORD
"""

from __future__ import annotations

import os
from contextlib import closing

from neo4j import GraphDatabase, RoutingControl
from neo4j.exceptions import ConstraintError, Neo4jError, ServiceUnavailable

URI = os.getenv("NEO4J_URI", "bolt://localhost:7687")
USER = os.getenv("NEO4J_USER", "neo4j")
PASSWORD = os.getenv("NEO4J_PASSWORD", "tutorialpass")
DATABASE = os.getenv("NEO4J_DATABASE", "neo4j")


# ---------------------------------------------------------------------------
# Connecting
# ---------------------------------------------------------------------------
# One Driver per application. It owns a connection pool and is thread-safe.
# Creating one per request is the most common performance mistake.
#
# URI schemes:
#   bolt://          single instance, no encryption
#   bolt+s://        single instance, TLS with a CA-signed certificate
#   bolt+ssc://      single instance, TLS with a self-signed certificate
#   neo4j://         cluster with routing
#   neo4j+s://       cluster with routing and TLS


def make_driver():
    return GraphDatabase.driver(
        URI,
        auth=(USER, PASSWORD),
        max_connection_pool_size=50,
        connection_acquisition_timeout=60.0,
        max_transaction_retry_time=30.0,
    )


# ---------------------------------------------------------------------------
# 1. The simple path: execute_query
# ---------------------------------------------------------------------------
# Added in driver 5.8. Handles the session, the transaction, and retries for
# you. Use it unless you need explicit transaction control.


def simple_query(driver) -> None:
    records, summary, keys = driver.execute_query(
        """
        MATCH (m:Movie)<-[:ACTED_IN]-(p:Person)
        WHERE m.released = $year
        RETURN m.title AS title, collect(p.name) AS cast
        ORDER BY title
        """,
        year=1999,
        database_=DATABASE,
        routing_=RoutingControl.READ,
    )

    print(f"\n[1] {len(records)} film(s) from 1999")
    for record in records:
        print(f"    {record['title']}: {', '.join(record['cast'])}")
    print(f"    query ran in {summary.result_available_after} ms")


# ---------------------------------------------------------------------------
# 2. Parameters
# ---------------------------------------------------------------------------
# ALWAYS parameterize. It enables plan-cache reuse and makes Cypher injection
# impossible. Never build a query by string concatenation.


def parameters(driver) -> None:
    # Scalars, lists, and maps all pass through directly.
    records, _, _ = driver.execute_query(
        """
        MATCH (m:Movie)
        WHERE m.released >= $minYear
          AND m.title IN $titles
        RETURN m.title AS title, m.released AS year
        ORDER BY year
        """,
        minYear=1995,
        titles=["The Matrix", "Apollo 13", "Cast Away", "Top Gun"],
        database_=DATABASE,
    )
    print("\n[2] parameterized")
    for r in records:
        print(f"    {r['title']} ({r['year']})")

    # A whole batch as one parameter - the standard bulk pattern.
    rows = [
        {"name": "demo-one", "score": 1},
        {"name": "demo-two", "score": 2},
        {"name": "demo-three", "score": 3},
    ]
    _, summary, _ = driver.execute_query(
        """
        UNWIND $rows AS row
        MERGE (d:PyDemo {name: row.name})
          ON CREATE SET d.score = row.score
        """,
        rows=rows,
        database_=DATABASE,
    )
    print(f"    created {summary.counters.nodes_created} node(s) from one round trip")


# ---------------------------------------------------------------------------
# 3. Sessions and managed transactions
# ---------------------------------------------------------------------------
# A managed transaction function is retried automatically on transient errors
# (deadlocks, leader switches). It may therefore run MORE THAN ONCE, so the
# work must be idempotent - MERGE rather than CREATE, absolute SET rather than
# increment-from-a-read.


def managed_transactions(driver) -> None:
    def add_rating(tx, user: str, title: str, stars: int) -> int:
        result = tx.run(
            """
            MERGE (u:User {name: $user})
            WITH u
            MATCH (m:Movie {title: $title})
            MERGE (u)-[r:RATED]->(m)
              SET r.stars = $stars, r.at = datetime()
            RETURN count(*) AS updated
            """,
            user=user,
            title=title,
            stars=stars,
        )
        return result.single()["updated"]

    def top_rated(tx, limit: int):
        result = tx.run(
            """
            MATCH (u:User)-[r:RATED]->(m:Movie)
            RETURN m.title AS title, avg(r.stars) AS avgStars, count(r) AS votes
            ORDER BY avgStars DESC, votes DESC
            LIMIT $limit
            """,
            limit=limit,
        )
        # Consume inside the transaction - the result is invalid once it closes.
        return [dict(record) for record in result]

    with driver.session(database=DATABASE) as session:
        session.execute_write(add_rating, "pydemo", "The Matrix", 5)
        rows = session.execute_read(top_rated, 5)

    print("\n[3] managed transactions - top rated")
    for row in rows:
        print(f"    {row['title']}: {row['avgStars']:.2f} ({row['votes']} votes)")


# ---------------------------------------------------------------------------
# 4. Explicit transactions
# ---------------------------------------------------------------------------
# When several statements must commit together and you need to decide, in
# application code, whether to commit. No automatic retry - you own that.


def explicit_transaction(driver) -> None:
    with driver.session(database=DATABASE) as session:
        with session.begin_transaction() as tx:
            tx.run("MERGE (:PyDemo {name: 'explicit-a'})")
            tx.run("MERGE (:PyDemo {name: 'explicit-b'})")
            count = tx.run(
                "MATCH (d:PyDemo) RETURN count(d) AS c"
            ).single()["c"]
            print(f"\n[4] inside the transaction, {count} PyDemo node(s) visible")
            tx.commit()

    # Rollback: everything in the block is discarded.
    with driver.session(database=DATABASE) as session:
        tx = session.begin_transaction()
        try:
            tx.run("CREATE (:PyDemo {name: 'rolled-back'})")
            raise RuntimeError("simulated failure")
        except RuntimeError:
            tx.rollback()
            print("    rolled back after a simulated failure")
        finally:
            tx.close()

    records, _, _ = driver.execute_query(
        "MATCH (d:PyDemo {name: 'rolled-back'}) RETURN count(d) AS c",
        database_=DATABASE,
    )
    print(f"    'rolled-back' nodes present: {records[0]['c']}")


# ---------------------------------------------------------------------------
# 5. Working with results
# ---------------------------------------------------------------------------
# Neo4j types map to Python types: INTEGER -> int, FLOAT -> float,
# STRING -> str, BOOLEAN -> bool, LIST -> list, MAP -> dict,
# DATE/DATETIME -> neo4j.time types (with .to_native() for datetime),
# POINT -> neo4j.spatial.Point, DURATION -> neo4j.time.Duration.


def result_handling(driver) -> None:
    records, _, _ = driver.execute_query(
        """
        MATCH (p:Person {name: $name})-[r:ACTED_IN]->(m:Movie)
        RETURN p, r, m,
               m {.title, .released, genres: [(m)-[:IN_GENRE]->(g:Genre) | g.name]} AS projection
        ORDER BY m.released
        LIMIT 3
        """,
        name="Keanu Reeves",
        database_=DATABASE,
    )

    print("\n[5] result types")
    for record in records:
        node = record["p"]           # neo4j.graph.Node
        rel = record["r"]            # neo4j.graph.Relationship
        movie = record["m"]
        projection = record["projection"]   # a plain dict

        print(f"    node labels={set(node.labels)} name={node['name']}")
        print(f"    rel type={rel.type} roles={rel['roles']}")
        print(f"    movie={movie['title']} projection={projection}")
        break

    # Temporal values
    records, _, _ = driver.execute_query(
        "MATCH (u:User) RETURN u.name AS name, u.joined AS joined ORDER BY joined LIMIT 2",
        database_=DATABASE,
    )
    for r in records:
        joined = r["joined"]
        print(f"    {r['name']} joined {joined} -> python {joined.to_native()!r}")


# ---------------------------------------------------------------------------
# 6. Streaming large results
# ---------------------------------------------------------------------------
# execute_query buffers everything. For a large result, iterate the stream
# inside a session so rows are consumed lazily.


def streaming(driver) -> None:
    print("\n[6] streaming")
    total = 0
    with driver.session(database=DATABASE) as session:
        result = session.run("MATCH (m:Movie) RETURN m.title AS title ORDER BY title")
        for record in result:      # fetched in batches, not all at once
            total += 1
        summary = result.consume()
    print(f"    streamed {total} rows in {summary.result_available_after} ms")


# ---------------------------------------------------------------------------
# 7. Batched writes
# ---------------------------------------------------------------------------


def batched_write(driver) -> None:
    rows = [{"id": i, "value": i * i} for i in range(1, 2001)]
    batch_size = 500

    def write_batch(tx, chunk):
        tx.run(
            """
            UNWIND $rows AS row
            MERGE (n:PyBatch {id: row.id})
              SET n.value = row.value
            """,
            rows=chunk,
        )

    with driver.session(database=DATABASE) as session:
        for start in range(0, len(rows), batch_size):
            session.execute_write(write_batch, rows[start:start + batch_size])

    records, _, _ = driver.execute_query(
        "MATCH (n:PyBatch) RETURN count(n) AS c", database_=DATABASE
    )
    print(f"\n[7] batched write created {records[0]['c']} nodes")


# ---------------------------------------------------------------------------
# 8. Error handling
# ---------------------------------------------------------------------------


def error_handling(driver) -> None:
    print("\n[8] error handling")

    # Constraint violations are ClientErrors - do NOT retry them.
    driver.execute_query(
        "CREATE CONSTRAINT py_demo_unique IF NOT EXISTS "
        "FOR (d:PyUnique) REQUIRE d.name IS UNIQUE",
        database_=DATABASE,
    )
    driver.execute_query("MERGE (:PyUnique {name: 'only-one'})", database_=DATABASE)

    try:
        driver.execute_query("CREATE (:PyUnique {name: 'only-one'})", database_=DATABASE)
    except ConstraintError as exc:
        print(f"    caught ConstraintError: {exc.code}")

    # Syntax errors surface as Neo4jError with a code you can branch on.
    try:
        driver.execute_query("MATCH (n RETURN n", database_=DATABASE)
    except Neo4jError as exc:
        print(f"    caught Neo4jError: {exc.code}")

    # Connectivity failures are ServiceUnavailable. Transient errors are
    # retried automatically inside managed transactions - only catch these at
    # the boundary where you want to give up.


# ---------------------------------------------------------------------------
# 9. Query summary and counters
# ---------------------------------------------------------------------------


def summaries(driver) -> None:
    _, summary, _ = driver.execute_query(
        "MERGE (d:PyDemo {name: 'summary-demo'}) SET d.touched = datetime()",
        database_=DATABASE,
    )
    c = summary.counters
    print("\n[9] counters")
    print(f"    nodes_created={c.nodes_created} properties_set={c.properties_set}")
    print(f"    contains_updates={c.contains_updates}")
    print(f"    available_after={summary.result_available_after}ms "
          f"consumed_after={summary.result_consumed_after}ms")

    for notification in summary.notifications or []:
        print(f"    notification: {notification.get('title')}")


# ---------------------------------------------------------------------------
# 10. Cleanup
# ---------------------------------------------------------------------------


def cleanup(driver) -> None:
    driver.execute_query(
        "MATCH (n) WHERE n:PyDemo OR n:PyBatch OR n:PyUnique DETACH DELETE n",
        database_=DATABASE,
    )
    driver.execute_query(
        "MATCH (u:User {name: 'pydemo'}) DETACH DELETE u", database_=DATABASE
    )
    driver.execute_query(
        "DROP CONSTRAINT py_demo_unique IF EXISTS", database_=DATABASE
    )
    print("\n[10] cleaned up")


def main() -> None:
    try:
        with closing(make_driver()) as driver:
            driver.verify_connectivity()
            print(f"connected to {URI} as {USER}")

            simple_query(driver)
            parameters(driver)
            managed_transactions(driver)
            explicit_transaction(driver)
            result_handling(driver)
            streaming(driver)
            batched_write(driver)
            error_handling(driver)
            summaries(driver)
            cleanup(driver)
    except ServiceUnavailable:
        print(f"could not reach Neo4j at {URI}. Is the container running?")
        print("  cd Neo4j/00-setup && docker compose up -d")


if __name__ == "__main__":
    main()
