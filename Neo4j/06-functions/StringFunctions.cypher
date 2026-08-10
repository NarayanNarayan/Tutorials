// String Functions
// Built-in string handling plus the APOC text library.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// Case and trimming
// ---------------------------------------------------------------------------

// Example 1: Case conversion
RETURN toUpper('the matrix') AS upper,
       toLower('The MATRIX') AS lower;

// Example 2: Trimming
RETURN trim('   padded   ')   AS both_ends,
       ltrim('   padded   ')  AS left_only,
       rtrim('   padded   ')  AS right_only,
       '[' + trim('  x  ') + ']' AS visible;

// Example 3: Normalizing user input before comparison
MATCH (m:Movie)
WHERE toLower(trim(m.title)) = toLower(trim('  THE MATRIX  '))
RETURN m.title, m.released;

// Note this defeats any index on title. For real search, store a normalized
// copy and index that, or use a full-text index.

// ---------------------------------------------------------------------------
// Substrings and slicing
// ---------------------------------------------------------------------------

// Example 4: substring(original, start) and substring(original, start, length).
// The start index is 0-based.
RETURN substring('The Matrix', 4)     AS from_index_4,
       substring('The Matrix', 0, 3)  AS first_three,
       substring('The Matrix', 4, 3)  AS three_from_four;

// Example 5: left and right
RETURN left('The Matrix', 3)  AS leftmost,
       right('The Matrix', 6) AS rightmost;

// Example 6: Truncate with an ellipsis
MATCH (m:Movie) WHERE m.tagline IS NOT NULL
RETURN m.title,
       CASE WHEN size(m.tagline) > 25
            THEN left(m.tagline, 25) + '...'
            ELSE m.tagline
       END AS short_tagline
ORDER BY m.title
LIMIT 8;

// Note: size() on a STRING returns its character count in Neo4j 5. If your
// server rejects it, use apoc.text.byteCount or split the string instead.

// ---------------------------------------------------------------------------
// Splitting and joining
// ---------------------------------------------------------------------------

// Example 7: split returns a list
RETURN split('Action|Sci-Fi|Thriller', '|') AS genres,
       split('a,b,,c', ',')                 AS keeps_empty_parts,
       split('one two three', ' ')          AS words;

// Example 8: Join with APOC
RETURN apoc.text.join(['Action', 'Sci-Fi'], ' / ') AS joined;

// Example 9: A round trip - split, transform, rejoin
MATCH (m:Movie {title: 'The Matrix'})
WITH m, [(m)-[:IN_GENRE]->(g:Genre) | g.name] AS genres
RETURN m.title, apoc.text.join(apoc.coll.sort(genres), ' | ') AS genre_line;

// Example 10: Extract a name's parts
MATCH (p:Person)
WITH p, split(p.name, ' ') AS parts
RETURN p.name,
       head(parts) AS first_name,
       last(parts) AS last_name,
       size(parts) AS name_parts
ORDER BY last_name
LIMIT 10;

// ---------------------------------------------------------------------------
// Replacement and reversal
// ---------------------------------------------------------------------------

// Example 11: replace substitutes every occurrence
RETURN replace('The Matrix Reloaded', 'a', '4') AS leetspeak,
       replace('a-b-c', '-', '')                AS removed;

// Example 12: reverse
RETURN reverse('Cypher') AS backwards;

// Example 13: Building a slug
MATCH (m:Movie)
RETURN m.title,
       toLower(replace(replace(replace(m.title, ' ', '-'), "'", ''), ':', '')) AS slug
ORDER BY m.title
LIMIT 8;

// APOC does this more robustly:
MATCH (m:Movie)
RETURN m.title, apoc.text.slug(m.title, '-') AS slug
ORDER BY m.title
LIMIT 8;

// ---------------------------------------------------------------------------
// Search operators (not functions, but the tools you actually reach for)
// ---------------------------------------------------------------------------

// Example 14: STARTS WITH / ENDS WITH / CONTAINS are case-sensitive and can
// use indexes; the regex operator =~ cannot.
MATCH (m:Movie) WHERE m.title STARTS WITH 'The' RETURN m.title ORDER BY m.title;
MATCH (m:Movie) WHERE m.title ENDS WITH 'Men'   RETURN m.title;
MATCH (m:Movie) WHERE m.title CONTAINS 'Matrix' RETURN m.title ORDER BY m.title;
MATCH (m:Movie) WHERE m.title =~ '(?i).*matrix.*' RETURN m.title ORDER BY m.title;

// ---------------------------------------------------------------------------
// Formatting
// ---------------------------------------------------------------------------

// Example 15: Concatenation requires explicit conversion of non-strings
MATCH (m:Movie)
RETURN m.title + ' (' + toString(m.released) + ', ' + toString(m.runtime) + ' min)' AS display
ORDER BY m.title
LIMIT 8;

// Example 16: apoc.text.format is a printf-style alternative
MATCH (m:Movie)
RETURN apoc.text.format('%s (%d) - $%,d revenue', [m.title, m.released, m.revenue]) AS line
ORDER BY m.title
LIMIT 8;

// Example 17: Padding and alignment
RETURN apoc.text.lpad('7', 3, '0')     AS zero_padded,
       apoc.text.rpad('name', 10, '.') AS dotted,
       apoc.text.lpad('x', 5, ' ')     AS right_aligned;

