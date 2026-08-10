// Quantified Path Patterns (QPP)
// The GQL-standard replacement for variable-length relationships, added in
// Neo4j 5.9. More expressive: you can repeat a whole multi-hop pattern, and
// you can filter inside the repetition.
//
// Requires: Neo4j 5.9+ and 00-setup/SampleDataset.cypher
// Read-only.
//
// If your server predates 5.9, use the -[:REL*1..3]-> forms in
// VariableLengthPaths.cypher instead; they remain fully supported.

// ---------------------------------------------------------------------------
// Quantifiers
// ---------------------------------------------------------------------------
//   {n}      exactly n repetitions
//   {n,m}    between n and m
//   {n,}     n or more        (unbounded - use with care)
//   {,m}     0 to m
//   +        1 or more        (shorthand for {1,})
//   *        0 or more        (shorthand for {0,})
//
// A quantifier attaches either to a relationship pattern or to a whole
// parenthesized path pattern.

// ---------------------------------------------------------------------------
// Quantified relationships
// ---------------------------------------------------------------------------

// Example 1: The direct translation of -[:FOLLOWS*1..3]->
MATCH (a:User {name: 'alice'})-[:FOLLOWS]->{1,3}(b:User)
RETURN DISTINCT b.name AS reachable
ORDER BY reachable;

// Example 2: Exactly two hops
MATCH (a:User {name: 'alice'})-[:FOLLOWS]->{2}(b:User)
RETURN DISTINCT b.name AS exactly_two_hops
ORDER BY exactly_two_hops;

// Example 3: One or more, bounded by a WHERE on the end node so it terminates
// somewhere sensible
MATCH (a:User {name: 'alice'})-[:FOLLOWS]->{1,4}(b:User)
WHERE b.joined >= date('2023-01-01')
RETURN DISTINCT b.name AS recent_joiners_reachable
ORDER BY recent_joiners_reachable;

// ---------------------------------------------------------------------------
// Quantified path patterns - repeating a whole shape
// ---------------------------------------------------------------------------
// This is what variable-length relationships cannot do: repeat a pattern that
// spans more than one relationship.

// Example 4: Repeat a two-hop shape. "Actor to co-actor" repeated 1-2 times,
// i.e. the co-actors of my co-actors.
MATCH (start:Person {name: 'Keanu Reeves'})
      ((a:Person)-[:ACTED_IN]->(:Movie)<-[:ACTED_IN]-(b:Person)){1,2}
      (end:Person)
WHERE end <> start
RETURN DISTINCT end.name AS co_actor_network
ORDER BY co_actor_network;

// Example 5: Group variables. A variable declared inside a quantified pattern
// becomes a LIST outside it, holding one entry per repetition.
MATCH p = (start:User {name: 'alice'})
          ((from:User)-[f:FOLLOWS]->(to:User)){1,3}
          (end:User {name: 'frank'})
RETURN [n IN from | n.name] AS from_chain,
       [n IN to   | n.name] AS to_chain,
       [r IN f    | r.since] AS since_dates,
       length(p) AS hops;

// Example 6: Predicates INSIDE the repetition - checked at every step, so the
// traversal prunes early rather than filtering at the end.
MATCH (start:User {name: 'alice'})
      ((from:User)-[f:FOLLOWS]->(to:User) WHERE f.since >= date('2023-01-01')){1,3}
      (end:User)
RETURN DISTINCT end.name AS reachable_via_recent_follows
ORDER BY reachable_via_recent_follows;

// Example 7: A predicate relating consecutive steps - strictly increasing
// follow dates along the path. Variable-length patterns cannot express this
// at all; you would have to post-filter with ALL/reduce.
MATCH (start:User {name: 'alice'})
      ((from:User)-[f:FOLLOWS]->(to:User)){2,4}
      (end:User)
WHERE ALL(i IN range(0, size(f) - 2) WHERE f[i].since < f[i + 1].since)
RETURN [n IN from | n.name] + [end.name] AS increasing_date_path,
       [r IN f | toString(r.since)] AS dates;

// ---------------------------------------------------------------------------
// Mixing quantified and fixed segments
// ---------------------------------------------------------------------------

// Example 8: A fixed hop, then a repeated one, then another fixed hop
MATCH (u:User {name: 'alice'})-[:RATED]->(m:Movie)
      -[:IN_GENRE]->{1}(g:Genre)
RETURN DISTINCT g.name AS genres_alice_rated
ORDER BY g.name;

