// FOREACH
// The only looping construct in Cypher: run write clauses once per element of
// a list, without producing rows.
//
// Writes: everything here carries the :Demo label and is deleted at the end.

// ---------------------------------------------------------------------------
// FOREACH vs UNWIND
// ---------------------------------------------------------------------------
//   UNWIND   turns a list into ROWS; the rest of the query then runs per row,
//            and can MATCH, WHERE, RETURN - anything.
//   FOREACH  runs write clauses per list element WITHOUT changing the row
//            count. Only CREATE, MERGE, SET, REMOVE, DELETE, and nested
//            FOREACH are allowed inside it. No MATCH, no WHERE, no RETURN.
//
// Use UNWIND when you need to read as part of the loop; FOREACH when you are
// purely writing and want to keep the current row intact.

// ---------------------------------------------------------------------------
// Basic usage
// ---------------------------------------------------------------------------

// Example 1: Create a node per list element
FOREACH (name IN ['Ada', 'Grace', 'Alan', 'Barbara'] |
  CREATE (:Demo:Scientist {name: name})
);

MATCH (p:Demo:Scientist) RETURN p.name AS created ORDER BY created;

// Example 2: The UNWIND equivalent. Same effect, but it produces rows, so it
// can return what it made.
UNWIND ['Edsger', 'Frances'] AS name
CREATE (p:Demo:Scientist {name: name})
RETURN p.name AS created;

// Example 3: FOREACH over a range
FOREACH (i IN range(1, 5) |
  CREATE (:Demo:Ticket {seq: i, title: 'Ticket #' + toString(i)})
);

MATCH (t:Demo:Ticket) RETURN t.seq, t.title ORDER BY t.seq;

// Example 4: FOREACH over a list held in a variable, with the current row
// still in scope. This is FOREACH's real strength - `p` stays bound.
MATCH (p:Demo:Scientist {name: 'Ada'})
FOREACH (skill IN ['Cypher', 'Java', 'Python'] |
  MERGE (s:Demo:Skill {name: skill})
  MERGE (p)-[:HAS_SKILL]->(s)
);

MATCH (p:Demo:Scientist {name: 'Ada'})-[:HAS_SKILL]->(s:Demo:Skill)
RETURN p.name, collect(s.name) AS skills;

// ---------------------------------------------------------------------------
// FOREACH over a collected list
// ---------------------------------------------------------------------------

// Example 5: collect() then FOREACH - update a whole set without re-matching
MATCH (p:Demo:Scientist)
WITH collect(p) AS people
FOREACH (person IN people |
  SET person.processed = true, person.processedAt = date('2024-06-01')
);

MATCH (p:Demo:Scientist) RETURN p.name, p.processed ORDER BY p.name;

// Example 6: FOREACH over the nodes of a path - a common idiom for marking a
// traversal result.
MATCH (a:Demo:Scientist {name: 'Ada'})
MATCH (b:Demo:Scientist {name: 'Grace'})
CREATE (a)-[:REPORTS_TO]->(b);

MATCH path = (:Demo:Scientist {name: 'Ada'})-[:REPORTS_TO*]->(:Demo:Scientist)
FOREACH (n IN nodes(path) | SET n.onReportingChain = true);

MATCH (p:Demo:Scientist) WHERE p.onReportingChain
RETURN p.name AS on_chain ORDER BY p.name;

// Example 7: FOREACH over relationships(path)
MATCH path = (:Demo:Scientist {name: 'Ada'})-[:REPORTS_TO*]->(:Demo:Scientist)
FOREACH (r IN relationships(path) | SET r.audited = true);

MATCH ()-[r:REPORTS_TO]->() RETURN r.audited AS audited;

// ---------------------------------------------------------------------------
// Conditional writes - the CASE/FOREACH idiom
// ---------------------------------------------------------------------------
// Cypher has no IF. The trick is to FOREACH over a list that has one element
// when the condition holds and zero elements when it does not, so the body
// runs once or not at all.

// Example 8: Set a property only on rows that qualify
MATCH (t:Demo:Ticket)
FOREACH (_ IN CASE WHEN t.seq > 3 THEN [1] ELSE [] END |
  SET t.priority = 'high'
);

