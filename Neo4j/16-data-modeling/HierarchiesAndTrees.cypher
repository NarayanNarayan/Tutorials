// Hierarchies, Trees, and Graphs
// Modelling parent/child structures, multi-parent taxonomies, bills of
// materials, and the queries that make them worth storing in a graph.
//
// Requires: nothing - this file builds its own data
// Writes: scratch nodes carry the :Demo label and are deleted at the end.
//
// The relational version of this chapter is the recursive CTE. Every query
// here is a variable-length pattern instead.

// ---------------------------------------------------------------------------
// A simple tree: an org chart
// ---------------------------------------------------------------------------
// One relationship type, one direction. Point *up* (child -> parent) or
// *down* (parent -> child) consistently; mixing the two is the usual source
// of confused traversals. Here: REPORTS_TO points up.

CREATE (ceo:Demo:Employee   {name: 'Dana',   title: 'CEO'})
CREATE (cto:Demo:Employee   {name: 'Elena',  title: 'CTO'})
CREATE (cfo:Demo:Employee   {name: 'Frank',  title: 'CFO'})
CREATE (eng1:Demo:Employee  {name: 'Grace',  title: 'VP Engineering'})
CREATE (eng2:Demo:Employee  {name: 'Hugo',   title: 'VP Platform'})
CREATE (dev1:Demo:Employee  {name: 'Iris',   title: 'Engineer'})
CREATE (dev2:Demo:Employee  {name: 'Jonas',  title: 'Engineer'})
CREATE (dev3:Demo:Employee  {name: 'Kira',   title: 'Engineer'})
CREATE (acc:Demo:Employee   {name: 'Liam',   title: 'Accountant'})
CREATE (cto)-[:REPORTS_TO]->(ceo)
CREATE (cfo)-[:REPORTS_TO]->(ceo)
CREATE (eng1)-[:REPORTS_TO]->(cto)
CREATE (eng2)-[:REPORTS_TO]->(cto)
CREATE (dev1)-[:REPORTS_TO]->(eng1)
CREATE (dev2)-[:REPORTS_TO]->(eng1)
CREATE (dev3)-[:REPORTS_TO]->(eng2)
CREATE (acc)-[:REPORTS_TO]->(cfo);

// Example 1: direct reports - one hop.
MATCH (report:Demo:Employee)-[:REPORTS_TO]->(boss:Demo:Employee {name: 'Elena'})
RETURN boss.name AS manager, collect(report.name) AS direct_reports;

// Example 2: the whole chain of command above someone. The `*` is the
// recursive CTE, in six characters.
MATCH path = (e:Demo:Employee {name: 'Iris'})-[:REPORTS_TO*]->(boss:Demo:Employee)
RETURN [n IN nodes(path) | n.name] AS chain, length(path) AS levels
ORDER BY levels;

// Example 3: everyone underneath someone, at any depth.
MATCH (report:Demo:Employee)-[:REPORTS_TO*]->(:Demo:Employee {name: 'Elena'})
RETURN collect(report.name) AS everyone_below, count(*) AS headcount;

// Example 4: depth of each node - distance from the root.
MATCH (root:Demo:Employee) WHERE NOT (root)-[:REPORTS_TO]->()
MATCH path = (e:Demo:Employee)-[:REPORTS_TO*0..]->(root)
RETURN e.name AS employee, length(path) AS depth
ORDER BY depth, employee;

// Example 5: the leaves - nobody reports to them.
MATCH (e:Demo:Employee)
WHERE NOT ()-[:REPORTS_TO]->(e)
RETURN collect(e.name) AS individual_contributors;

// Example 6: bounded depth. Always bound the traversal when you can; an
// unbounded `*` on a deep or cyclic graph is how queries hang.
MATCH (e:Demo:Employee)-[:REPORTS_TO*1..2]->(boss:Demo:Employee {name: 'Dana'})
RETURN collect(e.name) AS within_two_levels;

// Example 7: quantified path patterns (Neo4j 5.9+) say the same thing with
// more control over what each hop matches.
MATCH (e:Demo:Employee)-[:REPORTS_TO]->{1,2}(boss:Demo:Employee {name: 'Dana'})
RETURN collect(e.name) AS within_two_levels_qpp;

