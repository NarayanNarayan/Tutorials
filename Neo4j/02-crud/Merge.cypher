// MERGE
// "Match the pattern, or create it." The single most misunderstood clause in
// Cypher, and the one that causes the most duplicate data.
//
// Writes: everything created here carries the :Demo label and is deleted at
// the end of the file. The sample graph is untouched.

// ---------------------------------------------------------------------------
// The rule
// ---------------------------------------------------------------------------
// MERGE matches the ENTIRE pattern. If the whole pattern already exists, it
// binds to it and creates nothing. If ANY part is missing, it creates the
// WHOLE pattern - including nodes you may have expected it to reuse.
//
// That last sentence is the source of nearly every MERGE bug.

// ---------------------------------------------------------------------------
// Merging nodes
// ---------------------------------------------------------------------------

// Example 1: First run creates, second run matches. Run it twice - still one node.
MERGE (p:Demo:Scientist {name: 'Ada Lovelace'})
RETURN p.name AS name, elementId(p) AS id;

MERGE (p:Demo:Scientist {name: 'Ada Lovelace'})
RETURN p.name AS name, elementId(p) AS id;   // same id as above

MATCH (p:Demo {name: 'Ada Lovelace'}) RETURN count(p) AS how_many;  // 1

// Example 2: MERGE matches on EVERY property in the pattern. Adding `born`
// makes this a different pattern, so it creates a SECOND Ada node.
MERGE (p:Demo:Scientist {name: 'Ada Lovelace', born: 1815})
RETURN p.name, p.born;

MATCH (p:Demo {name: 'Ada Lovelace'}) RETURN count(p) AS how_many;  // 2 - oops

// Clean that up before continuing
MATCH (p:Demo {name: 'Ada Lovelace'}) DETACH DELETE p;

// Example 3: The correct idiom - MERGE on the business key ONLY, then set the
// rest with ON CREATE / ON MATCH. This is idempotent no matter how often it runs.
MERGE (p:Demo:Scientist {name: 'Ada Lovelace'})
  ON CREATE SET p.born = 1815, p.createdAt = datetime(), p.timesSeen = 1
  ON MATCH  SET p.updatedAt = datetime(), p.timesSeen = coalesce(p.timesSeen, 0) + 1
RETURN p.name AS name, p.born AS born, p.timesSeen AS times_seen;

// Run again - now the ON MATCH branch fires
MERGE (p:Demo:Scientist {name: 'Ada Lovelace'})
  ON CREATE SET p.born = 1815, p.createdAt = datetime(), p.timesSeen = 1
  ON MATCH  SET p.updatedAt = datetime(), p.timesSeen = coalesce(p.timesSeen, 0) + 1
RETURN p.name AS name, p.timesSeen AS times_seen;  // 2

// Example 4: SET without ON CREATE/ON MATCH applies in both cases
MERGE (p:Demo:Scientist {name: 'Alan Turing'})
SET p.born = 1912, p.lastTouched = datetime()
RETURN p.name, p.born;

// ---------------------------------------------------------------------------
// Merging relationships
// ---------------------------------------------------------------------------

// Example 5: THE CLASSIC MISTAKE. MERGE on a whole three-part pattern. If the
// relationship does not exist, Cypher creates the entire pattern - two brand
// new nodes plus the relationship - even though both people already exist.
MERGE (a:Demo:Scientist {name: 'Ada Lovelace'})-[:KNOWS]->(b:Demo:Scientist {name: 'Alan Turing'});

MATCH (p:Demo:Scientist) WHERE p.name IN ['Ada Lovelace', 'Alan Turing']
RETURN p.name AS name, count(*) AS nodes_with_this_name
ORDER BY name;   // 2 each - duplicates created

// Reset
MATCH (p:Demo) DETACH DELETE p;

// Example 6: THE CORRECT PATTERN. MERGE each node separately, then MERGE the
// relationship between the already-bound variables. Three statements' worth of
// intent, one statement.
MERGE (a:Demo:Scientist {name: 'Ada Lovelace'})
MERGE (b:Demo:Scientist {name: 'Alan Turing'})
MERGE (a)-[r:KNOWS]->(b)
  ON CREATE SET r.since = date('2024-01-01')
RETURN a.name, type(r), b.name;

// Idempotent - run it again, nothing new appears
MERGE (a:Demo:Scientist {name: 'Ada Lovelace'})
MERGE (b:Demo:Scientist {name: 'Alan Turing'})
MERGE (a)-[r:KNOWS]->(b)
RETURN count(*) AS rows;