// Example 9: Anchor, repeat, then branch out
MATCH (start:User {name: 'alice'})-[:FOLLOWS]->{1,2}(peer:User)-[r:RATED]->(m:Movie)
WHERE r.stars >= 4
RETURN m.title AS recommended_by_network,
       count(DISTINCT peer) AS peers,
       round(avg(r.stars), 2) AS avg_stars
ORDER BY peers DESC, avg_stars DESC, recommended_by_network
LIMIT 10;

// ---------------------------------------------------------------------------
// Path selectors - SHORTEST (Neo4j 5.21+)
// ---------------------------------------------------------------------------
// GQL path selectors sit in front of a pattern and choose which of the
// matching paths to keep. They compose with quantified patterns, which the
// older shortestPath() function does not.

// Example 10: ANY SHORTEST - one shortest path per endpoint pair
MATCH p = ANY SHORTEST (a:User {name: 'alice'})-[:FOLLOWS]->+(b:User {name: 'heidi'})
RETURN [n IN nodes(p) | n.name] AS route, length(p) AS hops;

// Example 11: ALL SHORTEST - every path tied for shortest
MATCH p = ALL SHORTEST (a:User {name: 'alice'})-[:FOLLOWS]->+(b:User {name: 'grace'})
RETURN [n IN nodes(p) | n.name] AS route, length(p) AS hops;

// Example 12: SHORTEST k - the k shortest, useful for alternatives
MATCH p = SHORTEST 3 (a:User {name: 'alice'})-[:FOLLOWS]->+(b:User {name: 'heidi'})
RETURN [n IN nodes(p) | n.name] AS route, length(p) AS hops
ORDER BY hops;

// Example 13: SHORTEST k GROUPS - the k shortest lengths, with all ties at
// each length
MATCH p = SHORTEST 2 GROUPS (a:User {name: 'alice'})-[:FOLLOWS]->+(b:User)
RETURN b.name AS destination, length(p) AS hops, [n IN nodes(p) | n.name] AS route
ORDER BY destination, hops
LIMIT 15;

// Example 14: A path selector combined with an inline predicate - shortest
// route that only uses follows established since 2023
MATCH p = ANY SHORTEST (
  (a:User {name: 'alice'})
  ((x:User)-[f:FOLLOWS]->(y:User) WHERE f.since >= date('2023-01-01'))+
  (b:User {name: 'grace'})
)
RETURN [n IN nodes(p) | n.name] AS constrained_route, length(p) AS hops;

// ---------------------------------------------------------------------------
// QPP vs variable-length relationships
// ---------------------------------------------------------------------------
//
//   Variable-length -[:REL*1..3]->     Quantified -[:REL]->{1,3}
//   ------------------------------     -------------------------
//   one relationship type sequence     any pattern, repeated
//   filter only after the fact         filter inside the repetition
//   r is a list of relationships       group variables per element
//   TRAIL semantics (no repeated       TRAIL semantics as well
//     relationship)
//   available in every version         Neo4j 5.9+
//
// Both refuse to reuse a relationship within one path, so both terminate on
// cyclic graphs. Neither deduplicates NODES unless you ask.

// Example 15: The same question, both ways
MATCH (a:User {name: 'alice'})-[:FOLLOWS*1..3]->(b:User)
RETURN DISTINCT b.name AS via_var_length ORDER BY via_var_length;

MATCH (a:User {name: 'alice'})-[:FOLLOWS]->{1,3}(b:User)
RETURN DISTINCT b.name AS via_qpp ORDER BY via_qpp;

// ---------------------------------------------------------------------------
// Performance
// ---------------------------------------------------------------------------
// The same warning applies as for variable-length patterns: bound the upper
// quantifier. The advantage of a QPP is that an inline WHERE prunes during
// expansion instead of after it, so a selective predicate makes a QPP
// dramatically cheaper than the post-filtered equivalent.

// Example 16: Post-filtered - expands everything, then discards
PROFILE
MATCH (a:User {name: 'alice'})-[r:FOLLOWS*1..3]->(b:User)
WHERE ALL(x IN r WHERE x.since >= date('2023-06-01'))
RETURN count(*) AS paths;

// Example 17: Pruned during expansion - the predicate is evaluated per step
PROFILE
MATCH (a:User {name: 'alice'})
      ((x:User)-[f:FOLLOWS]->(y:User) WHERE f.since >= date('2023-06-01')){1,3}
      (b:User)
RETURN count(*) AS paths;