// Example 8: lowest common manager of two people - the deepest shared
// ancestor. Order the candidates by distance and take the nearest.
MATCH (a:Demo:Employee {name: 'Iris'})-[:REPORTS_TO*0..]->(m:Demo:Employee)
MATCH (b:Demo:Employee {name: 'Kira'})-[:REPORTS_TO*0..]->(m)
RETURN m.name AS lowest_common_manager
ORDER BY size([(m)-[:REPORTS_TO*]->(x) | x]) DESC
LIMIT 1;

// ---------------------------------------------------------------------------
// A taxonomy with multiple parents - a DAG, not a tree
// ---------------------------------------------------------------------------
// The moment a node can have two parents it stops being a tree. Nothing in
// the model changes; only your assumptions do. A "path to the root" becomes
// "paths", plural.

CREATE (tech:Demo:Topic     {name: 'Technology'})
CREATE (sci:Demo:Topic      {name: 'Science'})
CREATE (cs:Demo:Topic       {name: 'Computer Science'})
CREATE (ai:Demo:Topic       {name: 'Artificial Intelligence'})
CREATE (ml:Demo:Topic       {name: 'Machine Learning'})
CREATE (stats:Demo:Topic    {name: 'Statistics'})
CREATE (math:Demo:Topic     {name: 'Mathematics'})
CREATE (cs)-[:SUBTOPIC_OF]->(tech)
CREATE (cs)-[:SUBTOPIC_OF]->(sci)
CREATE (ai)-[:SUBTOPIC_OF]->(cs)
CREATE (ml)-[:SUBTOPIC_OF]->(ai)
CREATE (ml)-[:SUBTOPIC_OF]->(stats)
CREATE (stats)-[:SUBTOPIC_OF]->(math)
CREATE (math)-[:SUBTOPIC_OF]->(sci);

// Example 9: every route from a leaf to a root. In a DAG there is more than
// one, and that is the point.
MATCH path = (ml:Demo:Topic {name: 'Machine Learning'})-[:SUBTOPIC_OF*]->(root:Demo:Topic)
WHERE NOT (root)-[:SUBTOPIC_OF]->()
RETURN [n IN nodes(path) | n.name] AS route, length(path) AS hops
ORDER BY hops, route;

// Example 10: all ancestors, deduplicated - usually what you actually want.
MATCH (ml:Demo:Topic {name: 'Machine Learning'})-[:SUBTOPIC_OF*]->(ancestor:Demo:Topic)
RETURN collect(DISTINCT ancestor.name) AS all_ancestors;

// Example 11: DISTINCT matters. Without it, a node reachable by three routes
// is counted three times.
MATCH (ml:Demo:Topic {name: 'Machine Learning'})-[:SUBTOPIC_OF*]->(a:Demo:Topic {name: 'Science'})
RETURN count(*) AS paths_to_science, count(DISTINCT a) AS distinct_ancestors;

// ---------------------------------------------------------------------------
// Bill of materials - a hierarchy with quantities on the edges
// ---------------------------------------------------------------------------
// The same shape, but the relationship carries the multiplier, so rolling up
// a total means multiplying along each path rather than counting hops.

CREATE (bike:Demo:Part  {name: 'Bicycle', sku: 'BIKE-1'})
CREATE (wheel:Demo:Part {name: 'Wheel',   sku: 'WHL-1'})
CREATE (frame:Demo:Part {name: 'Frame',   sku: 'FRM-1'})
CREATE (spoke:Demo:Part {name: 'Spoke',   sku: 'SPK-1'})
CREATE (hub:Demo:Part   {name: 'Hub',     sku: 'HUB-1'})
CREATE (tyre:Demo:Part  {name: 'Tyre',    sku: 'TYR-1'})
CREATE (bolt:Demo:Part  {name: 'Bolt',    sku: 'BLT-1'})
CREATE (bike)-[:CONTAINS {quantity: 2}]->(wheel)
CREATE (bike)-[:CONTAINS {quantity: 1}]->(frame)
CREATE (wheel)-[:CONTAINS {quantity: 32}]->(spoke)
CREATE (wheel)-[:CONTAINS {quantity: 1}]->(hub)
CREATE (wheel)-[:CONTAINS {quantity: 1}]->(tyre)
CREATE (frame)-[:CONTAINS {quantity: 4}]->(bolt)
CREATE (hub)-[:CONTAINS {quantity: 6}]->(bolt);

