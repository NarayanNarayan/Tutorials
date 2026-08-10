# Neo4j Tutorial - Complete Guide

Welcome to the comprehensive Neo4j tutorial covering the Cypher query language and the major
features of the Neo4j graph database. Every example runs against a Neo4j instance started with
Docker, so nothing has to be installed on the host except Docker itself.

## Table of Contents

0. [Setup](#00-setup) - Docker Compose, cypher-shell, Neo4j Browser, the shared sample dataset
1. [Basics](#01-basics) - Nodes, labels, relationships, properties, pattern syntax, RETURN
2. [CRUD](#02-crud) - CREATE, MERGE, SET, REMOVE, DELETE, DETACH DELETE, FOREACH
3. [Matching](#03-matching) - MATCH, OPTIONAL MATCH, variable-length and quantified paths, shortest path
4. [Filtering](#04-filtering) - WHERE, operators, predicates, EXISTS/COUNT subqueries, NULL, regex
5. [Clauses](#05-clauses) - WITH, UNWIND, ORDER BY/SKIP/LIMIT, UNION, CALL subqueries, aggregation
6. [Functions](#06-functions) - Scalar, aggregating, list, string, math, and predicate functions
7. [Data Types](#07-data-types) - Property types, temporal, duration, spatial, lists, maps, conversion
8. [Indexes & Constraints](#08-indexes-constraints) - Range, text, point, full-text, vector indexes; all constraint types
9. [Performance](#09-performance) - EXPLAIN, PROFILE, the query planner, hints, optimization patterns
10. [Import & Export](#10-import-export) - LOAD CSV, batched imports, APOC import/export, neo4j-admin import
11. [Transactions](#11-transactions) - Explicit transactions, CALL IN TRANSACTIONS, locking, deadlocks
12. [Procedures & APOC](#12-procedures-apoc) - Built-in procedures, APOC core, periodic iterate
13. [Graph Algorithms](#13-graph-algorithms) - GDS projections, centrality, community detection, pathfinding, similarity
14. [Administration](#14-administration) - Databases, users, roles, privileges, backup, monitoring
15. [Drivers](#15-drivers) - Python, JavaScript, Java, and Go driver examples
16. [Data Modeling](#16-data-modeling) - Modeling patterns, refactoring, hierarchies, time series

## Prerequisites

- Docker Desktop (or Docker Engine + Compose v2) - this is the only hard requirement
- Neo4j 5.26 LTS is used throughout; notes call out features that need a newer release
- Basic familiarity with databases; no prior graph experience assumed
- Optional: a language runtime (Python/Node/Java/Go) if you want to run the driver examples in `15-drivers`

## Quick Start

```bash
cd Neo4j/00-setup
docker compose up -d
docker compose ps          # wait until the health check reports "healthy"
```

Open Neo4j Browser at <http://localhost:7474> and log in with `neo4j` / `tutorialpass`.

Then load the shared sample dataset that most chapters query:

```bash
docker exec -i neo4j-tutorial cypher-shell -u neo4j -p tutorialpass < SampleDataset.cypher
```

See `00-setup/README.md` for the full walkthrough, including the PowerShell equivalents.

## How to Run Examples

Every `.cypher` file is a list of statements separated by `;`, which `cypher-shell` can execute
straight from standard input:

```bash
# from the Neo4j/ directory
docker exec -i neo4j-tutorial cypher-shell -u neo4j -p tutorialpass < 01-basics/NodesAndLabels.cypher
```

PowerShell:

```powershell
Get-Content 01-basics\NodesAndLabels.cypher -Raw | docker exec -i neo4j-tutorial cypher-shell -u neo4j -p tutorialpass
```

Or paste individual statements into Neo4j Browser, which is the better way to *learn* - it draws
the graph you just matched. The helper scripts `00-setup/run-cypher.sh` and
`00-setup/run-cypher.ps1` wrap the commands above.

Administration commands (`CREATE DATABASE`, `CREATE USER`, `GRANT ...`) must run against the
`system` database. Those files say so in their header and are run with `-d system`.

## Dataset Convention

Two kinds of files, so that examples never clobber each other:

- **Read-only chapters** (01, 03-07, 09, 13) query the shared movie graph created by
  `00-setup/SampleDataset.cypher`. Load it once; reload it any time with
  `00-setup/ResetDatabase.cypher` followed by `SampleDataset.cypher`.
- **Write chapters** (02, 08, 10-12, 14-16) create their own scratch nodes under a distinct label
  (`:Demo`, `:Staging`, `:Temp...`) and delete them at the end of the file, leaving the sample
  graph untouched.

## Quick Reference

### The Property Graph Model

- **Node** - an entity. Drawn `()`, written `(p:Person {name: 'Ada'})`
- **Label** - a node's type/group. A node can have zero, one, or many: `(:Person:Employee)`
- **Relationship** - a *directed*, typed connection between two nodes: `-[:ACTED_IN {roles: ['Neo']}]->`
- **Property** - a key/value pair on a node or relationship
- **Traversal** - following relationships; the operation a graph database is optimized for

### Core Clauses

- **MATCH** - find patterns in the graph (the graph equivalent of `SELECT ... FROM ... JOIN`)
- **WHERE** - constrain a `MATCH`, `WITH`, or `OPTIONAL MATCH`
- **RETURN** - project results out of the query
- **CREATE** - unconditionally create nodes and relationships
- **MERGE** - match a pattern or create it if absent ("get or create")
- **SET / REMOVE** - add or drop properties and labels
- **DELETE / DETACH DELETE** - remove relationships and nodes
- **WITH** - pipe results from one query part to the next; the join between stages
- **UNWIND** - expand a list into rows
- **CALL** - invoke a procedure or run a subquery

### Pattern Syntax

```cypher
(n)                             // any node, bound to n
(n:Person)                      // node with label Person
(n:Person {name: 'Ada'})        // node with an inline property predicate
(a)-->(b)                       // any relationship, a to b
(a)-[r:KNOWS]->(b)              // typed relationship bound to r
(a)-[:KNOWS|FOLLOWS]->(b)       // either type
(a)-[:KNOWS*1..3]->(b)          // variable length, 1 to 3 hops
(a)-[:KNOWS]->{1,3}(b)          // quantified path pattern (Neo4j 5.9+)
(a)-[r]-(b)                     // undirected: traverse either way
p = (a)-[:KNOWS*]->(b)          // bind the whole path to p
```

### Index & Constraint Types

- **Range index** - the default; equality, range, prefix, and ordering
- **Text index** - `CONTAINS` and `ENDS WITH` on string properties
- **Point index** - spatial distance and bounding-box queries
- **Token lookup index** - label / relationship-type scans; created by default
- **Full-text index** - Lucene-backed scoring and analyzers
- **Vector index** - approximate nearest-neighbour over embeddings (5.13+)
- **Constraints** - uniqueness, property existence, node/relationship key, property type

## Learning Path

1. Start with **Setup** and get a container running with the sample data loaded
2. Work through **Basics** to internalize nodes, relationships, and pattern syntax
3. Practice **CRUD**, paying particular attention to how `MERGE` differs from `CREATE`
4. Learn **Matching** - variable-length traversal is the thing SQL cannot do cheaply
5. Add **Filtering** and **Clauses** to write real multi-stage queries
6. Reach for **Functions** and **Data Types** as reference material
7. Study **Indexes & Constraints**, then **Performance**; `PROFILE` every slow query
8. Use **Import & Export** to get your own data in
9. Understand **Transactions** before writing at scale
10. Explore **Procedures & APOC** and **Graph Algorithms** for analytics
11. Cover **Administration** for operating an instance
12. Connect an application with **Drivers**
13. Revisit **Data Modeling** once you have a feel for how queries traverse

## Best Practices

- Model relationships as first-class citizens; if you are storing a foreign key, you probably want a relationship
- Give relationships specific types (`ACTED_IN`, not `RELATED_TO`) - type filters are extremely cheap
- Always constrain the anchor of a query with a label plus an indexed property
- Create a uniqueness constraint for every business key; it also backs a range index
- Prefer `MERGE` on a single unique-constrained property, then `ON CREATE SET` / `ON MATCH SET`
- Use parameters (`$name`), never string concatenation - it enables plan caching and prevents injection
- Batch large writes with `CALL { ... } IN TRANSACTIONS` instead of one giant transaction
- `PROFILE` queries and watch for `AllNodesScan` or `NodeByLabelScan` on large labels
- Avoid unbounded variable-length patterns (`-[*]->`) on connected graphs
- Keep property values small; store blobs outside the database
- Name your indexes and constraints so migrations can drop them predictably
- Delete relationships before nodes, or use `DETACH DELETE`

## Additional Resources

- [Neo4j Documentation](https://neo4j.com/docs/)
- [Cypher Manual](https://neo4j.com/docs/cypher-manual/current/)
- [Cypher Cheat Sheet](https://neo4j.com/docs/cypher-cheat-sheet/current/)
- [APOC Documentation](https://neo4j.com/docs/apoc/current/)
- [Graph Data Science Library](https://neo4j.com/docs/graph-data-science/current/)
- [Neo4j Docker Operations Manual](https://neo4j.com/docs/operations-manual/current/docker/)
- [GraphAcademy - free courses](https://graphacademy.neo4j.com/)

---

Happy Learning! 🚀
