# Drivers

Connecting an application to Neo4j from Python, JavaScript, Java, and Go. The four files are the
same tour written four times, so you can read the one you need and skim another for comparison.

## Prerequisites

The container is running and `00-setup/SampleDataset.cypher` has been loaded. Each file also
creates a handful of `:Demo` nodes and deletes them again at the end.

Install the driver for your language:

```bash
pip install neo4j                              # Python
npm install neo4j-driver                       # JavaScript
# Java (Maven): org.neo4j.driver:neo4j-java-driver:5.26.0
go get github.com/neo4j/neo4j-go-driver/v5     # Go
```

## Topics Covered

1. **Connecting** - URI schemes, authentication, pool configuration, driver lifetime
2. **The simple path** - `execute_query` / `executeQuery` / `ExecuteQuery`, the one-call API
3. **Parameters** - why every value belongs in a parameter, and never in the query string
4. **Sessions and managed transactions** - retries, read vs write routing, transaction functions
5. **Explicit transactions** - when you actually need `begin` / `commit` / `rollback`
6. **Result handling** - records, nodes, relationships, paths, and per-language type mapping
7. **Streaming** - consuming large results without materializing them
8. **Batched writes** - `UNWIND $rows` and why it beats a loop of single-row queries
9. **Error handling** - which exceptions retry themselves and which are yours to handle
10. **Summaries and counters** - what a write actually changed, and query timing

## Files

- `python_example.py` - the Python driver, sync API, with `RoutingControl`
- `javascript_example.js` - the JavaScript driver, ESM and async/await, plus the integer trap
- `JavaExample.java` - the Java driver, `AutoCloseable` wiring and typed accessors
- `go_example.go` - the Go driver, context-aware API and generic result helpers

Run them with the container up:

```bash
python python_example.py
node javascript_example.js          # needs "type": "module" in package.json
go run go_example.go
mvn compile exec:java -Dexec.mainClass=JavaExample
```

Use a build tool for the Java example. The driver pulls in Netty and
reactive-streams, so a classpath containing only `neo4j-java-driver.jar` compiles fine and then
fails at runtime with `NoClassDefFoundError: io/netty/...`. `JavaExample.java` lists the exact
jars if you want to run it without Maven.

Every file honours `NEO4J_URI`, `NEO4J_USER`, and `NEO4J_PASSWORD` if you have changed the
defaults in `00-setup/.env`.

## Key Concepts

### One Driver Per Application

The `Driver` object is expensive, thread-safe, and owns a connection pool. Create exactly one at
startup, share it everywhere, close it at shutdown. Creating a driver per request is the single
most common performance mistake with Neo4j - it throws away the pool and pays TCP plus handshake
costs on every call.

**Sessions**, by contrast, are cheap and are **not** thread-safe. Create one per unit of work and
close it. In every language the idiomatic form is a scoped block: `with` in Python,
`try-with-resources` in Java, `defer session.Close(ctx)` in Go, `try/finally` in JavaScript.

### URI Schemes

| Scheme | Meaning |
| --- | --- |
| `bolt://` | one instance, no encryption |
| `bolt+s://` | one instance, TLS with a CA-signed certificate |
| `bolt+ssc://` | one instance, TLS with a self-signed certificate |
| `neo4j://` | cluster, with routing |
| `neo4j+s://` | cluster, with routing and TLS |

Use `neo4j://` against a cluster or Aura and the driver discovers members and routes reads to
followers automatically. The tutorial container is a single instance, so `bolt://` is correct.

### Three Ways to Run a Query

| API | Use when |
| --- | --- |
| `executeQuery` (driver-level) | **the default** - one query, automatic session, retry, and routing |
| `session.executeRead` / `executeWrite` | several queries in one transaction, or you need the transaction object |
| `session.beginTransaction` | commit/rollback must be driven by external control flow |

`executeQuery` arrived in the 5.x drivers and covers most application code. Reach past it only
when a unit of work spans multiple statements.

**Managed transactions retry automatically** on transient failures (deadlock, leader switch,
connectivity blip). Explicit transactions do not - you own the retry loop. That is the real
argument for the managed form.

Because the transaction function may run more than once, it must be **idempotent**: no external
side effects (no email, no HTTP POST), and never consume a result outside it.

### Always Use Parameters

```python
# right
driver.execute_query("MATCH (p:Person {name: $name}) RETURN p", name=name)

# wrong - injection, and a cache miss on every distinct value
driver.execute_query(f"MATCH (p:Person {{name: '{name}'}}) RETURN p")
```

Parameters are not only about injection. The planner caches a plan per query *string*; string
interpolation produces a new string per value, so every call replans. Parameterized queries reuse
the plan.

Labels and relationship types **cannot** be parameterized. If they must vary, validate the value
against an allowlist and concatenate it, or use `apoc.cypher.run`.

### Routing Reads and Writes

