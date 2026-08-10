// ORDER BY, SKIP, and LIMIT
// Sorting and pagination, and why the placement of LIMIT changes performance
// far more than it changes the answer.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// ORDER BY
// ---------------------------------------------------------------------------

// Example 1: Ascending is the default
MATCH (m:Movie) RETURN m.title, m.released ORDER BY m.released;

// Example 2: Descending
MATCH (m:Movie) RETURN m.title, m.released ORDER BY m.released DESC;

// Example 3: Several sort keys, mixed directions. Applied left to right.
MATCH (m:Movie)
RETURN m.title, m.released, m.runtime
ORDER BY m.released DESC, m.runtime ASC, m.title;

// Example 4: Sort by an expression
MATCH (m:Movie)
RETURN m.title, m.revenue - m.budget AS profit
ORDER BY m.revenue - m.budget DESC
LIMIT 5;

// Example 5: Sort by an alias declared in the same RETURN
MATCH (m:Movie)
RETURN m.title, m.revenue - m.budget AS profit
ORDER BY profit DESC
LIMIT 5;

// Example 6: Sort by something not returned
MATCH (m:Movie)
RETURN m.title
ORDER BY m.revenue DESC
LIMIT 5;

// Example 7: Sort by an aggregate
MATCH (p:Person)-[:ACTED_IN]->(m:Movie)
RETURN p.name, count(m) AS films
ORDER BY films DESC, p.name
LIMIT 10;

// Example 8: Sort by a boolean - false sorts before true
MATCH (m:Movie)
RETURN m.title, m.revenue > m.budget AS profitable
ORDER BY profitable DESC, m.title
LIMIT 8;

// ---------------------------------------------------------------------------
// Sort order across types
// ---------------------------------------------------------------------------
// Within a type the order is the natural one. Across types Cypher uses a
// fixed ordering, ascending:
//   MAP < NODE < RELATIONSHIP < LIST < PATH < STRING < BOOLEAN < NUMBER < null
// Mixed-type sorting is legal but rarely what you want.

// Example 9: Nulls sort LAST ascending, FIRST descending
MATCH (m:Movie) RETURN m.title, m.tagline ORDER BY m.tagline ASC LIMIT 4;

MATCH (m:Movie) RETURN m.title, m.tagline ORDER BY m.tagline DESC LIMIT 4;

// Example 10: Force nulls where you want them with a leading sort key
MATCH (m:Movie)
RETURN m.title, m.tagline
ORDER BY (m.tagline IS NULL) DESC, m.tagline
LIMIT 5;

// Example 11: Strings sort by code point, so uppercase precedes lowercase and
// accented characters land after 'z'. Normalize if you need human ordering.
UNWIND ['banana', 'Apple', 'cherry', 'Émile', 'apple'] AS word
RETURN word ORDER BY word;

UNWIND ['banana', 'Apple', 'cherry', 'Émile', 'apple'] AS word
RETURN word ORDER BY toLower(word);

// ---------------------------------------------------------------------------
// SKIP and LIMIT
// ---------------------------------------------------------------------------

// Example 12: LIMIT alone
MATCH (m:Movie) RETURN m.title ORDER BY m.title LIMIT 5;

// Example 13: Pagination. SKIP must be paired with a deterministic ORDER BY
// or pages will overlap and drop rows.
MATCH (m:Movie) RETURN m.title ORDER BY m.title SKIP 0 LIMIT 5;
MATCH (m:Movie) RETURN m.title ORDER BY m.title SKIP 5 LIMIT 5;
MATCH (m:Movie) RETURN m.title ORDER BY m.title SKIP 10 LIMIT 5;

// Example 14: A non-unique sort key makes paging unstable. Add a tiebreaker.
MATCH (m:Movie) RETURN m.title, m.released ORDER BY m.released SKIP 4 LIMIT 4;

MATCH (m:Movie) RETURN m.title, m.released ORDER BY m.released, m.title SKIP 4 LIMIT 4;

// Example 15: SKIP and LIMIT accept literals, expressions over literals, and
// parameters - but NOT variables. The planner has to know the value before the
// query runs, and a variable is only known while it runs:
//   WITH 5 AS pageSize ... LIMIT pageSize     -- error
// Parameters are the right way to paginate. In cypher-shell:
:param page => 2
:param pageSize => 5

MATCH (m:Movie)
RETURN m.title
ORDER BY m.title
SKIP ($page - 1) * $pageSize
LIMIT $pageSize;

