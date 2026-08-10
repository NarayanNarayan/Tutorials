// UNWIND
// Turn a list into rows. The inverse of collect(), and the backbone of every
// parameterized bulk load.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// Basics
// ---------------------------------------------------------------------------

// Example 1: One row per element
UNWIND [1, 2, 3, 4, 5] AS number
RETURN number, number * number AS squared;

// Example 2: UNWIND a range
UNWIND range(1, 5) AS i
RETURN i, i % 2 = 0 AS is_even;

// Example 3: A list of maps - the shape parameters usually arrive in
UNWIND [
  {name: 'Ada',   born: 1815},
  {name: 'Alan',  born: 1912},
  {name: 'Grace', born: 1906}
] AS person
RETURN person.name AS name, person.born AS born
ORDER BY born;

// Example 4: UNWIND on an empty list produces ZERO rows, which kills the rest
// of the query. This is the most common UNWIND surprise.
MATCH (m:Movie {title: 'The Matrix'})
UNWIND [] AS nothing
RETURN m.title;   // no rows at all

// Example 5: Guard against it by substituting a one-element list when empty,
// so the row survives with a null instead of disappearing
WITH [] AS maybeEmpty
MATCH (m:Movie {title: 'The Matrix'})
UNWIND (CASE WHEN size(maybeEmpty) = 0 THEN [null] ELSE maybeEmpty END) AS item
RETURN m.title, item;

// Example 6: UNWIND null also produces zero rows (not one row of null)
UNWIND null AS x RETURN x;

// ---------------------------------------------------------------------------
// Unwinding list properties
// ---------------------------------------------------------------------------

// Example 7: Expand a list property into rows
MATCH (p:Person)-[r:ACTED_IN]->(m:Movie)
WHERE size(r.roles) > 1
UNWIND r.roles AS role
RETURN p.name AS actor, m.title AS movie, role
ORDER BY actor, movie, role;

// Example 8: Then aggregate over the expanded rows
MATCH ()-[r:ACTED_IN]->()
UNWIND r.roles AS role
RETURN count(*) AS total_credited_roles, count(DISTINCT role) AS distinct_roles;

// Example 9: Unwind labels() to count nodes per label
MATCH (n)
UNWIND labels(n) AS label
RETURN label, count(*) AS nodes
ORDER BY nodes DESC;

// Example 10: Unwind keys() to profile property coverage
MATCH (m:Movie)
UNWIND keys(m) AS key
RETURN key, count(*) AS movies_having_it
ORDER BY movies_having_it DESC, key;

// ---------------------------------------------------------------------------
// UNWIND after collect - regrouping
// ---------------------------------------------------------------------------

// Example 11: collect, transform, then unwind back into rows
MATCH (g:Genre)<-[:IN_GENRE]-(m:Movie)
WITH g, collect(m) AS films
WITH g, films, size(films) AS filmCount
WHERE filmCount >= 4
UNWIND films AS film
RETURN g.name AS genre, film.title AS title, filmCount
ORDER BY genre, title;

// Example 12: Cross-join two collected lists to form pairs
MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(p:Person)
WITH collect(p.name) AS cast
UNWIND cast AS a
UNWIND cast AS b
WITH a, b WHERE a < b
RETURN a, b
ORDER BY a, b;

// Example 13: Flatten a list of lists
WITH [[1, 2], [3, 4], [5]] AS nested
UNWIND nested AS inner
UNWIND inner AS value
RETURN collect(value) AS flattened;

// The same thing with a single call:
WITH [[1, 2], [3, 4], [5]] AS nested
RETURN apoc.coll.flatten(nested) AS flattened;

// ---------------------------------------------------------------------------
// UNWIND for writes - the standard bulk pattern
// ---------------------------------------------------------------------------
// This is how every driver-side batch insert is shaped. The whole batch is one
// parameter, so one round trip carries thousands of rows.
//
//   :param rows => [{id: 1, name: 'a'}, {id: 2, name: 'b'}]
//
//   UNWIND $rows AS row
//   MERGE (n:Thing {id: row.id})
//     ON CREATE SET n.name = row.name
//
// Compare to one statement per row, which pays a round trip and a transaction
// each time. The difference at 100k rows is minutes versus hours.

// Example 14: The read-only shape of the same pattern - one parameter list,
// one round trip, a lookup per element
UNWIND [
  {title: 'The Matrix', minRating: 4},
  {title: 'Apollo 13',  minRating: 5},
  {title: 'Cast Away',  minRating: 4}
] AS request
MATCH (m:Movie {title: request.title})
OPTIONAL MATCH (u:User)-[r:RATED]->(m)
WHERE r.stars >= request.minRating
RETURN request.title AS movie,
       request.minRating AS min_rating,
       collect(u.name) AS raters_at_or_above
ORDER BY movie;

// ---------------------------------------------------------------------------
// UNWIND to generate data
// ---------------------------------------------------------------------------

// Example 15: A calendar / number series without a source table
UNWIND range(0, 11) AS monthOffset
RETURN date('2024-01-01') + duration({months: monthOffset}) AS month_start;

// Example 16: A cartesian product of two generated ranges
UNWIND range(1, 3) AS row
UNWIND range(1, 3) AS col
RETURN row, col, toString(row) + ':' + toString(col) AS cell
ORDER BY row, col;

// Example 17: Buckets for a histogram
MATCH (m:Movie)
WITH m, (m.runtime / 20) * 20 AS bucket
RETURN bucket AS runtime_bucket, count(*) AS films, collect(m.title)[0..2] AS examples
ORDER BY bucket;

// ---------------------------------------------------------------------------
// UNWIND vs FOREACH
// ---------------------------------------------------------------------------
//   UNWIND   produces rows; the rest of the query runs once per row and can
//            MATCH, WHERE, RETURN - anything
//   FOREACH  runs write clauses per element without changing the row count;
//            only CREATE/MERGE/SET/REMOVE/DELETE allowed inside
//
// If the loop body needs to read, it must be UNWIND. See 02-crud/Foreach.cypher.

// Example 18: UNWIND lets you MATCH per element - FOREACH cannot
UNWIND ['The Matrix', 'Apollo 13', 'Nonexistent Film'] AS title
OPTIONAL MATCH (m:Movie {title: title})
RETURN title, m IS NOT NULL AS found, m.released AS released;

// ---------------------------------------------------------------------------
// Cardinality
// ---------------------------------------------------------------------------

// Example 19: UNWIND multiplies the current rows by the list length
MATCH (m:Movie) WHERE m.released = 2003
WITH m, ['a', 'b', 'c'] AS tags
UNWIND tags AS tag
RETURN count(*) AS rows;   // movies_in_2003 * 3

// Example 20: Deduplicate a list before unwinding it if the duplicates would
// multiply downstream work
WITH [1, 1, 2, 2, 3] AS withDuplicates
UNWIND apoc.coll.toSet(withDuplicates) AS unique
RETURN collect(unique) AS deduplicated;

// Example 21: DISTINCT after UNWIND does the same for the rows
WITH [1, 1, 2, 2, 3] AS withDuplicates
UNWIND withDuplicates AS value
RETURN DISTINCT value ORDER BY value;
