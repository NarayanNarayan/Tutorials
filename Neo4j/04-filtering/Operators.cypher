// Operators
// Every operator Cypher provides, grouped by what it operates on.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// Comparison
// ---------------------------------------------------------------------------
//   =   <>   <   >   <=   >=
//   IS NULL   IS NOT NULL
//   Note: <> is "not equal", not != (which is a syntax error in Cypher)

// Example 1: Numeric comparison
MATCH (m:Movie) WHERE m.runtime >= 140 RETURN m.title, m.runtime ORDER BY m.runtime DESC;

// Example 2: String comparison uses lexicographic order
MATCH (m:Movie) WHERE m.title < 'C' RETURN m.title ORDER BY m.title;

// Example 3: Temporal comparison
MATCH (u:User) WHERE u.joined >= date('2023-01-01') RETURN u.name, u.joined ORDER BY u.joined;

// Example 4: Chained comparisons work as in mathematics (Neo4j 5.x)
MATCH (m:Movie) WHERE 1999 <= m.released <= 2003
RETURN m.title, m.released ORDER BY m.released, m.title;

// Example 5: Node and relationship equality compares identity, not properties
MATCH (a:Movie {title: 'The Matrix'}), (b:Movie {title: 'The Matrix'})
RETURN a = b AS identical, a <> b AS different;

// ---------------------------------------------------------------------------
// Arithmetic
// ---------------------------------------------------------------------------
//   +   -   *   /   %   ^

// Example 6: The basics. Note integer division truncates.
RETURN 7 + 3 AS addition,
       7 - 3 AS subtraction,
       7 * 3 AS multiplication,
       7 / 3 AS integer_division,      // 2
       7.0 / 3 AS float_division,      // 2.333...
       7 % 3 AS modulo,                // 1
       7 ^ 3 AS power;                 // 343.0 - always a float

// Example 7: Integer division is a common source of wrong percentages
MATCH (m:Movie)
RETURN m.title,
       m.runtime / 60 AS whole_hours,
       round(m.runtime / 60.0, 2) AS decimal_hours
ORDER BY m.runtime DESC
LIMIT 5;

// Example 8: Arithmetic in a projection
MATCH (m:Movie)
RETURN m.title,
       m.revenue - m.budget AS profit,
       round(100.0 * (m.revenue - m.budget) / m.budget, 1) AS roi_percent
ORDER BY roi_percent DESC
LIMIT 5;

// Example 9: Unary minus, and integer overflow. Cypher integers are 64-bit
// signed; exceeding the range raises an error rather than wrapping.
RETURN -5 AS negative, 9223372036854775807 AS max_int64;

// ---------------------------------------------------------------------------
// String operators
// ---------------------------------------------------------------------------
//   +            concatenation
//   STARTS WITH  ENDS WITH  CONTAINS
//   =~           regular expression match

// Example 10: Concatenation. Numbers must be converted explicitly.
MATCH (m:Movie)
RETURN m.title + ' (' + toString(m.released) + ')' AS display
ORDER BY m.title
LIMIT 5;

// Example 11: STARTS WITH - can use a range or text index
MATCH (m:Movie) WHERE m.title STARTS WITH 'The'
RETURN m.title ORDER BY m.title;

// Example 12: ENDS WITH and CONTAINS - can use a text index, never a range index
MATCH (m:Movie) WHERE m.title ENDS WITH 'Men' RETURN m.title;

MATCH (m:Movie) WHERE m.title CONTAINS 'Matrix' RETURN m.title ORDER BY m.title;

// Example 13: All three are case-sensitive. Lowercase both sides for a
// case-insensitive match - but note this defeats the index.
MATCH (m:Movie) WHERE m.title CONTAINS 'matrix' RETURN count(m) AS case_sensitive_zero;

MATCH (m:Movie) WHERE toLower(m.title) CONTAINS 'matrix'
RETURN m.title AS case_insensitive ORDER BY m.title;

// For case-insensitive search at scale, use a full-text index instead - see
// 08-indexes-constraints/FullTextIndexes.cypher.

// Example 14: Regular expression match
MATCH (m:Movie) WHERE m.title =~ '.*Matrix.*' RETURN m.title ORDER BY m.title;

MATCH (p:Person) WHERE p.name =~ '(?i)^tom.*' RETURN p.name ORDER BY p.name;

// ---------------------------------------------------------------------------
// List operators
// ---------------------------------------------------------------------------
//   IN        membership
//   +         concatenation
//   [i]       index (0-based; negative counts from the end)
//   [i..j]    slice (inclusive lower, exclusive upper)

