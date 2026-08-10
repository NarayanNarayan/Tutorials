// APOC Essentials
// The parts of APOC you will actually reach for: path expansion, graph
// refactoring, metadata, virtual graphs, triggers, and utilities.
//
// Requires: APOC and 00-setup/SampleDataset.cypher
// Writes: creates and removes :Apoc* nodes.

// ---------------------------------------------------------------------------
// What is installed
// ---------------------------------------------------------------------------

// Example 1: Version and scale of the library
RETURN apoc.version() AS apoc_version;

SHOW PROCEDURES YIELD name
WHERE name STARTS WITH 'apoc.'
RETURN split(name, '.')[1] AS namespace, count(*) AS procedures
ORDER BY procedures DESC;

// APOC Core (bundled, what the tutorial container installs) covers everything
// below. APOC Extended adds ML, cloud storage, and more integrations, and must
// be installed separately.

// ---------------------------------------------------------------------------
// Path expansion - apoc.path.*
// ---------------------------------------------------------------------------
// More control than a variable-length pattern: per-level limits, node
// uniqueness modes, label-based termination, and relationship filters.

// Example 2: expandConfig - the general-purpose expander
MATCH (start:Person {name: 'Keanu Reeves'})
CALL apoc.path.expandConfig(start, {
  relationshipFilter: 'ACTED_IN>|<ACTED_IN',
  labelFilter: '+Person|+Movie',
  minLevel: 1,
  maxLevel: 4,
  uniqueness: 'NODE_GLOBAL',
  limit: 20
}) YIELD path
RETURN [n IN nodes(path) | coalesce(n.name, n.title)] AS route, length(path) AS hops
ORDER BY hops, route
LIMIT 10;

// Example 3: relationshipFilter syntax
//   'ACTED_IN'          either direction
//   'ACTED_IN>'         outgoing only
//   '<ACTED_IN'         incoming only
//   'ACTED_IN>|DIRECTED>'   several types
//   '>'                 any type, outgoing
MATCH (m:Movie {title: 'The Matrix'})
CALL apoc.path.expandConfig(m, {relationshipFilter: '<ACTED_IN', maxLevel: 1})
YIELD path
RETURN [n IN nodes(path) | coalesce(n.name, n.title)] AS route;

// Example 4: labelFilter syntax
//   '+Label'   whitelist - only these labels may be traversed
//   '-Label'   blacklist - never traverse these
//   '>Label'   end node must have this label (still traverses through others)
//   '/Label'   terminate the branch here, and this node ends the path
MATCH (p:Person {name: 'Keanu Reeves'})
CALL apoc.path.expandConfig(p, {
  relationshipFilter: 'ACTED_IN>|IN_GENRE>',
  labelFilter: '/Genre',
  maxLevel: 3
}) YIELD path
RETURN [n IN nodes(path) | coalesce(n.name, n.title)] AS route
ORDER BY route
LIMIT 10;

// Example 5: uniqueness modes
//   NODE_GLOBAL       each node visited at most once across the whole result
//   NODE_PATH         each node at most once per path (simple paths)
//   RELATIONSHIP_PATH default Cypher semantics
//   NONE              no restriction - only safe with a maxLevel
MATCH (a:User {name: 'alice'})
CALL apoc.path.expandConfig(a, {
  relationshipFilter: 'FOLLOWS>',
  maxLevel: 4,
  uniqueness: 'NODE_GLOBAL'
}) YIELD path
RETURN [n IN nodes(path) | n.name] AS route, length(path) AS hops
ORDER BY hops, route;

// Example 6: subgraphNodes - everything reachable, deduplicated, without a
// path per route. Much cheaper than expandConfig when you only want the set.
MATCH (m:Movie {title: 'The Matrix'})
CALL apoc.path.subgraphNodes(m, {
  relationshipFilter: '<ACTED_IN|ACTED_IN>',
  maxLevel: 2
}) YIELD node
RETURN labels(node) AS labels, coalesce(node.name, node.title) AS name
ORDER BY name;

// Example 7: subgraphAll - the nodes AND the relationships between them,
// which is what you want to render a neighbourhood
MATCH (m:Movie {title: 'The Matrix'})
CALL apoc.path.subgraphAll(m, {maxLevel: 1})
YIELD nodes, relationships
RETURN size(nodes) AS node_count, size(relationships) AS rel_count,
       [n IN nodes | coalesce(n.name, n.title)] AS names;

