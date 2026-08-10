// NULL Handling
// Cypher uses three-valued logic. null means "unknown", not "empty" and not
// "false", and it propagates through almost every operation.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// Where null comes from
// ---------------------------------------------------------------------------
//   1. A property that does not exist on a node
//   2. An OPTIONAL MATCH that did not match
//   3. An out-of-range list index
//   4. A missing map key
//   5. An aggregate over zero rows (except count, which returns 0)
//   6. An explicit null literal

// Example 1: Each source in turn
MATCH (m:Movie {title: 'The Matrix'})
RETURN m.nonexistentProperty AS missing_property,
       [1, 2, 3][99]         AS out_of_range,
       {a: 1}.b              AS missing_map_key,
       null                  AS literal;

// Example 2: An OPTIONAL MATCH that finds nothing
MATCH (m:Movie {title: 'The Matrix Revolutions'})
OPTIONAL MATCH (m)<-[r:RATED]-(u:User)
RETURN m.title, u AS user_is_null, r AS rel_is_null;

// Example 3: Aggregates over zero rows. count returns 0; the rest return null.
MATCH (m:Movie {title: 'The Matrix Revolutions'})
OPTIONAL MATCH (m)<-[r:RATED]-(:User)
RETURN count(r) AS count_is_zero,
       avg(r.stars) AS avg_is_null,
       sum(r.stars) AS sum_is_zero,
       max(r.stars) AS max_is_null,
       collect(r.stars) AS collect_is_empty_list;

// Note sum() returns 0 over no rows while avg() returns null - an
// inconsistency worth remembering.

// ---------------------------------------------------------------------------
// Three-valued logic
// ---------------------------------------------------------------------------
// Comparisons with null yield null, not false. A WHERE clause keeps a row only
// when the predicate is TRUE, so both true-and-false-looking outcomes drop it.

// Example 4: The truth tables
RETURN null = null    AS equality_is_null,
       null <> null   AS inequality_is_null,
       null > 5       AS comparison_is_null,
       null IS NULL   AS this_is_how_you_test,
       null IS NOT NULL AS negated_test;

// Example 5: AND / OR / NOT with null
RETURN true  AND null AS true_and_null,    // null
       false AND null AS false_and_null,   // false - short-circuits
       true  OR  null AS true_or_null,     // true  - short-circuits
       false OR  null AS false_or_null,    // null
       NOT null       AS not_null;         // null

// Example 6: Consequence - a NOT predicate silently drops rows where the
// property is missing. Both of these exclude the movie with no tagline.
MATCH (m:Movie) WHERE m.tagline CONTAINS 'e' RETURN count(m) AS matched;

MATCH (m:Movie) WHERE NOT m.tagline CONTAINS 'e' RETURN count(m) AS not_matched;

MATCH (m:Movie) RETURN count(m) AS total;   // matched + not_matched < total

// Example 7: Account for null explicitly to get the complement you expect
MATCH (m:Movie)
WHERE m.tagline IS NULL OR NOT m.tagline CONTAINS 'e'
RETURN count(m) AS true_complement;

// ---------------------------------------------------------------------------
// null in expressions
// ---------------------------------------------------------------------------

// Example 8: Arithmetic and string operations propagate null
RETURN 1 + null            AS arithmetic,
       'text' + null       AS concatenation,
       toUpper(null)       AS function_call,
       null IN [1, 2, 3]   AS membership_is_null,
       null IN [1, null]   AS membership_still_null;

// Example 9: Some functions accept null and return something useful
RETURN coalesce(null, null, 'fallback') AS coalesce_result,
       toString(null)  AS to_string,        // null
       size([null])    AS list_with_a_null; // 1 - null is an element

// Example 10: coalesce - the workhorse. Returns the first non-null argument.
MATCH (m:Movie)
RETURN m.title,
       coalesce(m.tagline, '(no tagline)') AS tagline
ORDER BY m.title
LIMIT 8;

// Example 11: coalesce with a chain of fallbacks
MATCH (n)
RETURN coalesce(n.name, n.title, 'unnamed') AS display_name, labels(n) AS labels
ORDER BY display_name
LIMIT 10;

// Example 12: coalesce for accumulate-or-initialize
MATCH (m:Movie {title: 'The Matrix'})
RETURN coalesce(m.viewCount, 0) + 1 AS next_view_count;

// ---------------------------------------------------------------------------
// null in lists and collect
// ---------------------------------------------------------------------------