// Example 15: IN against a literal list - the standard "where id in (...)"
MATCH (m:Movie) WHERE m.released IN [1999, 2003, 2014]
RETURN m.title, m.released ORDER BY m.released, m.title;

// Example 16: IN against a list property
MATCH (p:Person)-[r:ACTED_IN]->(m:Movie)
WHERE 'Neo' IN r.roles
RETURN p.name, m.title;

// Example 17: IN against a computed list
MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(cast:Person)
WITH collect(cast.name) AS castNames
MATCH (p:Person) WHERE p.name IN castNames
RETURN p.name, p.born ORDER BY p.born;

// Example 18: Concatenation, indexing, slicing
RETURN [1, 2, 3] + [4, 5] AS concatenated,
       [10, 20, 30, 40][0] AS first,
       [10, 20, 30, 40][-1] AS last,
       [10, 20, 30, 40][1..3] AS slice,
       [10, 20, 30, 40][..2] AS first_two,
       [10, 20, 30, 40][2..] AS from_index_2;

// Example 19: Index out of range returns null, it does not error
RETURN [1, 2, 3][10] AS out_of_range;

// ---------------------------------------------------------------------------
// Boolean operators
// ---------------------------------------------------------------------------
//   AND   OR   XOR   NOT
// Precedence: NOT > AND > XOR > OR

// Example 20: XOR - exactly one of the two
MATCH (m:Movie)
WHERE (m.budget > 60000000) XOR (m.revenue > 300000000)
RETURN m.title, m.budget, m.revenue
ORDER BY m.title;

// Example 21: Short-circuiting. Cypher does not guarantee evaluation order,
// so do not rely on the left side guarding the right. Here it does not matter,
// because a null tagline makes the second predicate null rather than an error -
// but when the guarded expression could actually fail, use a CASE instead.
MATCH (m:Movie)
WHERE m.tagline IS NOT NULL AND m.tagline ENDS WITH 'end'
RETURN m.title, m.tagline
ORDER BY m.title;

// ---------------------------------------------------------------------------
// CASE
// ---------------------------------------------------------------------------

// Example 22: Simple CASE - compares one expression against values
MATCH (m:Movie)
RETURN m.title,
       CASE m.released
         WHEN 1999 THEN 'the good year'
         WHEN 2003 THEN 'the sequel year'
         ELSE 'other'
       END AS era
ORDER BY m.released, m.title
LIMIT 8;

// Example 23: Generic CASE - each WHEN is a full predicate
MATCH (m:Movie)
RETURN m.title, m.runtime,
       CASE
         WHEN m.runtime >= 150 THEN 'epic'
         WHEN m.runtime >= 120 THEN 'long'
         WHEN m.runtime >= 100 THEN 'standard'
         ELSE 'short'
       END AS length_category
ORDER BY m.runtime DESC;

// Example 24: No ELSE means null for unmatched rows
MATCH (m:Movie)
RETURN m.title,
       CASE WHEN m.revenue > 400000000 THEN 'blockbuster' END AS flag
ORDER BY m.title
LIMIT 8;

// Example 25: CASE inside an aggregate - conditional counting, the Cypher
// equivalent of SQL's FILTER clause
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre)
RETURN g.name AS genre,
       count(*) AS total,
       count(CASE WHEN m.released >= 2000 THEN 1 END) AS since_2000,
       sum(CASE WHEN m.revenue > m.budget THEN 1 ELSE 0 END) AS profitable
ORDER BY total DESC;

// Example 26: CASE returning a node or list, not just a scalar
MATCH (m:Movie)
RETURN m.title,
       CASE WHEN m.tagline IS NULL THEN [] ELSE [m.tagline] END AS tagline_list
ORDER BY m.title
LIMIT 5;

// ---------------------------------------------------------------------------
// Operator precedence, highest to lowest
// ---------------------------------------------------------------------------
//    1.  .  []                       property access, index
//    2.  ^                           exponentiation
//    3.  unary + -
//    4.  *  /  %
//    5.  +  -
//    6.  =~  IN  STARTS WITH  ENDS WITH  CONTAINS  IS NULL  IS NOT NULL
//    7.  =  <>  <  >  <=  >=
//    8.  NOT
//    9.  AND
//   10.  XOR
//   11.  OR
//
// When in doubt, parenthesize. Nobody has ever been confused by extra brackets.

// Example 27: Precedence in practice
RETURN 2 + 3 * 4 AS times_first,          // 14
       (2 + 3) * 4 AS parens_first,       // 20
       2 ^ 3 ^ 2 AS right_associative,    // 512
       true OR false AND false AS and_binds_tighter,   // true
       (true OR false) AND false AS parens_change_it;  // false
