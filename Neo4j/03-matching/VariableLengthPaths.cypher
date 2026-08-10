// Variable-Length Paths
// Traversing an unknown number of hops - the thing a graph database exists to
// do, and the easiest way to hang one.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// Syntax
// ---------------------------------------------------------------------------
//   -[:REL*]->        1 or more hops, unbounded  (dangerous)
//   -[:REL*1..3]->    between 1 and 3 hops
//   -[:REL*..3]->     between 1 and 3 hops (lower bound defaults to 1)
//   -[:REL*2..]->     2 or more hops (unbounded upper - dangerous)
//   -[:REL*3]->       exactly 3 hops
//   -[:REL*0..2]->    0 to 2 hops; 0 means the start and end node may be the same
//   -[r:REL*1..3]->   r is bound to the LIST of relationships, not one

// Example 1: Exactly one hop - the same as a plain relationship
MATCH (a:User {name: 'alice'})-[:FOLLOWS*1]->(b:User)
RETURN b.name AS one_hop ORDER BY one_hop;

// Example 2: Exactly two hops
MATCH (a:User {name: 'alice'})-[:FOLLOWS*2]->(b:User)
RETURN DISTINCT b.name AS two_hops ORDER BY two_hops;

// Example 3: One to three hops - every reachable user within 3 steps
MATCH (a:User {name: 'alice'})-[:FOLLOWS*1..3]->(b:User)
RETURN DISTINCT b.name AS within_three ORDER BY within_three;

// Example 4: Zero hops includes the start node itself. Useful when "the node
// and its descendants" is the intent.
MATCH (a:User {name: 'alice'})-[:FOLLOWS*0..2]->(b:User)
RETURN DISTINCT b.name AS including_self ORDER BY including_self;

// ---------------------------------------------------------------------------
// The bound relationship variable is a LIST
// ---------------------------------------------------------------------------

// Example 5: r is a list of relationships, so r.since would be an error - use
// list functions or a comprehension.
MATCH p = (a:User {name: 'alice'})-[r:FOLLOWS*1..3]->(b:User {name: 'frank'})
RETURN [x IN r | x.since] AS since_dates,
       size(r)   AS hops,
       length(p) AS also_hops;

// Example 6: Filter on properties of every relationship along the path with
// the ALL predicate.
MATCH p = (a:User {name: 'alice'})-[r:FOLLOWS*1..3]->(b:User)
WHERE ALL(x IN r WHERE x.since >= date('2023-01-01'))
RETURN b.name AS reachable, size(r) AS hops
ORDER BY hops, reachable;

// Example 7: ANY / NONE / SINGLE work the same way
MATCH p = (a:User {name: 'alice'})-[r:FOLLOWS*1..3]->(b:User)
WHERE ANY(x IN r WHERE x.since > date('2023-06-01'))
RETURN DISTINCT b.name AS has_a_recent_hop
ORDER BY has_a_recent_hop;

// ---------------------------------------------------------------------------
// Path length and content
// ---------------------------------------------------------------------------

// Example 8: length() counts relationships, not nodes. A 3-hop path has 4
// nodes and length 3.
MATCH p = (a:User {name: 'alice'})-[:FOLLOWS*1..3]->(b:User {name: 'frank'})
RETURN length(p) AS hops,
       size(nodes(p)) AS node_count,
       [n IN nodes(p) | n.name] AS chain;

// Example 9: All distinct routes between two users, ordered shortest first
MATCH p = (a:User {name: 'alice'})-[:FOLLOWS*1..5]->(b:User {name: 'heidi'})
RETURN [n IN nodes(p) | n.name] AS route, length(p) AS hops
ORDER BY hops, route
LIMIT 10;

// Example 10: The intermediate nodes only - drop the endpoints
MATCH p = (a:User {name: 'alice'})-[:FOLLOWS*2..3]->(b:User {name: 'grace'})
RETURN [n IN nodes(p)[1..-1] | n.name] AS intermediates, length(p) AS hops
ORDER BY hops
LIMIT 5;

// ---------------------------------------------------------------------------
// Multiple relationship types
// ---------------------------------------------------------------------------

// Example 11: Any of several types, at any depth. This is the shape behind
// "how are these two things related at all?"
MATCH p = (a:Person {name: 'Keanu Reeves'})-[:ACTED_IN|DIRECTED*1..4]-(b:Person {name: 'Tom Hanks'})
RETURN [n IN nodes(p) | coalesce(n.name, n.title)] AS chain, length(p) AS hops
ORDER BY hops
LIMIT 5;