MATCH (:Demo)-[r:KNOWS]->(:Demo) RETURN count(r) AS knows_relationships;  // 1

// Example 7: MERGE on a relationship ignores direction only if you write it
// undirected - and an undirected MERGE that has to create picks an arbitrary
// direction. Be explicit unless you genuinely do not care.
MERGE (a:Demo:Scientist {name: 'Grace Hopper'})
MERGE (b:Demo:Scientist {name: 'Ada Lovelace'})
MERGE (a)-[r:ADMIRES]->(b)
RETURN a.name, b.name;

// Example 8: Relationship properties are part of the matched pattern too.
// This creates a SECOND KNOWS relationship because the property differs.
MATCH (a:Demo {name: 'Ada Lovelace'}), (b:Demo {name: 'Alan Turing'})
MERGE (a)-[r:KNOWS {context: 'mathematics'}]->(b)
RETURN count(r) AS rows;

MATCH (:Demo)-[r:KNOWS]->(:Demo) RETURN count(r) AS knows_relationships_now;  // 2

// Keep relationship MERGE patterns minimal, then set properties:
MATCH (:Demo)-[r:KNOWS]->(:Demo) DELETE r;

MATCH (a:Demo {name: 'Ada Lovelace'}), (b:Demo {name: 'Alan Turing'})
MERGE (a)-[r:KNOWS]->(b)
  ON CREATE SET r.context = 'mathematics', r.since = date('2024-01-01')
  ON MATCH  SET r.context = 'mathematics'
RETURN count(r) AS knows_relationships;  // 1

// ---------------------------------------------------------------------------
// MERGE with UNWIND - the standard idempotent load
// ---------------------------------------------------------------------------

// Example 9: Load nodes idempotently
UNWIND [
  {name: 'Barbara Liskov', born: 1939},
  {name: 'Donald Knuth',   born: 1938},
  {name: 'Frances Allen',  born: 1932}
] AS row
MERGE (p:Demo:Scientist {name: row.name})
  ON CREATE SET p.born = row.born
RETURN count(*) AS processed;

// Example 10: Load relationships idempotently
UNWIND [
  {from: 'Barbara Liskov', to: 'Donald Knuth'},
  {from: 'Donald Knuth',   to: 'Frances Allen'},
  {from: 'Frances Allen',  to: 'Barbara Liskov'}
] AS row
MATCH (a:Demo:Scientist {name: row.from})
MATCH (b:Demo:Scientist {name: row.to})
MERGE (a)-[:CITES]->(b)
RETURN count(*) AS processed;

// Note MATCH rather than MERGE for the endpoints here: if a name in the input
// is a typo, MATCH silently skips the row while MERGE would happily invent a
// node. When the endpoints must already exist, MATCH is the safer choice.

// ---------------------------------------------------------------------------
// MERGE and indexes - this is not optional at scale
// ---------------------------------------------------------------------------
// MERGE has to look the pattern up first. Without an index on the merge key,
// every MERGE is a full label scan, so an import degrades quadratically.

// Example 11: Create the constraint (which creates a backing index) first
CREATE CONSTRAINT demo_person_name IF NOT EXISTS
FOR (p:Demo) REQUIRE p.name IS UNIQUE;

// Example 12: Confirm the plan now seeks rather than scans
EXPLAIN MERGE (p:Demo {name: 'Indexed Lookup'});

// ---------------------------------------------------------------------------
// Concurrency
// ---------------------------------------------------------------------------
// Two transactions running the same MERGE concurrently can both fail to find
// the node and both try to create it. A uniqueness constraint turns that race
// into a constraint violation on one of them rather than a silent duplicate -
// which is exactly why the constraint matters even in single-writer systems.
//
// MERGE takes a lock on the index entry when it creates, so with a constraint
// in place the loser of the race retries and finds the winner's node.
// Without a constraint, you get two nodes and no error.

// Example 13: Merging into a node that a constraint protects
MERGE (p:Demo {name: 'Concurrency Safe'})
  ON CREATE SET p.note = 'protected by demo_person_name'
RETURN p.name, p.note;

// ---------------------------------------------------------------------------
// MERGE vs CREATE - choosing
// ---------------------------------------------------------------------------
//   CREATE   you know the data is new; fastest; duplicates if re-run
//   MERGE    the load may re-run; needs an index; slower per row
//
// For an initial bulk import into an empty database, CREATE is the right
// choice. For anything incremental or re-runnable, MERGE.

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
MATCH (n:Demo) DETACH DELETE n;

DROP CONSTRAINT demo_person_name IF EXISTS;

MATCH (n:Demo) RETURN count(n) AS demo_nodes_remaining;
