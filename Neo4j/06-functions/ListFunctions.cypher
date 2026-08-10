// List Functions and Comprehensions
// Lists are first-class in Cypher: comprehensions, reduce, range, and the APOC
// collection library.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// Built-in list functions
// ---------------------------------------------------------------------------

// Example 1: The core set
WITH [3, 1, 4, 1, 5, 9, 2, 6] AS nums
RETURN nums,
       size(nums)     AS length,
       head(nums)     AS first,
       last(nums)     AS final,
       tail(nums)     AS all_but_first,
       reverse(nums)  AS reversed,
       nums[2]        AS third,
       nums[-2]       AS second_to_last,
       nums[1..4]     AS slice;

// Example 2: range - inclusive of both ends, with an optional step
RETURN range(1, 5)        AS one_to_five,
       range(0, 10, 2)    AS evens,
       range(10, 1, -2)   AS countdown,
       range(1, 0)        AS empty_when_reversed_without_step;

// Example 3: reverse works on strings too
RETURN reverse([1, 2, 3]) AS list_reversed,
       reverse('Cypher')  AS string_reversed;

// ---------------------------------------------------------------------------
// List comprehensions
// ---------------------------------------------------------------------------
// Syntax: [variable IN list WHERE predicate | expression]
// Both the WHERE and the | expression are optional.

// Example 4: Map only
RETURN [x IN range(1, 5) | x * x] AS squares;

// Example 5: Filter only
RETURN [x IN range(1, 10) WHERE x % 3 = 0] AS multiples_of_three;

// Example 6: Filter and map together
RETURN [x IN range(1, 10) WHERE x % 2 = 0 | x * 10] AS evens_times_ten;

// Example 7: Over a list property
MATCH (p:Person)-[r:ACTED_IN]->(m:Movie)
WHERE size(r.roles) > 1
RETURN p.name, m.title, [role IN r.roles | toUpper(role)] AS shouted_roles;

// Example 8: Over a collected list of nodes
MATCH (g:Genre {name: 'Sci-Fi'})<-[:IN_GENRE]-(m:Movie)
WITH collect(m) AS films
RETURN [f IN films WHERE f.released >= 2000 | f.title] AS modern_titles,
       [f IN films | {title: f.title, decade: f.released / 10 * 10}] AS with_decade;

// Example 9: Nested comprehension
MATCH (g:Genre)<-[:IN_GENRE]-(m:Movie)
WITH g, collect(m.title) AS titles
WITH collect({genre: g.name, titles: titles}) AS grouped
RETURN [row IN grouped WHERE size(row.titles) >= 5 | row.genre] AS big_genres;

// Example 10: Removing nulls
WITH [1, null, 3, null, 5] AS mixed
RETURN [x IN mixed WHERE x IS NOT NULL] AS cleaned;

// ---------------------------------------------------------------------------
// Pattern comprehensions
// ---------------------------------------------------------------------------
// Syntax: [pattern WHERE predicate | expression]
// Runs a pattern match inline and collects the projection. Never multiplies
// the outer row, and yields [] rather than dropping the row when nothing
// matches - the two reasons to prefer it over an extra MATCH.

// Example 11: Basic pattern comprehension
MATCH (p:Person {name: 'Keanu Reeves'})
RETURN p.name, [(p)-[:ACTED_IN]->(m:Movie) | m.title] AS films;

// Example 12: With a filter and a computed projection
MATCH (p:Person {name: 'Tom Hanks'})
RETURN p.name,
       [(p)-[:ACTED_IN]->(m:Movie) WHERE m.released > 1996
          | m.title + ' (' + toString(m.released) + ')'] AS later_films;

// Example 13: Several comprehensions on one row - each independent, no
// multiplication between them
MATCH (m:Movie {title: 'The Matrix'})
RETURN m.title,
       [(m)<-[:ACTED_IN]-(p:Person) | p.name]  AS cast,
       [(m)<-[:DIRECTED]-(p:Person) | p.name]  AS directors,
       [(m)-[:IN_GENRE]->(g:Genre)  | g.name]  AS genres,
       [(m)-[:PRODUCED_BY]->(s:Studio) | s.name] AS studios;

