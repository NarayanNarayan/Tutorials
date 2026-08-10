// Properties
// Reading, writing, and reasoning about key/value data on nodes and relationships.
//
// Requires: 00-setup/SampleDataset.cypher
// Writes: creates and removes :Demo nodes; the sample graph is untouched.

// ---------------------------------------------------------------------------
// Reading properties
// ---------------------------------------------------------------------------

// Example 1: Dot notation. A missing property yields null - never an error.
MATCH (m:Movie {title: 'The Matrix'})
RETURN m.title, m.released, m.budget, m.doesNotExist;

// Example 2: Bracket notation, for keys that are not valid identifiers or
// that are computed at runtime.
MATCH (m:Movie {title: 'The Matrix'})
RETURN m['title'] AS title, m['released'] AS released;

// Example 3: A dynamic key from a parameter or expression
WITH 'runtime' AS chosenKey
MATCH (m:Movie {title: 'Cloud Atlas'})
RETURN chosenKey AS key, m[chosenKey] AS value;

// Example 4: The whole property map, and just the keys
MATCH (m:Movie {title: 'Speed'})
RETURN properties(m) AS all_properties, keys(m) AS key_names;

// Example 5: Relationship properties work identically
MATCH (:Person {name: 'Tom Hanks'})-[r:ACTED_IN]->(m:Movie {title: 'Cloud Atlas'})
RETURN r.roles, r.billing, properties(r) AS all_properties;

// ---------------------------------------------------------------------------
// Schema-optional: not every node of a label has every property
// ---------------------------------------------------------------------------

// Example 6: Which movies are missing a tagline? Use IS NULL, not exists().
// (The exists(n.prop) function was removed in Neo4j 5.)
MATCH (m:Movie)
WHERE m.tagline IS NULL
RETURN m.title AS movie_without_tagline;

// Example 7: The inverse, and the count of each
MATCH (m:Movie)
RETURN count(*) AS movies,
       count(m.tagline) AS with_tagline,       // count(expr) skips nulls
       count(*) - count(m.tagline) AS without_tagline;

// Example 8: Property coverage across a label - useful when profiling
// unfamiliar data.
MATCH (m:Movie)
UNWIND keys(m) AS key
RETURN key, count(*) AS nodes_having_it
ORDER BY nodes_having_it DESC, key;

// ---------------------------------------------------------------------------
// Writing properties
// ---------------------------------------------------------------------------

// Example 9: SET one property
CREATE (d:Demo {name: 'Prop Demo'});

MATCH (d:Demo {name: 'Prop Demo'})
SET d.status = 'active'
RETURN properties(d) AS after;

// Example 10: SET several at once from a map. `+=` merges: existing keys not
// mentioned in the map are left alone.
MATCH (d:Demo {name: 'Prop Demo'})
SET d += {tier: 'gold', score: 42}
RETURN properties(d) AS after_merge;

// Example 11: `=` REPLACES the entire property map. Everything not in the map
// is removed - including, here, the name we were matching on.
MATCH (d:Demo {name: 'Prop Demo'})
SET d = {name: 'Prop Demo', replaced: true}
RETURN properties(d) AS after_replace;

// Example 12: Setting a property to null removes it. These are equivalent:
MATCH (d:Demo {name: 'Prop Demo'})
SET d.temporary = 'gone soon'
SET d.temporary = null
RETURN keys(d) AS keys_after_null;

MATCH (d:Demo {name: 'Prop Demo'})
SET d.alsoTemporary = 'gone soon'
REMOVE d.alsoTemporary
RETURN keys(d) AS keys_after_remove;

// Example 13: Compute a new value from the old one
MATCH (d:Demo {name: 'Prop Demo'})
SET d.visits = coalesce(d.visits, 0) + 1
RETURN d.visits AS visits;

MATCH (d:Demo {name: 'Prop Demo'})
SET d.visits = coalesce(d.visits, 0) + 1
RETURN d.visits AS visits_again;

// ---------------------------------------------------------------------------
// Allowed property types
// ---------------------------------------------------------------------------
// A property value must be one of:
//   BOOLEAN, INTEGER (64-bit), FLOAT (64-bit), STRING
//   POINT (2D/3D, cartesian or WGS-84)
//   DATE, TIME, LOCAL TIME, DATETIME, LOCAL DATETIME, DURATION
//   a homogeneous LIST of any of the above
//
// A property may NOT be null (that means "absent"), a map, or a nested list.
// Those belong in separate nodes - see 16-data-modeling.

// Example 14: One of each
MATCH (d:Demo {name: 'Prop Demo'})
SET d.aBoolean  = true,
    d.anInteger = 42,
    d.aFloat    = 3.14159,
    d.aString   = 'hello',
    d.aPoint    = point({latitude: 51.5074, longitude: -0.1278}),
    d.aDate     = date('2024-06-01'),
    d.aDateTime = datetime('2024-06-01T09:30:00Z'),
    d.aDuration = duration({days: 30}),
    d.aList     = [1, 2, 3]
RETURN properties(d) AS typed_properties;

// Example 15: valueType() reports the exact stored type (Neo4j 5.x)
MATCH (d:Demo {name: 'Prop Demo'})
RETURN valueType(d.anInteger) AS int_type,
       valueType(d.aFloat)    AS float_type,
       valueType(d.aList)     AS list_type,
       valueType(d.aDate)     AS date_type;

// Example 16: A nested list is rejected. Uncomment to see the error:
// MATCH (d:Demo {name: 'Prop Demo'}) SET d.nested = [[1, 2], [3, 4]];

// Example 17: A map is rejected too. Store it as a related node, or serialize
// it to a string if it is genuinely opaque.
// MATCH (d:Demo {name: 'Prop Demo'}) SET d.map = {a: 1};

// Example 18: Lists must be homogeneous in storage. A mixed list is coerced
// to a list of strings, or rejected - do not rely on it.
MATCH (d:Demo {name: 'Prop Demo'})
SET d.numbers = [1, 2, 3]
RETURN d.numbers AS stored, valueType(d.numbers) AS type;

// ---------------------------------------------------------------------------
// Working with property lists
// ---------------------------------------------------------------------------

// Example 19: Index into a list property, and slice it
MATCH (p:Person {name: 'Tom Hanks'})-[r:ACTED_IN]->(m:Movie {title: 'Cloud Atlas'})
RETURN r.roles        AS all_roles,
       r.roles[0]     AS first_role,
       r.roles[-1]    AS last_role,
       size(r.roles)  AS how_many;

// Example 20: Membership test with IN
MATCH (p:Person)-[r:ACTED_IN]->(m:Movie)
WHERE 'Neo' IN r.roles
RETURN p.name AS actor, m.title AS movie;

// Example 21: Append to a list property. Lists are immutable values, so you
// build a new one and assign it.
MATCH (d:Demo {name: 'Prop Demo'})
SET d.numbers = d.numbers + [4, 5]
RETURN d.numbers AS appended;

// ---------------------------------------------------------------------------
// Parameters - always prefer these to string concatenation
// ---------------------------------------------------------------------------
// Parameters keep the query text constant so the plan cache can be reused, and
// they make injection impossible. In cypher-shell:
//
//   :param title => 'The Matrix'
//   MATCH (m:Movie {title: $title}) RETURN m.released;
//
// A whole map can be a parameter too:
//   :param props => {title: 'X', released: 2024}
//   CREATE (m:Movie) SET m = $props;

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
MATCH (n:Demo) DETACH DELETE n;

MATCH (n:Demo) RETURN count(n) AS demo_nodes_remaining;
