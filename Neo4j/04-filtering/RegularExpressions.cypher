// Regular Expressions and String Matching
// The =~ operator, STARTS WITH / ENDS WITH / CONTAINS, and when to reach for a
// full-text index instead.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// The =~ operator
// ---------------------------------------------------------------------------
// Cypher uses Java regular expression syntax (java.util.regex.Pattern).
// The match is ANCHORED: the pattern must match the ENTIRE string, so there
// is no implicit .* at either end.

// Example 1: Anchoring. The first returns nothing; the second works.
MATCH (m:Movie) WHERE m.title =~ 'Matrix' RETURN count(m) AS anchored_no_match;

MATCH (m:Movie) WHERE m.title =~ '.*Matrix.*' RETURN m.title ORDER BY m.title;

// Example 2: Character classes and quantifiers
MATCH (p:Person) WHERE p.name =~ '[A-C].*' RETURN p.name ORDER BY p.name;

MATCH (m:Movie) WHERE m.title =~ '.*\\d.*' RETURN m.title AS contains_a_digit;

// Note the doubled backslash: the string literal consumes one, so `\\d`
// reaches the regex engine as `\d`.

// Example 3: Alternation
MATCH (m:Movie) WHERE m.title =~ '(The|A) .*'
RETURN m.title ORDER BY m.title;

// Example 4: Anchors and word boundaries. ^ and $ are redundant given the
// implicit full-string anchoring, but harmless.
MATCH (p:Person) WHERE p.name =~ '^Tom .*$' RETURN p.name ORDER BY p.name;

MATCH (m:Movie) WHERE m.title =~ '.*\\bGood\\b.*' RETURN m.title;

// ---------------------------------------------------------------------------
// Inline flags
// ---------------------------------------------------------------------------
//   (?i)   case-insensitive
//   (?s)   dot matches newlines
//   (?m)   multiline: ^ and $ match at line breaks
//   (?x)   ignore whitespace and # comments in the pattern

// Example 5: Case-insensitive matching
MATCH (m:Movie) WHERE m.title =~ '(?i).*matrix.*' RETURN m.title ORDER BY m.title;

MATCH (p:Person) WHERE p.name =~ '(?i)tom.*' RETURN p.name ORDER BY p.name;

// Example 6: Combining flags
MATCH (m:Movie) WHERE m.tagline =~ '(?is).*everything.*'
RETURN m.title, m.tagline;

// ---------------------------------------------------------------------------
// Practical patterns
// ---------------------------------------------------------------------------

// Example 7: Match a year in a string
WITH ['Released 1999', 'Coming soon', 'From 2003 onwards'] AS notes
UNWIND notes AS note
WITH note WHERE note =~ '.*\\b(19|20)\\d{2}\\b.*'
RETURN note AS mentions_a_year;

// Example 8: Email-shaped validation. Real email validation is famously
// impossible with a regex; this is the pragmatic 95% version.
WITH ['a@b.com', 'not-an-email', 'first.last@sub.domain.org', '@nope.com'] AS candidates
UNWIND candidates AS c
RETURN c, c =~ '[^@\\s]+@[^@\\s]+\\.[A-Za-z]{2,}' AS looks_like_email;

// Example 9: Whitespace and normalization checks
WITH ['  padded  ', 'clean', 'double  space'] AS values
UNWIND values AS v
RETURN v,
       v =~ '\\s.*|.*\\s'  AS has_edge_whitespace,
       v =~ '.*\\s{2,}.*'  AS has_double_space;

// Example 10: Negation - names that are NOT two words
MATCH (p:Person)
WHERE NOT p.name =~ '\\S+ \\S+'
RETURN p.name AS not_exactly_two_words ORDER BY p.name;

// ---------------------------------------------------------------------------
// Regex with a parameter
// ---------------------------------------------------------------------------
// A regex can come from a parameter, which is how you accept user input
// safely. Note a hostile pattern can still cause catastrophic backtracking -
// validate or bound input you did not write.
//
//   :param pattern => '(?i).*matrix.*'
//   MATCH (m:Movie) WHERE m.title =~ $pattern RETURN m.title;

// Example 11: Building a pattern from a value
WITH 'matrix' AS searchTerm
MATCH (m:Movie)
WHERE m.title =~ '(?i).*' + searchTerm + '.*'
RETURN m.title ORDER BY m.title;

// If the search term can contain regex metacharacters, it must be escaped or
// the user controls the pattern. Escaping in pure Cypher is clumsy; prefer
// CONTAINS for literal substring search, which needs no escaping at all.
WITH 'Rocky (1976)' AS raw
RETURN raw,
       replace(replace(raw, '(', '\\('), ')', '\\)') AS escaped_for_regex;