// Example 8: spanningTree - one shortest path per reachable node
MATCH (a:User {name: 'alice'})
CALL apoc.path.spanningTree(a, {relationshipFilter: 'FOLLOWS>', maxLevel: 4})
YIELD path
RETURN [n IN nodes(path) | n.name] AS route, length(path) AS hops
ORDER BY hops, route;

// ---------------------------------------------------------------------------
// Refactoring - apoc.refactor.*
// ---------------------------------------------------------------------------
// Structural changes that plain Cypher cannot express: merging nodes while
// preserving relationships, changing relationship types, inverting direction.

// Example 9: Set up a scratch graph with duplicates
CREATE (a:ApocPerson {name: 'Jane Smith', email: 'jane@example.com', source: 'crm'}),
       (b:ApocPerson {name: 'Jane Smith', phone: '555-0100', source: 'billing'}),
       (c:ApocCompany {name: 'Acme'}),
       (d:ApocProject {name: 'Apollo'}),
       (a)-[:WORKS_AT]->(c),
       (b)-[:LEADS]->(d);

MATCH (p:ApocPerson) RETURN p.name, properties(p) AS props, COUNT { (p)--() } AS degree;

// Example 10: mergeNodes - combine duplicates, relinking all relationships
// onto the survivor
MATCH (p:ApocPerson {name: 'Jane Smith'})
WITH collect(p) AS dupes
CALL apoc.refactor.mergeNodes(dupes, {
  properties: 'combine',       // 'discard', 'overwrite', or 'combine' into lists
  mergeRels: true
}) YIELD node
RETURN node.name, properties(node) AS merged_props, COUNT { (node)--() } AS degree;

// Example 11: setType - change a relationship's type, which is otherwise
// impossible without delete-and-recreate
MATCH (p:ApocPerson)-[r:LEADS]->(proj:ApocProject)
CALL apoc.refactor.setType(r, 'MANAGES') YIELD output
RETURN type(output) AS new_type;

// Example 12: invert - reverse a relationship's direction
MATCH (p:ApocPerson)-[r:WORKS_AT]->(c:ApocCompany)
CALL apoc.refactor.invert(r) YIELD output
RETURN startNode(output).name AS now_start, endNode(output).name AS now_end;

// Example 13: from / to - move an endpoint to a different node.
// After the invert above, WORKS_AT runs Company -> Person, so `from` changes
// which company it starts at.
CREATE (:ApocCompany {name: 'Globex'});

MATCH (:ApocCompany {name: 'Acme'})-[r:WORKS_AT]->(:ApocPerson)
MATCH (globex:ApocCompany {name: 'Globex'})
CALL apoc.refactor.from(r, globex) YIELD output
RETURN startNode(output).name AS start, endNode(output).name AS end;

// Example 14: extractNode - turn a relationship into a node, the standard
// move when a relationship starts needing its own relationships
MATCH (p:ApocPerson)-[r:MANAGES]->(proj:ApocProject)
CALL apoc.refactor.extractNode([r], ['ApocRole'], 'ASSIGNED_TO', 'HELD_BY')
YIELD input, output
RETURN labels(output) AS new_node_labels;

MATCH path = (:ApocPerson)-[]->(:ApocRole)-[]->(:ApocProject)
RETURN [n IN nodes(path) | coalesce(n.name, labels(n)[0])] AS chain,
       [r IN relationships(path) | type(r)] AS types;

// Example 15: collapseNode - the inverse, turning an intermediate node back
// into a relationship
MATCH (role:ApocRole)
CALL apoc.refactor.collapseNode([role], 'MANAGES') YIELD output
RETURN type(output) AS collapsed_to;

// Example 16: rename operations - bulk label, type, and property renames
CALL apoc.refactor.rename.label('ApocCompany', 'ApocOrganisation')
YIELD total RETURN total AS nodes_relabelled;

CALL apoc.refactor.rename.type('MANAGES', 'RESPONSIBLE_FOR')
YIELD total RETURN total AS relationships_retyped;

CALL apoc.refactor.rename.nodeProperty('source', 'origin')
YIELD total RETURN total AS properties_renamed;

// ---------------------------------------------------------------------------
// Metadata - apoc.meta.*
// ---------------------------------------------------------------------------

// Example 17: A complete inferred schema
CALL apoc.meta.schema() YIELD value
UNWIND keys(value) AS label
RETURN label, value[label].type AS type, value[label].count AS count
ORDER BY count DESC;