// Example 18: A fixed-width report
MATCH (m:Movie)
RETURN apoc.text.rpad(m.title, 26, ' ') + apoc.text.lpad(toString(m.released), 6, ' ') AS row
ORDER BY m.title
LIMIT 10;

// Example 19: Capitalization helpers
RETURN apoc.text.capitalize('matrix')           AS first_letter,
       apoc.text.capitalizeAll('the matrix')    AS every_word,
       apoc.text.decapitalize('The Matrix')     AS lowered_first,
       apoc.text.camelCase('the matrix reloaded')  AS camel,
       apoc.text.snakeCase('The Matrix Reloaded') AS snake,
       apoc.text.upperCamelCase('the matrix')   AS pascal;

// ---------------------------------------------------------------------------
// Cleaning and normalization
// ---------------------------------------------------------------------------

// Example 20: apoc.text.clean strips punctuation and lowercases - handy for
// building a comparison key
RETURN apoc.text.clean("The Devil's Advocate!") AS cleaned,
       apoc.text.clean('  The   Matrix  ')      AS whitespace_collapsed;

// Example 21: Collapse repeated whitespace with a regex replace
RETURN apoc.text.replace('The   Matrix    Reloaded', '\\s+', ' ') AS normalized;

// Example 22: Unicode normalization (Neo4j 5.17+) - important when comparing
// text that may use combining characters
RETURN normalize('é', NFC) AS composed,
       normalize('é', NFD)       AS decomposed;

// ---------------------------------------------------------------------------
// Fuzzy matching and similarity
// ---------------------------------------------------------------------------

// Example 23: Levenshtein distance and similarity
RETURN apoc.text.levenshteinDistance('matrix', 'matriks')   AS edit_distance,
       apoc.text.levenshteinSimilarity('matrix', 'matriks') AS similarity;

// Example 24: Fuzzy title lookup without an index
MATCH (m:Movie)
WITH m, apoc.text.levenshteinSimilarity(toLower(m.title), 'the matriks') AS score
WHERE score > 0.7
RETURN m.title, round(score, 3) AS score
ORDER BY score DESC;

// Example 25: Other similarity measures
RETURN apoc.text.jaroWinklerDistance('Keanu', 'Keanue') AS jaro_winkler,
       apoc.text.sorensenDiceSimilarity('Keanu Reeves', 'Keanu Reves') AS sorensen,
       apoc.text.hammingDistance('karolin', 'kathrin') AS hamming;

// Example 26: Phonetic matching - find names that sound alike
RETURN apoc.text.phonetic('Reeves')  AS soundex_reeves,
       apoc.text.phonetic('Reaves')  AS soundex_reaves;

// phoneticDelta is a *procedure*, not a function, so it needs CALL ... YIELD
// rather than sitting inside a RETURN. delta runs 0-4; 4 means they sound
// identical.
CALL apoc.text.phoneticDelta('Reeves', 'Reaves')
YIELD phonetic1, phonetic2, delta
RETURN phonetic1, phonetic2, delta;

// Example 27: Deduplication candidates in real data
MATCH (a:Person), (b:Person)
WHERE a.name < b.name
  AND apoc.text.levenshteinSimilarity(a.name, b.name) > 0.8
RETURN a.name, b.name,
       round(apoc.text.levenshteinSimilarity(a.name, b.name), 3) AS similarity
ORDER BY similarity DESC;

// ---------------------------------------------------------------------------
// Regular expression helpers
// ---------------------------------------------------------------------------

// Example 28: Capture groups
RETURN apoc.text.regexGroups('The Matrix (1999)', '(.+) \\((\\d{4})\\)') AS groups;

// Example 29: Test and replace
RETURN 'The Matrix' =~ '.*Matrix.*'                       AS matches,
       apoc.text.replace('a1b2c3', '\\d', '#')            AS digits_masked,
       apoc.text.split('a, b ,c', '\\s*,\\s*')            AS split_on_commas;

// ---------------------------------------------------------------------------
// Encoding and hashing
// ---------------------------------------------------------------------------

// Example 30: Base64 and URL encoding
RETURN apoc.text.base64Encode('The Matrix')       AS encoded,
       apoc.text.base64Decode('VGhlIE1hdHJpeA==') AS decoded,
       apoc.text.urlencode('a b&c')               AS url_encoded,
       apoc.text.urldecode('a%20b%26c')           AS url_decoded;

// Example 31: Hashing - useful for a deterministic surrogate key
RETURN apoc.util.md5(['The Matrix', 1999])  AS md5_key,
       apoc.util.sha256(['The Matrix'])     AS sha256_key;

// ---------------------------------------------------------------------------
// Quick reference
// ---------------------------------------------------------------------------
//   Built in
//     toUpper, toLower, trim, ltrim, rtrim
//     substring(s, start[, len]), left(s, n), right(s, n)
//     split(s, delim), replace(s, from, to), reverse(s)
//     size(s), toString(x), normalize(s, form)
//     STARTS WITH / ENDS WITH / CONTAINS / =~
//
//   APOC (apoc.text.*)
//     join, format, lpad, rpad, slug, clean, replace, split, regexGroups
//     capitalize, capitalizeAll, decapitalize, camelCase, snakeCase, upperCamelCase
//     levenshteinDistance, levenshteinSimilarity, jaroWinklerDistance
//     sorensenDiceSimilarity, hammingDistance, phonetic
//     (phoneticDelta is a procedure - CALL it, do not use it in a RETURN)
//     base64Encode/Decode, urlencode/urldecode, byteCount