MATCH (t:Demo:Ticket) RETURN t.seq, t.priority ORDER BY t.seq;

// Example 9: Conditionally create a relationship. A plain WHERE would drop the
// row entirely, which matters when later clauses still need it.
MATCH (p:Demo:Scientist)
FOREACH (_ IN CASE WHEN p.name STARTS WITH 'A' THEN [1] ELSE [] END |
  MERGE (g:Demo:Group {name: 'A-Team'})
  MERGE (p)-[:IN_GROUP]->(g)
);

MATCH (p:Demo:Scientist)-[:IN_GROUP]->(g:Demo:Group)
RETURN g.name AS group, collect(p.name) AS members;

// Example 10: Two branches - one FOREACH per outcome
MATCH (t:Demo:Ticket)
FOREACH (_ IN CASE WHEN t.seq % 2 = 0 THEN [1] ELSE [] END | SET t.parity = 'even')
FOREACH (_ IN CASE WHEN t.seq % 2 = 1 THEN [1] ELSE [] END | SET t.parity = 'odd');

MATCH (t:Demo:Ticket) RETURN t.seq, t.parity ORDER BY t.seq;

// Example 11: The same conditional, written as a CASE value instead. Prefer
// this when you are only choosing a value - it is far more readable.
MATCH (t:Demo:Ticket)
SET t.parity = CASE WHEN t.seq % 2 = 0 THEN 'even' ELSE 'odd' END
RETURN t.seq, t.parity ORDER BY t.seq;

// The FOREACH/CASE idiom earns its keep when the conditional part is a
// CREATE, MERGE, or DELETE - things a CASE expression cannot do.

// ---------------------------------------------------------------------------
// Nesting
// ---------------------------------------------------------------------------

// Example 12: FOREACH inside FOREACH - build a small grid
FOREACH (row IN range(1, 3) |
  FOREACH (col IN range(1, 3) |
    CREATE (:Demo:Cell {row: row, col: col, label: toString(row) + ':' + toString(col)})
  )
);

MATCH (c:Demo:Cell) RETURN count(c) AS cells, collect(c.label)[0..4] AS sample;

// Example 13: Nesting over a list of maps
MATCH (p:Demo:Scientist {name: 'Grace'})
FOREACH (item IN [
  {type: 'Award', name: 'Turing Award'},
  {type: 'Award', name: 'National Medal'},
  {type: 'Role',  name: 'Rear Admiral'}
] |
  MERGE (n:Demo:Honour {name: item.name})
  SET n.category = item.type
  MERGE (p)-[:RECEIVED]->(n)
);

MATCH (p:Demo:Scientist {name: 'Grace'})-[:RECEIVED]->(h:Demo:Honour)
RETURN h.name, h.category ORDER BY h.name;

// ---------------------------------------------------------------------------
// Deleting inside FOREACH
// ---------------------------------------------------------------------------

// Example 14: DETACH DELETE over a collected list
MATCH (c:Demo:Cell)
WITH collect(c) AS cells
FOREACH (c IN cells | DETACH DELETE c);

MATCH (c:Demo:Cell) RETURN count(c) AS cells_remaining;

// ---------------------------------------------------------------------------
// Limitations to remember
// ---------------------------------------------------------------------------
// Inside FOREACH you may ONLY use:
//   CREATE, MERGE, SET, REMOVE, DELETE, DETACH DELETE, and nested FOREACH
//
// You may NOT use MATCH, OPTIONAL MATCH, WITH, WHERE, RETURN, CALL, or UNWIND.
// Variables created inside a FOREACH are not visible outside it.
// If you need any of those, restructure with UNWIND instead:
//
//   UNWIND $rows AS row
//   MATCH (p:Person {id: row.id})       // MATCH is fine here
//   SET p.name = row.name

// Example 15: The UNWIND rewrite of a FOREACH that needed a MATCH
UNWIND ['Ada', 'Grace'] AS name
MATCH (p:Demo:Scientist {name: name})
MERGE (g:Demo:Group {name: 'Pioneers'})
MERGE (p)-[:IN_GROUP]->(g)
RETURN name AS added;

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
MATCH (n:Demo) DETACH DELETE n;

MATCH (n:Demo) RETURN count(n) AS demo_nodes_remaining;