// Example 14: Comprehension including relationship properties
MATCH (m:Movie {title: 'Apollo 13'})
RETURN m.title,
       [(m)<-[r:ACTED_IN]-(p:Person) | {actor: p.name, billing: r.billing}] AS credits;

// Example 15: Empty result gives [], so the row survives
MATCH (p:Person) WHERE p.name IN ['Keanu Reeves', 'Aaron Sorkin']
RETURN p.name, [(p)-[:ACTED_IN]->(m:Movie) | m.title] AS films;

// ---------------------------------------------------------------------------
// reduce
// ---------------------------------------------------------------------------
// reduce(accumulator = initial, x IN list | expression)
// The only fold Cypher has. Use it for sums, products, and running state.

// Example 16: Sum and product
RETURN reduce(total = 0, x IN [1, 2, 3, 4, 5] | total + x) AS sum,
       reduce(product = 1, x IN [1, 2, 3, 4, 5] | product * x) AS factorial_5;

// Example 17: Over graph data
MATCH (g:Genre {name: 'Action'})<-[:IN_GENRE]-(m:Movie)
WITH collect(m) AS films
RETURN size(films) AS count,
       reduce(total = 0, f IN films | total + f.revenue) AS combined_revenue,
       reduce(longest = 0, f IN films | CASE WHEN f.runtime > longest THEN f.runtime ELSE longest END)
         AS longest_runtime;

// Example 18: Build a string
MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(p:Person)
WITH collect(p.name) AS cast
RETURN reduce(s = '', name IN cast | s + CASE WHEN s = '' THEN '' ELSE ', ' END + name)
         AS cast_line;

// The idiomatic version of the above is simply:
MATCH (m:Movie {title: 'The Matrix'})<-[:ACTED_IN]-(p:Person)
RETURN apoc.text.join(collect(p.name), ', ') AS cast_line;

// Example 19: Accumulate along a path
MATCH p = (a:User {name: 'alice'})-[r:FOLLOWS*1..3]->(b:User)
RETURN [n IN nodes(p) | n.name] AS route,
       reduce(days = 0, f IN relationships(p) | days + 1) AS hop_count,
       length(p) AS also_hop_count;

// Example 20: A running maximum with state carried in a map
WITH [3, 7, 2, 9, 4] AS values
RETURN reduce(
  s = {max: -1, count: 0},
  v IN values |
  {max: CASE WHEN v > s.max THEN v ELSE s.max END, count: s.count + 1}
) AS folded;

// ---------------------------------------------------------------------------
// Sorting and set operations
// ---------------------------------------------------------------------------
// Cypher has no built-in list sort. Use APOC, or UNWIND-ORDER BY-collect.

// Example 21: Sort with APOC
// There is no apoc.coll.reverse - the built-in reverse() works on lists.
RETURN apoc.coll.sort([3, 1, 4, 1, 5])          AS sorted,
       reverse(apoc.coll.sort([3, 1, 4]))       AS descending,
       apoc.coll.sort(['pear', 'apple', 'fig']) AS sorted_strings;

// apoc.coll.sortNodes sorts a list of NODES by a property - note the leading
// '^' for ascending; without it the sort is descending.
MATCH (m:Movie)-[:IN_GENRE]->(:Genre {name: 'Sci-Fi'})
WITH collect(m) AS films
RETURN [f IN apoc.coll.sortNodes(films, '^released') | f.title] AS oldest_first,
       [f IN apoc.coll.sortNodes(films, 'released')  | f.title] AS newest_first;

// Example 22: Sort without APOC
MATCH (m:Movie)-[:IN_GENRE]->(g:Genre {name: 'Action'})
WITH m ORDER BY m.released
RETURN collect(m.title) AS chronological;

// Example 23: Set operations with APOC
WITH [1, 2, 3, 4] AS a, [3, 4, 5, 6] AS b
RETURN apoc.coll.union(a, b)           AS union_distinct,
       apoc.coll.intersection(a, b)    AS intersection,
       apoc.coll.subtract(a, b)        AS a_minus_b,
       apoc.coll.disjunction(a, b)     AS symmetric_difference,
       apoc.coll.unionAll(a, b)        AS union_with_duplicates;