// Example 13: collect() SKIPS nulls. This is why an OPTIONAL MATCH that finds
// nothing yields [] rather than [null].
MATCH (m:Movie {title: 'The Matrix Revolutions'})
OPTIONAL MATCH (m)<-[r:RATED]-(u:User)
RETURN m.title, collect(u.name) AS raters;   // []

// Example 14: But an explicit null literal inside a list IS kept
RETURN [1, null, 3] AS literal_list, size([1, null, 3]) AS length;

// Example 15: Removing nulls from a list
WITH [1, null, 3, null, 5] AS mixed
RETURN [x IN mixed WHERE x IS NOT NULL] AS cleaned,
       size([x IN mixed WHERE x IS NOT NULL]) AS clean_size;

// Example 16: count(expr) skips nulls; count(*) counts rows
MATCH (m:Movie)
RETURN count(*) AS all_rows,
       count(m.tagline) AS rows_with_tagline,
       count(m.released) AS rows_with_released;

// ---------------------------------------------------------------------------
// null in ORDER BY
// ---------------------------------------------------------------------------

// Example 17: Nulls sort LAST ascending, FIRST descending
MATCH (m:Movie)
RETURN m.title, m.tagline
ORDER BY m.tagline ASC
LIMIT 4;

MATCH (m:Movie)
RETURN m.title, m.tagline
ORDER BY m.tagline DESC
LIMIT 4;

// Example 18: Force nulls to a particular end with a sort key
MATCH (m:Movie)
RETURN m.title, m.tagline
ORDER BY (m.tagline IS NULL) DESC, m.tagline
LIMIT 5;

// ---------------------------------------------------------------------------
// null in DISTINCT and equality grouping
// ---------------------------------------------------------------------------

// Example 19: Unlike in a WHERE clause, DISTINCT and grouping treat nulls as
// equal to each other, so all the null taglines collapse into one group.
MATCH (m:Movie)
RETURN m.tagline IS NULL AS has_no_tagline, count(*) AS movies;

MATCH (m:Movie)
RETURN DISTINCT m.tagline AS distinct_taglines
ORDER BY distinct_taglines
LIMIT 5;

// ---------------------------------------------------------------------------
// null in writes
// ---------------------------------------------------------------------------

// Example 20: SET x = null REMOVES the property. There is no "stored null" -
// absence is the only representation.
//   SET n.prop = null    same as    REMOVE n.prop
//
// Consequences:
//   - You cannot distinguish "never set" from "explicitly cleared"
//   - A property whose value might be null simply will not exist on some nodes
//   - MERGE on a property that is sometimes null will not match those nodes

// Example 21: A property-existence constraint (Enterprise) is the way to
// forbid absence. See 08-indexes-constraints.
//   CREATE CONSTRAINT movie_title_exists
//   FOR (m:Movie) REQUIRE m.title IS NOT NULL;

// ---------------------------------------------------------------------------
// Practical patterns
// ---------------------------------------------------------------------------

// Example 22: Safe division
MATCH (m:Movie)
RETURN m.title,
       CASE WHEN coalesce(m.budget, 0) = 0
            THEN null
            ELSE round(1.0 * m.revenue / m.budget, 2)
       END AS revenue_multiple
ORDER BY revenue_multiple DESC
LIMIT 5;

// Example 23: Default a whole missing subgraph
MATCH (m:Movie)
OPTIONAL MATCH (m)<-[:DIRECTED]-(d:Person)
WITH m, collect(d.name) AS directors
RETURN m.title,
       CASE WHEN size(directors) = 0 THEN ['(unknown)'] ELSE directors END AS directors
ORDER BY m.title
LIMIT 8;

// Example 24: Distinguish "no rating" from "rated zero" in a report
MATCH (m:Movie)
OPTIONAL MATCH (m)<-[r:RATED]-(:User)
WITH m, count(r) AS n, avg(r.stars) AS avgStars
RETURN m.title,
       n AS rating_count,
       CASE WHEN n = 0 THEN 'unrated' ELSE toString(round(avgStars, 2)) END AS rating
ORDER BY n DESC, m.title;

// ---------------------------------------------------------------------------
// Summary
// ---------------------------------------------------------------------------
//   null = null                 -> null (use IS NULL)
//   WHERE keeps only TRUE       -> null predicates drop the row
//   NOT (null)                  -> null, so NOT excludes missing values too
//   collect() skips null        -> [] not [null]
//   count(expr) skips null      -> use count(*) for row counts
//   sum() over nothing -> 0     but avg()/min()/max() -> null
//   SET x = null                -> removes the property
//   ORDER BY: nulls last ASC, first DESC
//   DISTINCT / GROUP: nulls are equal to each other