MATCH (m:Movie) WHERE m.title CONTAINS "Devil's" RETURN m.title AS no_escaping_needed;

// ---------------------------------------------------------------------------
// STARTS WITH / ENDS WITH / CONTAINS vs regex
// ---------------------------------------------------------------------------
// These three operators can use indexes. A regex NEVER can - it always scans.
// Prefer the operators whenever they express the question.

// Example 12: Index-friendly. STARTS WITH can use a range index (a prefix is
// a range); CONTAINS and ENDS WITH can use a TEXT index.
MATCH (m:Movie) WHERE m.title STARTS WITH 'The ' RETURN m.title ORDER BY m.title;

MATCH (m:Movie) WHERE m.title ENDS WITH 'Men' RETURN m.title;

MATCH (m:Movie) WHERE m.title CONTAINS 'Matrix' RETURN m.title ORDER BY m.title;

// Example 13: Compare the plans - the first can seek, the second must scan
EXPLAIN MATCH (m:Movie) WHERE m.title STARTS WITH 'The' RETURN m.title;

EXPLAIN MATCH (m:Movie) WHERE m.title =~ 'The.*' RETURN m.title;

// Example 14: Case-insensitive matching defeats the index either way, because
// the stored value is not what you are comparing.
EXPLAIN MATCH (m:Movie) WHERE toLower(m.title) CONTAINS 'matrix' RETURN m.title;

// The fix is to store a normalized copy and index that:
//   SET m.titleLower = toLower(m.title);
//   CREATE TEXT INDEX movie_title_lower FOR (m:Movie) ON (m.titleLower);
// ...or use a full-text index, which normalizes for you.

// ---------------------------------------------------------------------------
// When to use a full-text index instead
// ---------------------------------------------------------------------------
// Reach for full text (08-indexes-constraints/FullTextIndexes.cypher) when you
// need any of: relevance ranking, tokenization, stemming, fuzzy matching,
// multi-property search, or case/accent folding.

// Example 15: Create one and compare
CREATE FULLTEXT INDEX movieSearch IF NOT EXISTS
FOR (m:Movie) ON EACH [m.title, m.tagline];

CALL db.awaitIndexes(30);

// Example 16: Ranked, case-insensitive, tokenized search
CALL db.index.fulltext.queryNodes('movieSearch', 'matrix')
YIELD node, score
RETURN node.title AS title, round(score, 3) AS score
ORDER BY score DESC;

// Example 17: Lucene query syntax - fuzzy, wildcard, boolean, phrase
CALL db.index.fulltext.queryNodes('movieSearch', 'matriks~')   // fuzzy
YIELD node, score RETURN node.title, round(score, 3) AS score;

CALL db.index.fulltext.queryNodes('movieSearch', 'matr*')      // prefix wildcard
YIELD node, score RETURN node.title, round(score, 3) AS score ORDER BY score DESC;

CALL db.index.fulltext.queryNodes('movieSearch', 'title:matrix AND tagline:mind')
YIELD node, score RETURN node.title, node.tagline, round(score, 3) AS score;

CALL db.index.fulltext.queryNodes('movieSearch', '"Free your mind"')  // phrase
YIELD node, score RETURN node.title, round(score, 3) AS score;

// Clean up the index created here
DROP INDEX movieSearch IF EXISTS;

// ---------------------------------------------------------------------------
// APOC text helpers
// ---------------------------------------------------------------------------

// Example 18: Extract capture groups
RETURN apoc.text.regexGroups('The Matrix (1999)', '(.+) \\((\\d{4})\\)') AS groups;

// Example 19: Replace with a regex
RETURN apoc.text.replace('The  Matrix   Reloaded', '\\s+', ' ') AS normalized;

// Example 20: Split, join, and clean
RETURN apoc.text.split('a, b,c ,  d', ',\\s*') AS parts,
       apoc.text.clean('  The Matrix!  ') AS cleaned,
       apoc.text.capitalizeAll('the matrix reloaded') AS titled;

// Example 21: Fuzzy comparison without an index
MATCH (m:Movie)
WITH m, apoc.text.levenshteinSimilarity(toLower(m.title), 'the matrics') AS similarity
WHERE similarity > 0.7
RETURN m.title, round(similarity, 3) AS similarity
ORDER BY similarity DESC;

// ---------------------------------------------------------------------------
// Summary
// ---------------------------------------------------------------------------
//   Need                        Use
//   -------------------------   ------------------------------------------
//   prefix match                STARTS WITH        (range index)
//   suffix / substring          ENDS WITH/CONTAINS (text index)
//   exact match                 =                  (range index)
//   complex pattern             =~                 (always scans)
//   ranked / fuzzy / tokenized  full-text index
//   typo tolerance offline      apoc.text.levenshtein*
