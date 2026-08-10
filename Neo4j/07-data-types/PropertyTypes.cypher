// Property Types
// What can and cannot be stored on a node or relationship, and how Cypher's
// type system behaves.
//
// Writes: creates and removes :Demo nodes.

// ---------------------------------------------------------------------------
// The storable types
// ---------------------------------------------------------------------------
//   BOOLEAN
//   INTEGER          64-bit signed
//   FLOAT            64-bit IEEE-754
//   STRING           UTF-16 internally, no length limit
//   POINT            2D/3D, cartesian or WGS-84
//   DATE, TIME, LOCAL TIME, DATETIME, LOCAL DATETIME, DURATION
//   LIST             homogeneous, of any of the above
//
// NOT storable as a property:
//   null             absence is the only representation
//   MAP              use a related node, or serialize
//   nested LIST      flatten, or model as nodes
//   NODE / RELATIONSHIP / PATH   these exist only in query results

// Example 1: One of each storable type
CREATE (d:Demo:Types {
  aBoolean:       true,
  anInteger:      42,
  aFloat:         3.14159,
  aString:        'hello',
  aPoint:         point({latitude: 51.5074, longitude: -0.1278}),
  aDate:          date('2024-06-01'),
  aTime:          time('14:30:00Z'),
  aLocalTime:     localtime('14:30:00'),
  aDateTime:      datetime('2024-06-01T14:30:00Z'),
  aLocalDateTime: localdatetime('2024-06-01T14:30:00'),
  aDuration:      duration({days: 30, hours: 12}),
  intList:        [1, 2, 3],
  stringList:     ['a', 'b', 'c'],
  boolList:       [true, false]
})
RETURN properties(d) AS all_types;

// Example 2: Inspect the stored types
MATCH (d:Demo:Types)
UNWIND keys(d) AS key
RETURN key, valueType(d[key]) AS type
ORDER BY key;

// ---------------------------------------------------------------------------
// What is rejected
// ---------------------------------------------------------------------------

// Example 3: A map property is an error. Uncomment to see it.
// MATCH (d:Demo:Types) SET d.aMap = {a: 1, b: 2};

// Example 4: A nested list is an error too.
// MATCH (d:Demo:Types) SET d.nested = [[1, 2], [3, 4]];

// Example 5: A null property is not stored - it removes the key
MATCH (d:Demo:Types)
SET d.willVanish = 'here'
SET d.willVanish = null
RETURN 'willVanish' IN keys(d) AS key_exists;

// Example 6: A list containing null is rejected
// MATCH (d:Demo:Types) SET d.withNull = [1, null, 3];

// Example 7: Lists must be homogeneous. Mixed numeric types are widened to
// float; genuinely mixed types are rejected.
MATCH (d:Demo:Types)
SET d.widened = [1, 2.5, 3]
RETURN d.widened AS stored, valueType(d.widened) AS type;

// MATCH (d:Demo:Types) SET d.mixed = [1, 'two'];   // error

// Example 8: An empty list is fine and stores as an empty list
MATCH (d:Demo:Types)
SET d.emptyList = []
RETURN d.emptyList AS stored, valueType(d.emptyList) AS type;

// ---------------------------------------------------------------------------
// Working around the map restriction
// ---------------------------------------------------------------------------

// Example 9: Flatten a map into prefixed properties - queryable and indexable
MATCH (d:Demo:Types)
SET d.address_street = '221B Baker Street',
    d.address_city   = 'London',
    d.address_postcode = 'NW1 6XE'
RETURN [k IN keys(d) WHERE k STARTS WITH 'address_' | k + '=' + d[k]] AS flattened;

// Example 10: Or model it as a related node - the graph-native answer, and the
// only one that lets you query or share the address itself
CREATE (a:Demo:Address {street: '221B Baker Street', city: 'London', postcode: 'NW1 6XE'});

MATCH (d:Demo:Types), (a:Demo:Address)
CREATE (d)-[:HAS_ADDRESS]->(a);

MATCH (d:Demo:Types)-[:HAS_ADDRESS]->(a:Demo:Address)
RETURN d.aString AS node, properties(a) AS address;

// Example 11: Or serialize to a string, when the structure is genuinely opaque
// and never queried. You lose indexability - only do this for blobs.
MATCH (d:Demo:Types)
SET d.metadata = apoc.convert.toJson({source: 'import', batch: 7, tags: ['a', 'b']})
RETURN d.metadata AS stored_json,
       apoc.convert.fromJsonMap(d.metadata) AS parsed_back;