// Example 12: Undirected variable-length. Direction is dropped for the whole
// pattern, so it walks the graph both ways - far more expensive.
MATCH p = (a:Movie {title: 'The Matrix'})-[*1..2]-(other)
RETURN labels(other) AS neighbour_type, count(*) AS reachable
ORDER BY reachable DESC;

// ---------------------------------------------------------------------------
// Cycles
// ---------------------------------------------------------------------------
// Cypher's relationship-uniqueness rule means a variable-length path never
// reuses a relationship, so traversal terminates even in a cyclic graph. It
// may still visit the same NODE twice.

// Example 13: The FOLLOWS graph has cycles; this finds them
MATCH p = (u:User)-[:FOLLOWS*2..4]->(u)
RETURN u.name AS user, length(p) AS cycle_length,
       [n IN nodes(p) | n.name] AS cycle
ORDER BY cycle_length, user
LIMIT 10;

// Example 14: A path that revisits a node without revisiting a relationship
// is legal. Exclude it explicitly if you need simple paths only.
MATCH p = (a:User {name: 'alice'})-[:FOLLOWS*1..4]->(b:User)
WHERE size(nodes(p)) = size(apoc.coll.toSet(nodes(p)))
RETURN [n IN nodes(p) | n.name] AS simple_path, length(p) AS hops
ORDER BY hops
LIMIT 10;

// ---------------------------------------------------------------------------
// Cost - read this part
// ---------------------------------------------------------------------------
// Variable-length traversal is exponential in the branching factor. A pattern
// with average degree d and maximum depth k visits roughly d^k paths. On a
// social graph with d = 100:
//     *1..2   ->  10,000 paths
//     *1..3   ->  1,000,000 paths
//     *1..4   ->  100,000,000 paths
//
// Rules:
//   1. ALWAYS set an upper bound. `-[:REL*]->` on a connected graph will run
//      until the transaction times out.
//   2. Keep the bound as small as the question allows. Depth 4 is usually the
//      practical limit for interactive queries.
//   3. Anchor at least one end on an indexed property.
//   4. Use shortestPath when you want a route rather than all routes.
//   5. PROFILE it. Look at the db hits on the VarLengthExpand operator.

// Example 15: PROFILE a bounded traversal and read the row counts per operator
PROFILE
MATCH p = (a:User {name: 'alice'})-[:FOLLOWS*1..3]->(b:User)
RETURN count(p) AS paths_explored;

// Example 16: Compare against depth 5 on the same graph - note how the row
// count on the expand operator grows.
PROFILE
MATCH p = (a:User {name: 'alice'})-[:FOLLOWS*1..5]->(b:User)
RETURN count(p) AS paths_explored;

// Example 17: The unbounded form. Safe here because the sample graph is tiny;
// on real data this is how you take a database down.
// MATCH p = (a:User {name: 'alice'})-[:FOLLOWS*]->(b:User) RETURN count(p);

// ---------------------------------------------------------------------------
// Cheaper alternatives
// ---------------------------------------------------------------------------

// Example 18: If you only need reachability, not the paths, DISTINCT on the
// end node lets the planner stop expanding a branch early.
MATCH (a:User {name: 'alice'})-[:FOLLOWS*1..4]->(b:User)
RETURN DISTINCT b.name AS reachable
ORDER BY reachable;

// Example 19: If you need the shortest route, ask for it directly rather than
// generating all paths and sorting - see ShortestPath.cypher.
MATCH p = shortestPath((a:User {name: 'alice'})-[:FOLLOWS*..6]->(b:User {name: 'grace'}))
RETURN [n IN nodes(p) | n.name] AS route, length(p) AS hops;

// Example 20: For genuine breadth-first expansion with per-level control, APOC
// is more efficient and more configurable than a variable-length pattern.
MATCH (a:User {name: 'alice'})
CALL apoc.path.expandConfig(a, {
  relationshipFilter: 'FOLLOWS>',
  minLevel: 1,
  maxLevel: 3,
  uniqueness: 'NODE_GLOBAL'      // visit each node at most once overall
}) YIELD path
RETURN [n IN nodes(path) | n.name] AS route, length(path) AS hops
ORDER BY hops, route;

// Example 21: apoc.path.subgraphNodes - everything reachable, deduplicated,
// without materializing a path per route.
MATCH (a:User {name: 'alice'})
CALL apoc.path.subgraphNodes(a, {
  relationshipFilter: 'FOLLOWS>',
  maxLevel: 3
}) YIELD node
RETURN node.name AS reachable
ORDER BY reachable;