// Example 24: Deduplicate
RETURN apoc.coll.toSet([1, 1, 2, 2, 3]) AS deduplicated,
       apoc.coll.duplicates([1, 1, 2, 3, 3]) AS the_duplicates;

// Example 25: Set operations on real data - genres shared by two actors
MATCH (a:Person {name: 'Keanu Reeves'})-[:ACTED_IN]->(:Movie)-[:IN_GENRE]->(g1:Genre)
WITH collect(DISTINCT g1.name) AS keanuGenres
MATCH (b:Person {name: 'Tom Hanks'})-[:ACTED_IN]->(:Movie)-[:IN_GENRE]->(g2:Genre)
WITH keanuGenres, collect(DISTINCT g2.name) AS hanksGenres
RETURN apoc.coll.intersection(keanuGenres, hanksGenres) AS both,
       apoc.coll.subtract(keanuGenres, hanksGenres)     AS keanu_only,
       apoc.coll.subtract(hanksGenres, keanuGenres)     AS hanks_only;

// ---------------------------------------------------------------------------
// Aggregation and statistics over lists
// ---------------------------------------------------------------------------

// Example 26: APOC list aggregates - useful when the values are already a list
WITH [4, 8, 15, 16, 23, 42] AS values
RETURN apoc.coll.min(values)     AS minimum,
       apoc.coll.max(values)     AS maximum,
       apoc.coll.sum(values)     AS total,
       apoc.coll.avg(values)     AS mean,
       apoc.coll.sumLongs(values) AS integer_total;

// Example 27: Slicing and partitioning
WITH range(1, 10) AS values
RETURN apoc.coll.partition(values, 3)  AS chunks_of_three,
       values[0..3]                     AS first_three,
       apoc.coll.shuffle(values)        AS shuffled,
       apoc.coll.randomItem(values)     AS one_random;

// Example 28: Zip and pairs
WITH ['a', 'b', 'c'] AS keys, [1, 2, 3] AS values
RETURN apoc.coll.zip(keys, values) AS zipped,
       apoc.map.fromLists(keys, values) AS as_map,
       apoc.coll.pairs([1, 2, 3])    AS consecutive_pairs;

// Example 29: Membership and position
WITH ['alpha', 'beta', 'gamma'] AS items
RETURN 'beta' IN items                        AS contains,
       apoc.coll.indexOf(items, 'gamma')      AS position,
       apoc.coll.containsAll(items, ['alpha', 'beta']) AS contains_all;

// ---------------------------------------------------------------------------
// Practical patterns
// ---------------------------------------------------------------------------

// Example 30: Jaccard similarity between two actors' genre sets
MATCH (a:Person {name: 'Keanu Reeves'})-[:ACTED_IN]->(:Movie)-[:IN_GENRE]->(g1:Genre)
WITH collect(DISTINCT g1.name) AS setA
MATCH (b:Person {name: 'Tom Cruise'})-[:ACTED_IN]->(:Movie)-[:IN_GENRE]->(g2:Genre)
WITH setA, collect(DISTINCT g2.name) AS setB
RETURN setA, setB,
       size(apoc.coll.intersection(setA, setB)) AS shared,
       size(apoc.coll.union(setA, setB)) AS total,
       round(1.0 * size(apoc.coll.intersection(setA, setB))
                 / size(apoc.coll.union(setA, setB)), 3) AS jaccard;

// Example 31: Building a nested result without extra MATCHes
MATCH (s:Studio)
RETURN s.name AS studio,
       [(m:Movie)-[:PRODUCED_BY]->(s) | {
         title: m.title,
         year: m.released,
         genres: [(m)-[:IN_GENRE]->(g:Genre) | g.name]
       }] AS catalogue
ORDER BY studio;

// Example 32: Rank within a list
MATCH (m:Movie)
WITH m ORDER BY m.revenue DESC
WITH collect(m) AS ranked
UNWIND range(0, size(ranked) - 1) AS i
RETURN i + 1 AS rank, ranked[i].title AS title, ranked[i].revenue AS revenue
ORDER BY rank
LIMIT 10;
