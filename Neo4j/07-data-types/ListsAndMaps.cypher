// Lists and Maps
// Lists are storable; maps are not. Both are first-class values in queries,
// and maps are how drivers get nested results out of Cypher.
//
// Requires: 00-setup/SampleDataset.cypher
// Writes: creates and removes :Demo nodes.

// ---------------------------------------------------------------------------
// Lists
// ---------------------------------------------------------------------------

// Example 1: Literals, indexing, slicing
WITH ['a', 'b', 'c', 'd', 'e'] AS letters
RETURN letters,
       letters[0]     AS first,
       letters[-1]    AS last,
       letters[1..3]  AS slice,
       letters[..2]   AS first_two,
       letters[3..]   AS from_three,
       letters[99]    AS out_of_range_is_null,
       size(letters)  AS length;

// Example 2: Concatenation and membership
RETURN [1, 2] + [3, 4]   AS concatenated,
       [1, 2] + 3        AS append_single,
       2 IN [1, 2, 3]    AS contains,
       [1, 2] = [1, 2]   AS list_equality,
       [1, 2] = [2, 1]   AS order_matters;

// Example 3: Lists as properties - homogeneous only, no nulls, no nesting
CREATE (d:Demo:Item {
  name: 'demo',
  tags: ['red', 'green', 'blue'],
  scores: [10, 20, 30],
  flags: [true, false]
})
RETURN properties(d) AS stored;

// Example 4: Update a list property - lists are immutable values, so you build
// a new one and assign it
MATCH (d:Demo:Item)
SET d.tags = d.tags + ['yellow']
RETURN d.tags AS appended;

MATCH (d:Demo:Item)
SET d.tags = [t IN d.tags WHERE t <> 'green']
RETURN d.tags AS with_green_removed;

MATCH (d:Demo:Item)
SET d.tags = apoc.coll.toSet(d.tags + ['red', 'purple'])
RETURN d.tags AS deduplicated_union;

// Example 5: Query a list property
MATCH (p:Person)-[r:ACTED_IN]->(m:Movie)
WHERE 'Neo' IN r.roles
RETURN p.name, m.title, r.roles;

MATCH (p:Person)-[r:ACTED_IN]->(m:Movie)
WHERE ANY(role IN r.roles WHERE role CONTAINS 'Agent')
RETURN p.name, m.title, r.roles;

MATCH (p:Person)-[r:ACTED_IN]->(m:Movie)
WHERE size(r.roles) > 1
RETURN p.name, m.title, size(r.roles) AS role_count;

// Example 6: Indexing a list property. A range index on a list supports
// equality on the WHOLE list, not membership - so `'Neo' IN r.roles` still
// scans. If you need indexed membership, model the roles as nodes.
MATCH (p:Person)-[r:ACTED_IN]->(m:Movie)
WHERE r.roles = ['Neo']
RETURN p.name, m.title;

// ---------------------------------------------------------------------------
// Maps
// ---------------------------------------------------------------------------

// Example 7: Map literals and access
WITH {name: 'Ada', born: 1815, tags: ['pioneer', 'mathematician']} AS m
RETURN m,
       m.name          AS dot_access,
       m['born']       AS bracket_access,
       m.missing       AS missing_key_is_null,
       keys(m)         AS key_list,
       size(keys(m))   AS key_count;

// Example 8: Nested maps and lists are fine as VALUES
RETURN {
  movie: 'The Matrix',
  year: 1999,
  cast: [
    {name: 'Keanu Reeves', role: 'Neo'},
    {name: 'Carrie-Anne Moss', role: 'Trinity'}
  ],
  meta: {studio: 'Warner Bros.', genres: ['Action', 'Sci-Fi']}
} AS nested;

// Example 9: A map cannot be a PROPERTY. Uncomment to see the error.
// MATCH (d:Demo:Item) SET d.metadata = {a: 1};

// ---------------------------------------------------------------------------
// Map projections
// ---------------------------------------------------------------------------
// Shorthand for building a map from a node's properties.

// Example 10: Named properties
MATCH (m:Movie {title: 'The Matrix'})
RETURN m {.title, .released, .runtime} AS projection;

// Example 11: Everything
MATCH (m:Movie {title: 'Speed'})
RETURN m {.*} AS all_properties;

// Example 12: Extra computed keys alongside the projected ones
MATCH (m:Movie {title: 'Cloud Atlas'})
RETURN m {
  .title,
  .released,
  profit: m.revenue - m.budget,
  hours: round(m.runtime / 60.0, 2),
  isLong: m.runtime > 150
} AS enriched;

// Example 13: Everything plus extras
MATCH (m:Movie {title: 'Apollo 13'})
RETURN m {.*, profit: m.revenue - m.budget} AS all_plus_computed;

// Example 14: Projecting from a variable that is not a node
WITH {a: 1, b: 2, c: 3} AS source
RETURN source {.a, .b} AS subset;

// ---------------------------------------------------------------------------
// Nested results - the API-shaped query
// ---------------------------------------------------------------------------