Mark reads as reads. On a single instance it changes nothing; on a cluster it moves the load off
the leader, and the change is one argument.

```python
driver.execute_query(q, routing_=RoutingControl.READ)     # Python
session.executeRead(tx => ...)                            # JavaScript / Java
neo4j.ExecuteRead(ctx, session, ...)                      # Go
```

### Type Mapping

Cypher types cross the wire into each language differently. The traps:

| Cypher | Python | JavaScript | Java | Go |
| --- | --- | --- | --- | --- |
| `INTEGER` (64-bit) | `int` | **`Integer` object** | `long` | `int64` |
| `FLOAT` | `float` | `number` | `double` | `float64` |
| `LIST` | `list` | `Array` | `List<Object>` | `[]any` |
| `MAP` | `dict` | `Object` | `Map<String,Object>` | `map[string]any` |
| `NODE` | `Node` | `Node` | `Node` | `neo4j.Node` |
| `DATETIME` | `neo4j.time.DateTime` | `DateTime` | `ZonedDateTime` | `time.Time` |
| `NULL` | `None` | `null` | `null` | `nil` |

**JavaScript is the one to watch.** A JS `number` is a double and loses precision above 2^53,
while Neo4j integers are 64-bit. The driver returns `neo4j.Integer` objects by default. Convert
deliberately with `.toNumber()` when the value is known to be small, `.toString()` when it is not,
or set `disableLosslessIntegers: true` and accept the risk. `int()` in a query and `neo4j.int()`
in code go the other way.

Java's `Value` type wants explicit accessors: `record.get("n").asNode()`, `asString()`, `asLong()`.
Go returns `any` and the driver's generics helpers (`neo4j.GetProperty`) keep the casting honest.

### Never Return Raw Nodes to a Client

`RETURN p` ships the whole node - every property, including the ones you would rather not expose.
Project explicitly:

```cypher
RETURN p.name AS name, p.born AS born
```

This is cheaper on the wire and stops a new property from silently leaking into an API response.

### Batch Writes with UNWIND

One query per row means one network round trip and one transaction per row. Send a list instead:

```cypher
UNWIND $rows AS row
MERGE (p:Person {name: row.name})
  SET p.born = row.born
```

One round trip, one transaction, one plan. Batches of 1,000-10,000 rows are the usual sweet spot.
For imports far larger than memory, combine this with `CALL { ... } IN TRANSACTIONS` (chapter 11)
or `apoc.periodic.iterate` (chapter 12).

### Errors Worth Knowing

| Class | Retried by managed transactions? | Meaning |
| --- | --- | --- |
| `ServiceUnavailable` | yes | cannot reach the server |
| `SessionExpired` | yes | the cluster member changed role |
| `TransientError` (deadlock) | yes | retry with backoff |
| `ConstraintError` | **no** | your data violates a constraint |
| `SyntaxError` / `ClientError` | **no** | your query or parameters are wrong |
| `AuthError` | **no** | bad credentials |

A `ConstraintError` is a bug or a business rule, never a retry candidate.

### Consume the Result Before the Session Closes

Results stream. If the session closes first, the remaining records are gone - Python raises
`ResultConsumedError`, JavaScript rejects, Go returns an error. Inside a transaction function,
materialize what you need before returning: `list(result)`, `result.records`, `.Collect(ctx)`.
Returning the raw result object out of the function is the classic bug.

### Connection Pool Settings Worth Setting

| Setting | Default | Note |
| --- | --- | --- |
| `max_connection_pool_size` | 100 | roughly your concurrent query ceiling |
| `connection_acquisition_timeout` | 60s | how long to wait for a free connection |
| `max_transaction_retry_time` | 30s | how long managed transactions keep retrying |
| `connection_timeout` | 30s | TCP connect timeout |
| `fetch_size` | 1000 | records per network fetch while streaming |

### Async Variants

Python (`neo4j.AsyncGraphDatabase`), JavaScript (async throughout), and the Java reactive API all
exist and mirror the sync API almost exactly. Start sync; move to async only where concurrency is
actually the bottleneck.

## Best Practices

1. One driver per application, created at startup and closed at shutdown
2. One session per unit of work; sessions are cheap and are not thread-safe
3. Prefer `executeQuery` unless a unit of work spans several statements
4. Use managed transactions so transient failures retry themselves
5. Keep transaction functions idempotent - they can run more than once
6. Parameterize every value; validate against an allowlist if a label must vary
7. Mark reads as reads so a cluster can route them off the leader
8. Project properties in the query rather than returning whole nodes
9. Batch writes with `UNWIND $rows` instead of looping single-row queries
10. Materialize results inside the transaction function, never after it returns
11. Treat `ConstraintError` as a bug, not something to retry
12. Verify connectivity at startup so misconfiguration fails fast, not on first request

## Next

[`../16-data-modeling/`](../16-data-modeling/) - modeling patterns, refactoring, hierarchies, and
time series.