// Example 12: the direct components of one part.
MATCH (:Demo:Part {sku: 'WHL-1'})-[c:CONTAINS]->(part:Demo:Part)
RETURN part.name AS component, c.quantity AS qty
ORDER BY component;

// Example 13: the full explosion - multiply the quantities along each path.
// reduce() walks the relationships of the path and accumulates the product.
MATCH path = (:Demo:Part {sku: 'BIKE-1'})-[:CONTAINS*]->(leaf:Demo:Part)
WHERE NOT (leaf)-[:CONTAINS]->()
RETURN leaf.name AS part,
       sum(reduce(total = 1, r IN relationships(path) | total * r.quantity)) AS total_needed
ORDER BY total_needed DESC, part;

// Example 14: where-used, the inverse question - which assemblies contain a
// given part? Same pattern, traversed the other way.
MATCH (assembly:Demo:Part)-[:CONTAINS*]->(:Demo:Part {sku: 'BLT-1'})
RETURN collect(DISTINCT assembly.name) AS assemblies_using_bolts;

// ---------------------------------------------------------------------------
// Cycles
// ---------------------------------------------------------------------------
// Cypher never revisits the same relationship within a single path, so an
// unbounded `*` terminates even on a cyclic graph. It can still be expensive.

CREATE (a:Demo:Node {name: 'A'})
CREATE (b:Demo:Node {name: 'B'})
CREATE (c:Demo:Node {name: 'C'})
CREATE (a)-[:LINKS_TO]->(b)
CREATE (b)-[:LINKS_TO]->(c)
CREATE (c)-[:LINKS_TO]->(a);

// Example 15: the traversal terminates - relationship uniqueness stops it.
MATCH path = (start:Demo:Node {name: 'A'})-[:LINKS_TO*]->(n:Demo:Node)
RETURN [x IN nodes(path) | x.name] AS route, length(path) AS hops
ORDER BY hops;

// Example 16: detecting a cycle - a node reachable from itself.
MATCH (n:Demo:Node)
WHERE EXISTS { (n)-[:LINKS_TO*1..10]->(n) }
RETURN collect(n.name) AS nodes_in_a_cycle;

// ---------------------------------------------------------------------------
// Making hierarchy queries fast
// ---------------------------------------------------------------------------

// Example 17: anchor on an indexed property, never on a bare label scan. The
// depth of the traversal matters far less than how you enter it.
CREATE INDEX demo_part_sku IF NOT EXISTS FOR (p:Demo) ON (p.sku);

PROFILE
MATCH (:Demo:Part {sku: 'BIKE-1'})-[:CONTAINS*]->(leaf:Demo:Part)
RETURN count(leaf) AS reachable_parts;

// Example 18: a shortcut relationship to the root, for a read-heavy hierarchy
// that changes rarely. It trades write cost and drift risk for one hop.
MATCH (e:Demo:Employee)-[:REPORTS_TO*]->(root:Demo:Employee)
WHERE NOT (root)-[:REPORTS_TO]->()
MERGE (e)-[:IN_ORG]->(root);

MATCH (e:Demo:Employee)-[:IN_ORG]->(root:Demo:Employee)
RETURN root.name AS org_root, count(e) AS employees;

// Example 19: caching depth as a property. Same trade - it must be
// recomputed whenever the hierarchy is edited.
MATCH (root:Demo:Employee) WHERE NOT (root)-[:REPORTS_TO]->()
MATCH path = (e:Demo:Employee)-[:REPORTS_TO*0..]->(root)
SET e.depth = length(path);

MATCH (e:Demo:Employee)
RETURN e.depth AS depth, collect(e.name) AS employees
ORDER BY depth;

// ---------------------------------------------------------------------------
// Verify
// ---------------------------------------------------------------------------
MATCH (n:Demo)
RETURN labels(n) AS labels, count(*) AS nodes
ORDER BY nodes DESC;

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
DROP INDEX demo_part_sku IF EXISTS;

MATCH (n:Demo) DETACH DELETE n;

MATCH (n:Demo) RETURN count(n) AS demo_nodes_remaining;