// Example 16: Keyset pagination - far cheaper than SKIP for deep pages,
// because the index seek starts where the last page ended instead of
// counting past every skipped row.
MATCH (m:Movie)
WHERE m.title > 'Cloud Atlas'          // the last title from the previous page
RETURN m.title
ORDER BY m.title
LIMIT 5;

// ---------------------------------------------------------------------------
// Placement matters
// ---------------------------------------------------------------------------

// Example 17: LIMIT inside a WITH truncates BEFORE the next stage runs, so
// the expansion only touches the surviving rows.
PROFILE
MATCH (m:Movie)
WITH m ORDER BY m.revenue DESC LIMIT 3
MATCH (m)<-[:ACTED_IN]-(p:Person)
RETURN m.title, collect(p.name) AS cast;

// Example 18: The same LIMIT at the end expands every movie first, then
// discards. Compare the db hits.
PROFILE
MATCH (m:Movie)<-[:ACTED_IN]-(p:Person)
WITH m, collect(p.name) AS cast
RETURN m.title, cast
ORDER BY m.revenue DESC
LIMIT 3;

// Example 19: LIMIT with no ORDER BY returns an arbitrary subset. It is
// stable-looking on a small graph and will change under you on a large one.
MATCH (m:Movie) RETURN m.title LIMIT 3;

// ---------------------------------------------------------------------------
// Top-N patterns
// ---------------------------------------------------------------------------

// Example 20: Global top N
MATCH (m:Movie)
RETURN m.title, m.revenue
ORDER BY m.revenue DESC
LIMIT 5;

// Example 21: Top N per group - order, collect, slice the list
MATCH (g:Genre)<-[:IN_GENRE]-(m:Movie)
WITH g, m ORDER BY m.revenue DESC
WITH g, collect({title: m.title, revenue: m.revenue})[0..3] AS top
RETURN g.name AS genre, top
ORDER BY genre;

// Example 22: Top N per group, flattened back into rows with a rank column
MATCH (g:Genre)<-[:IN_GENRE]-(m:Movie)
WITH g, m ORDER BY m.revenue DESC
WITH g, collect(m) AS films
UNWIND range(0, apoc.coll.min([2, size(films) - 1])) AS idx
RETURN g.name AS genre,
       idx + 1 AS rank,
       films[idx].title AS title,
       films[idx].revenue AS revenue
ORDER BY genre, rank;

// Example 23: Bottom N is just the reverse sort
MATCH (m:Movie)
RETURN m.title, m.revenue
ORDER BY m.revenue ASC
LIMIT 5;

// Example 24: Ties. LIMIT cuts arbitrarily among equal values; if you need
// every tied row, filter on the threshold instead.
MATCH (m:Movie)
WITH m ORDER BY m.released DESC LIMIT 1
WITH m.released AS latestYear
MATCH (m:Movie) WHERE m.released = latestYear
RETURN m.title, m.released;

// ---------------------------------------------------------------------------
// Index-backed ordering
// ---------------------------------------------------------------------------
// A range index stores values in order, so an ORDER BY on an indexed property
// can be satisfied by scanning the index rather than sorting. Look for the
// absence of a `Sort` operator in the plan.

// Example 25: The unique constraint on :Movie(title) backs a range index, so
// ordering by title needs no sort step
EXPLAIN MATCH (m:Movie) RETURN m.title ORDER BY m.title;

// Example 26: released is not indexed here, so this plans a Sort
EXPLAIN MATCH (m:Movie) RETURN m.title ORDER BY m.released;

// Example 27: Add an index and the Sort disappears
CREATE INDEX movie_released_idx IF NOT EXISTS FOR (m:Movie) ON (m.released);
CALL db.awaitIndexes(30);

EXPLAIN MATCH (m:Movie) WHERE m.released > 1990 RETURN m.title ORDER BY m.released;

DROP INDEX movie_released_idx IF EXISTS;

// ---------------------------------------------------------------------------
// Cost
// ---------------------------------------------------------------------------
// - ORDER BY without an index materializes and sorts the whole result set
// - ORDER BY + LIMIT uses a bounded top-N sort, which only keeps N rows in
//   memory - much cheaper than a full sort
// - SKIP still computes and discards every skipped row; deep pagination is
//   O(offset). Use keyset pagination (Example 16) for anything beyond a few
//   hundred pages.