// Example 15: One movie, fully expanded, in a single row
MATCH (m:Movie {title: 'The Matrix'})
RETURN m {
  .title,
  .released,
  .tagline,
  genres:    [(m)-[:IN_GENRE]->(g:Genre) | g.name],
  studio:    head([(m)-[:PRODUCED_BY]->(s:Studio) | s.name]),
  directors: [(m)<-[:DIRECTED]-(p:Person) | p {.name, .born}],
  cast:      [(m)<-[r:ACTED_IN]-(p:Person) | p {.name, roles: r.roles, billing: r.billing}]
} AS movie;

// Example 16: Two levels deep
MATCH (s:Studio {name: 'Warner Bros.'})
RETURN s {
  .name,
  .country,
  films: [(m:Movie)-[:PRODUCED_BY]->(s) | m {
    .title,
    .released,
    genres: [(m)-[:IN_GENRE]->(g:Genre) | g.name],
    leadActor: head([(m)<-[r:ACTED_IN]-(p:Person) WHERE r.billing = 1 | p.name])
  }]
} AS studio;

// Example 17: A collection of projections
MATCH (u:User)
RETURN collect(u {
  .name,
  .joined,
  ratings: [(u)-[r:RATED]->(m:Movie) | {title: m.title, stars: r.stars}]
}) AS users;

// ---------------------------------------------------------------------------
// APOC map functions
// ---------------------------------------------------------------------------

// Example 18: Merge, filter, and reshape
WITH {a: 1, b: 2, c: 3} AS base
RETURN apoc.map.merge(base, {c: 30, d: 4})         AS merged,
       apoc.map.submap(base, ['a', 'b'])           AS submap,
       apoc.map.removeKeys(base, ['b'])            AS removed,
       apoc.map.clean(
         {a: 1, b: null, c: ''}, [], [null, ''])   AS cleaned;

// Example 19: Build a map from lists or pairs
RETURN apoc.map.fromLists(['a', 'b'], [1, 2])              AS from_lists,
       apoc.map.fromPairs([['a', 1], ['b', 2]])            AS from_pairs,
       apoc.map.fromValues(['a', 1, 'b', 2])               AS from_flat_list;

// Example 20: Back to lists
WITH {a: 1, b: 2, c: 3} AS m
RETURN keys(m)                     AS key_list,
       [k IN keys(m) | m[k]]       AS value_list,
       [k IN keys(m) | {k: k, v: m[k]}] AS entry_list;

// Example 21: Group rows into a map keyed by a property
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
WITH g.name AS genre, collect(m.title) AS titles
RETURN apoc.map.fromLists(collect(genre), collect(titles)) AS by_genre;

// Example 22: apoc.map.groupBy does the same in one call
MATCH (m:Movie) WHERE m.released = 2003
WITH collect(m {.title, .released, .runtime}) AS films
RETURN apoc.map.groupBy(films, 'title') AS keyed_by_title;

// ---------------------------------------------------------------------------
// JSON
// ---------------------------------------------------------------------------

// Example 23: Serialize and deserialize
WITH {title: 'The Matrix', year: 1999, genres: ['Action', 'Sci-Fi']} AS m
WITH apoc.convert.toJson(m) AS json
RETURN json,
       apoc.convert.fromJsonMap(json) AS back_to_map;

RETURN apoc.convert.fromJsonList('[1, 2, 3]') AS list_from_json;

// Example 24: Store JSON as a string property when the structure is opaque.
// You lose indexability and queryability - use sparingly.
MATCH (d:Demo:Item)
SET d.payload = apoc.convert.toJson({source: 'import', batch: 7})
RETURN d.payload AS stored, apoc.convert.fromJsonMap(d.payload).batch AS extracted;

// ---------------------------------------------------------------------------
// Modelling advice
// ---------------------------------------------------------------------------
// Use a LIST property when:
//   - the values are simple, small in number, and always read together
//   - you never need to query "which nodes contain value X" at scale
//   - the values have no properties of their own
//
// Use RELATED NODES when:
//   - you need an index on the individual values
//   - the values have attributes (a role has a billing order, a tag has a
//     colour and an owner)
//   - the same value is shared across many nodes and you want to traverse it
//   - the list would grow unboundedly

// Example 25: The list version - fast to read, impossible to index by member
MATCH (p:Person)-[r:ACTED_IN]->(m:Movie {title: 'Cloud Atlas'})
RETURN p.name, r.roles;

// Example 26: The node version - what you would build if roles mattered
CREATE (c1:Demo:Character {name: 'Zachry'}),
       (c2:Demo:Character {name: 'Dr. Henry Goose'}),
       (a:Demo:Actor {name: 'Tom Hanks'}),
       (a)-[:PLAYED {order: 1}]->(c1),
       (a)-[:PLAYED {order: 2}]->(c2);

MATCH (a:Demo:Actor)-[r:PLAYED]->(c:Demo:Character)
RETURN a.name, c.name AS character, r.order
ORDER BY r.order;

// Now "who played Zachry?" is an index seek rather than a scan of every
// roles list in the database.

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
MATCH (n:Demo) DETACH DELETE n;

MATCH (n:Demo) RETURN count(n) AS demo_nodes_remaining;