// Example 18: The graph's meta-model as an actual graph you can visualize
CALL apoc.meta.graph();

// Example 19: Statistics
CALL apoc.meta.stats()
YIELD labelCount, relTypeCount, propertyKeyCount, nodeCount, relCount, labels, relTypes
RETURN labelCount, relTypeCount, propertyKeyCount, nodeCount, relCount;

// Example 20: Type of a value at runtime
RETURN apoc.meta.cypher.type(1)        AS integer,
       apoc.meta.cypher.type('x')      AS string,
       apoc.meta.cypher.type([1, 2])   AS list,
       apoc.meta.cypher.type(date())   AS date,
       apoc.meta.cypher.isType(1, 'INTEGER') AS type_check;

// ---------------------------------------------------------------------------
// Virtual nodes and relationships
// ---------------------------------------------------------------------------
// Nodes and relationships that exist only in the result, never in the store.
// Perfect for returning an aggregated or derived view to a visualization tool.

// Example 21: Aggregate the graph into a virtual summary graph
MATCH (p:Person)-[:ACTED_IN]->(m:Movie)-[:IN_GENRE]->(g:Genre)
WITH g, count(DISTINCT p) AS actors, collect(DISTINCT p)[0..3] AS sample
CALL apoc.create.vNode(['GenreSummary'], {name: g.name, actorCount: actors})
YIELD node AS summary
RETURN summary;

// Example 22: A virtual relationship between real nodes
MATCH (a:Person {name: 'Keanu Reeves'})-[:ACTED_IN]->(m:Movie)<-[:ACTED_IN]-(b:Person)
WITH a, b, count(m) AS shared
CALL apoc.create.vRelationship(a, 'CO_STARRED', {films: shared}, b)
YIELD rel
RETURN a.name, type(rel), rel.films, b.name
ORDER BY rel.films DESC;

// ---------------------------------------------------------------------------
// Triggers (Enterprise)
// ---------------------------------------------------------------------------
// apoc.trigger.* runs Cypher in response to transactions. Enterprise only, and
// must be enabled with apoc.trigger.enabled=true.
//
//   CALL apoc.trigger.install('neo4j', 'timestamp',
//     'UNWIND $createdNodes AS n SET n.createdAt = datetime()',
//     {phase: 'before'});
//
//   CALL apoc.trigger.show('neo4j') YIELD name, query, selector, paused;
//   CALL apoc.trigger.stop('neo4j', 'timestamp');
//   CALL apoc.trigger.drop('neo4j', 'timestamp');
//
// Available variables: $createdNodes, $deletedNodes, $createdRelationships,
// $deletedRelationships, $assignedLabels, $removedLabels,
// $assignedNodeProperties, $removedNodeProperties, $transactionId.
//
// Phases: 'before', 'after', 'rollback', 'afterAsync'.

// ---------------------------------------------------------------------------
// Utilities
// ---------------------------------------------------------------------------

// Example 23: Validation - abort a query with a clear message
MATCH (m:Movie {title: 'The Matrix'})
CALL apoc.util.validate(m.released > 2030, 'Release year %d is in the future', [m.released])
RETURN m.title, m.released;

// Example 24: Deterministic hashing, for surrogate keys
RETURN apoc.util.md5(['The Matrix', 1999])   AS md5,
       apoc.util.sha256(['The Matrix'])      AS sha256;

// Example 25: Sleep, for testing timeouts and retries
//   CALL apoc.util.sleep(1000);

// Example 26: Node and relationship helpers
MATCH (m:Movie {title: 'The Matrix'})
RETURN apoc.node.degree(m)                       AS total_degree,
       apoc.node.degree(m, '<ACTED_IN')          AS cast_size,
       apoc.node.labels(m)                       AS labels,
       apoc.node.relationship.exists(m, 'IN_GENRE>') AS has_genre;

// Example 27: Conditional execution
MATCH (m:Movie {title: 'The Matrix'})
CALL apoc.do.when(
  m.revenue > m.budget,
  'RETURN "profitable" AS verdict',
  'RETURN "loss" AS verdict',
  {m: m}
) YIELD value
RETURN m.title, value.verdict;

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
MATCH (n) WHERE n:ApocPerson OR n:ApocCompany OR n:ApocOrganisation
             OR n:ApocProject OR n:ApocRole
DETACH DELETE n;

MATCH (n:ApocPerson) RETURN count(n) AS remaining;
