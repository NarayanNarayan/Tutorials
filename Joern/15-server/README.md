# 15 — Server mode

Joern can run as an HTTP service, so other tools can submit queries without starting a
JVM each time.

---

## Starting it

```bash
docker compose exec joern joern --server --server-host 0.0.0.0 --server-port 8080
```

To reach it from your machine, publish the port — add to `docker-compose.yml`:

```yaml
    ports:
      - "127.0.0.1:8080:8080"
```

and restart. Bind to `0.0.0.0` **inside** the container but publish only on
`127.0.0.1`, so the service is not exposed to your network.

Optional auth:

```bash
joern --server --server-auth-username joern --server-auth-password secret
```

## Submitting queries

```bash
curl -s -X POST http://localhost:8080/query \
  -H 'Content-Type: application/json' \
  -d '{"query": "cpg.method.name.l"}'
```

Queries are asynchronous: you get a UUID, then poll for the result.

```bash
curl -s http://localhost:8080/result/<uuid>
```

Each connection has its own workspace state, so `importCode` then queries, in order.

## Why bother

**JVM startup dominates short queries.** A one-off `joern --script` pays several seconds
of startup; a server pays it once.

**Editor and tool integration.** A plugin can keep a CPG loaded and query on demand.

**Batch pipelines.** Import once, run hundreds of queries against the same CPG.

If you are running one analysis per commit in CI, you do not need this — parse to a
`.bin` and run scripts against it ([13-scripting](../13-scripting/)) is simpler and has
no long-lived state.

## Security

Treat the query endpoint as **remote code execution**, because that is what it is:
CPGQL is Scala, and a submitted query can do anything the JVM can.

- Never expose it beyond localhost or a trusted network.
- Always set credentials if it is reachable by anything but you.
- Do not accept queries from untrusted users.
- Run it in a container with no more filesystem access than the code under analysis.

The tutorial's compose file deliberately does **not** publish a port. Add it only when
you want the server, and keep the `127.0.0.1:` prefix.

## Checking it works

```bash
curl -s http://localhost:8080/query -X POST \
  -H 'Content-Type: application/json' \
  -d '{"query":"1 + 1"}'
```

A UUID back means the server is accepting work. If you get a connection refused, either
the port is not published or the server did not start — check
`docker compose logs joern`.

**Next:** [16 — Reference](../16-reference/)
