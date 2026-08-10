// Scalar Functions
// Functions that take values and return a single value: coalesce, type
// inspection, graph element accessors, and conversions.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// coalesce
// ---------------------------------------------------------------------------

// Example 1: The first non-null argument
RETURN coalesce(null, null, 'third', 'fourth') AS first_non_null,
       coalesce(null, null) AS all_null;

// Example 2: Display defaults
MATCH (m:Movie)
RETURN m.title, coalesce(m.tagline, '(no tagline)') AS tagline
ORDER BY m.title
LIMIT 8;

// Example 3: Fallback across heterogeneous nodes
MATCH (n)
RETURN coalesce(n.name, n.title) AS display, labels(n) AS labels
ORDER BY display
LIMIT 10;

// Example 4: Accumulate-or-initialize
MATCH (m:Movie {title: 'The Matrix'})
RETURN coalesce(m.viewCount, 0) + 1 AS next_count;

// ---------------------------------------------------------------------------
// Graph element accessors
// ---------------------------------------------------------------------------

// Example 5: Node accessors
MATCH (m:Movie {title: 'The Matrix'})
RETURN elementId(m)   AS element_id,
       labels(m)      AS labels,
       keys(m)        AS property_keys,
       properties(m)  AS property_map;

// Example 6: Relationship accessors
MATCH (p:Person {name: 'Keanu Reeves'})-[r:ACTED_IN]->(m:Movie {title: 'The Matrix'})
RETURN elementId(r)      AS element_id,
       type(r)           AS relationship_type,
       startNode(r).name AS start_node,
       endNode(r).title  AS end_node,
       properties(r)     AS property_map;

// Example 7: Path accessors
MATCH p = (a:User {name: 'alice'})-[:FOLLOWS*1..3]->(b:User {name: 'frank'})
RETURN length(p)                         AS hops,
       size(nodes(p))                    AS node_count,
       [n IN nodes(p) | n.name]          AS node_chain,
       [r IN relationships(p) | type(r)] AS rel_chain;

// Example 8: elementId is not a business key. It is stable within a database
// but is reused after deletion and differs across instances. Never persist it.
MATCH (m:Movie) RETURN elementId(m), m.title ORDER BY m.title LIMIT 3;

// ---------------------------------------------------------------------------
// Type inspection
// ---------------------------------------------------------------------------

// Example 9: valueType reports the precise stored type (Neo4j 5.x)
MATCH (m:Movie {title: 'The Matrix'})
RETURN valueType(m.title)    AS title_type,
       valueType(m.released) AS released_type,
       valueType(m.budget)   AS budget_type;

RETURN valueType(1)                 AS integer,
       valueType(1.0)               AS float,
       valueType('x')               AS string,
       valueType(true)              AS boolean,
       valueType([1, 2])            AS list,
       valueType({a: 1})            AS map,
       valueType(date())            AS date,
       valueType(duration({days: 1})) AS duration,
       valueType(null)              AS null_type;

// Example 10: Type predicates - IS :: TYPE (Neo4j 5.9+)
MATCH (m:Movie)
RETURN m.title,
       m.released IS :: INTEGER AS released_is_int,
       m.tagline  IS :: STRING  AS tagline_is_string,
       m.tagline  IS :: STRING NOT NULL AS tagline_is_non_null_string
ORDER BY m.title
LIMIT 5;

// Example 11: Find properties with an inconsistent type across a label - a
// common data-quality check on imported data
MATCH (m:Movie)
WHERE NOT m.released IS :: INTEGER
RETURN m.title, m.released, valueType(m.released) AS actual_type;

// ---------------------------------------------------------------------------
// Conversions
// ---------------------------------------------------------------------------

// Example 12: toString / toInteger / toFloat / toBoolean
RETURN toString(42)        AS int_to_string,
       toString(3.14)      AS float_to_string,
       toString(true)      AS bool_to_string,
       toString(date('2024-01-15')) AS date_to_string,
       toInteger('42')     AS string_to_int,
       toInteger(3.99)     AS float_to_int,      // truncates toward zero
       toFloat('3.14')     AS string_to_float,
       toBoolean('true')   AS string_to_bool,
       toBoolean(0)        AS int_to_bool;