// Example 12: Parallel lists as a poor man's map. Fragile - the lists can
// drift out of sync - but occasionally the pragmatic choice.
MATCH (d:Demo:Types)
SET d.scoreKeys = ['speed', 'accuracy', 'cost'],
    d.scoreVals = [9, 7, 4]
RETURN apoc.map.fromLists(d.scoreKeys, d.scoreVals) AS reconstructed;

// ---------------------------------------------------------------------------
// Type coercion
// ---------------------------------------------------------------------------

// Example 13: Integers widen to float in mixed arithmetic; floats never
// narrow implicitly
RETURN 1 + 2       AS int_plus_int,
       1 + 2.0     AS int_plus_float,
       valueType(1 + 2)   AS int_result_type,
       valueType(1 + 2.0) AS float_result_type;

// Example 14: Comparison across numeric types works; across other types it
// returns null rather than erroring
RETURN 1 = 1.0        AS numeric_equality,
       1 < 2.5        AS numeric_ordering,
       1 = '1'        AS int_vs_string,
       [1, 2] = [1, 2] AS list_equality,
       {a: 1} = {a: 1} AS map_equality;

// Example 15: Explicit conversion is required for string concatenation
MATCH (d:Demo:Types)
RETURN d.aString + ' ' + toString(d.anInteger) AS concatenated;

// ---------------------------------------------------------------------------
// Type constraints (Neo4j 5.9+)
// ---------------------------------------------------------------------------
// The database can enforce a property's type. Fully covered in
// 08-indexes-constraints/TypeConstraints.cypher.

// Example 16: Type constraints are an ENTERPRISE feature, so the statement
// below fails on the Community image this tutorial uses. Shown for reference.
//
//   CREATE CONSTRAINT demo_int_type IF NOT EXISTS
//   FOR (d:Demo) REQUIRE d.anInteger IS :: INTEGER;
//
//   MATCH (d:Demo:Types) SET d.anInteger = 'not a number';  // now rejected
//
//   DROP CONSTRAINT demo_int_type IF EXISTS;

// On Community, enforce types in the application layer, or audit them with a
// query - the type predicate itself works in every edition:
MATCH (d:Demo:Types)
WHERE NOT d.anInteger IS :: INTEGER
RETURN d.aString AS node_with_wrong_type;

// ---------------------------------------------------------------------------
// Choosing types
// ---------------------------------------------------------------------------
//   Identifiers      STRING (a UUID) or INTEGER - both index well
//   Money            INTEGER minor units (cents). Never FLOAT.
//   Timestamps       DATETIME if the instant matters and zones differ;
//                    LOCAL DATETIME for wall-clock times; DATE for days
//   Enumerations     STRING for a handful of values; a related node when the
//                    value itself has properties or you want to traverse to it
//   Free text        STRING plus a full-text index
//   Coordinates      POINT, with a point index
//   Embeddings       LIST<FLOAT> plus a vector index (5.13+)
//   Flags            BOOLEAN, or a LABEL if you often filter on it - a label
//                    lookup is far cheaper than a property scan

// Example 17: Boolean property vs label. The label version can use the token
// index; the property version scans.
CREATE (:Demo:Flagged {name: 'via label'});
CREATE (:Demo {name: 'via property', isFlagged: true});

EXPLAIN MATCH (d:Demo:Flagged) RETURN d.name;
EXPLAIN MATCH (d:Demo) WHERE d.isFlagged = true RETURN d.name;

// ---------------------------------------------------------------------------
// Storage notes
// ---------------------------------------------------------------------------
// - Small values (short strings, numbers, dates) are stored inline in the
//   property record; larger ones spill into a dynamic store and cost an extra
//   read. Keep hot properties small.
// - A list is stored as one value; reading one element reads the whole list.
// - Property keys are interned globally, so a consistent naming scheme costs
//   nothing extra but a chaotic one bloats the token store.
// - Never store large blobs (images, documents) as properties. Store a URI.

// Example 18: Property count per node - a rough proxy for record size
MATCH (n)
RETURN labels(n) AS labels,
       round(avg(size(keys(n))), 1) AS avg_properties,
       max(size(keys(n))) AS max_properties
ORDER BY avg_properties DESC;

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
MATCH (n:Demo) DETACH DELETE n;

MATCH (n:Demo) RETURN count(n) AS demo_nodes_remaining;