// Example 13: A failed conversion returns null, not an error. That makes
// toInteger a convenient validity test.
RETURN toInteger('not a number') AS invalid,
       toFloat('12.5abc')        AS also_invalid,
       toBoolean('yes')          AS not_recognized;

// Example 14: The OrNull variants are explicit about it and never throw
RETURN toIntegerOrNull('42')     AS ok,
       toIntegerOrNull('abc')    AS bad,
       toFloatOrNull('1.5')      AS ok_float,
       toStringOrNull(date())    AS ok_string,
       toBooleanOrNull('maybe')  AS bad_bool;

// Example 15: Cleaning imported string data
UNWIND ['1999', '2003', 'unknown', '', '2014 '] AS raw
RETURN raw,
       toIntegerOrNull(trim(raw)) AS parsed,
       toIntegerOrNull(trim(raw)) IS NOT NULL AS is_valid;

// Example 16: List conversions
RETURN toIntegerList(['1', '2', 'x'])  AS ints,     // nulls for failures
       toFloatList(['1.5', '2.5'])     AS floats,
       toStringList([1, 2, 3])         AS strings,
       toBooleanList(['true', 'no'])   AS bools;

// ---------------------------------------------------------------------------
// head, last, size
// ---------------------------------------------------------------------------

// Example 17: head and last on a list; both return null on an empty list
RETURN head([1, 2, 3]) AS first,
       last([1, 2, 3]) AS final,
       head([])        AS head_of_empty,
       last([])        AS last_of_empty;

// Example 18: head() to take one value out of a collect without an index
MATCH (m:Movie)<-[:DIRECTED]-(d:Person)
WITH m, collect(d.name) AS directors
RETURN m.title, head(directors) AS primary_director, size(directors) AS director_count
ORDER BY m.title
LIMIT 8;

// Example 19: size() on a list. In Neo4j 5 it also accepts a string and
// returns the character count; if your server rejects that, use
// apoc.text.byteCount or split the string.
RETURN size([1, 2, 3]) AS list_size,
       size('hello')   AS string_length;

// ---------------------------------------------------------------------------
// Random and identity helpers
// ---------------------------------------------------------------------------

// Example 20: randomUUID for surrogate keys
RETURN randomUUID() AS uuid1, randomUUID() AS uuid2;

// Example 21: rand returns a float in [0, 1). Useful for sampling.
MATCH (m:Movie)
WITH m, rand() AS r
ORDER BY r
LIMIT 5
RETURN m.title AS random_sample;

// Example 22: Reproducible sampling needs a stored value - rand() is
// re-evaluated per row and per execution, so it cannot be used for stable
// pagination.
MATCH (m:Movie)
RETURN m.title, rand() < 0.3 AS in_sample
ORDER BY m.title
LIMIT 8;

// ---------------------------------------------------------------------------
// Graph-shape helpers
// ---------------------------------------------------------------------------

// Example 23: nullIf-style logic with CASE (Cypher has no nullIf)
MATCH (m:Movie)
RETURN m.title,
       CASE WHEN m.budget = 0 THEN null ELSE m.budget END AS budget_or_null
ORDER BY m.title
LIMIT 5;

// Example 24: Combining accessors into a generic node summary
MATCH (n)
RETURN labels(n) AS labels,
       coalesce(n.name, n.title, '(unnamed)') AS display,
       size(keys(n)) AS property_count,
       COUNT { (n)--() } AS degree
ORDER BY degree DESC
LIMIT 10;

// ---------------------------------------------------------------------------
// Quick reference
// ---------------------------------------------------------------------------
//   coalesce(a, b, ...)      first non-null
//   elementId(n|r)           internal identifier (not a business key)
//   labels(n)                list of labels
//   type(r)                  relationship type
//   startNode(r)/endNode(r)  relationship endpoints
//   keys(n|r|map)            property key names
//   properties(n|r)          property map
//   nodes(p)/relationships(p) path components
//   length(p)                relationship count in a path
//   size(list|string)        element or character count
//   head(list)/last(list)    first/last element, null if empty
//   valueType(x)             precise type name
//   x IS :: TYPE             type predicate (5.9+)
//   toInteger/toFloat/toString/toBoolean          convert, null on failure
//   toIntegerOrNull/... , toIntegerList/...       explicit variants
//   randomUUID()             random UUID string
//   rand()                   float in [0, 1)
