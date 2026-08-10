// Constraints
// Uniqueness, existence, key, and type constraints. The database-enforced
// half of a schema.
//
// Writes: creates and drops constraints, and creates/removes :Demo nodes.
//
// EDITION NOTE: Community Edition supports UNIQUENESS constraints only.
// Existence, key, and property-type constraints are Enterprise features; the
// statements for them below are commented out so this file runs clean on the
// tutorial's Community container.

// ---------------------------------------------------------------------------
// What exists now
// ---------------------------------------------------------------------------

// Example 1: List current constraints
SHOW CONSTRAINTS
YIELD name, type, entityType, labelsOrTypes, properties, ownedIndex
RETURN name, type, entityType, labelsOrTypes, properties, ownedIndex
ORDER BY name;

// ---------------------------------------------------------------------------
// Uniqueness constraints (all editions)
// ---------------------------------------------------------------------------

// Example 2: Create one. It builds a backing range index automatically, so a
// uniqueness constraint gives you both correctness and lookup speed.
CREATE CONSTRAINT demo_widget_sku IF NOT EXISTS
FOR (w:DemoWidget) REQUIRE w.sku IS UNIQUE;

CALL db.awaitIndexes(60);

// Example 3: Confirm the owned index
SHOW CONSTRAINTS YIELD name, type, ownedIndex
WHERE name = 'demo_widget_sku'
RETURN name, type, ownedIndex;

SHOW INDEXES YIELD name, type, owningConstraint
WHERE owningConstraint = 'demo_widget_sku'
RETURN name, type, owningConstraint;

// Example 4: It is enforced
CREATE (:DemoWidget {sku: 'W-001', name: 'First'});

// This now fails - uncomment to see the ConstraintValidationFailed error:
// CREATE (:DemoWidget {sku: 'W-001', name: 'Duplicate'});

// Example 5: A MERGE on the constrained property is now both indexed and safe
// under concurrency
MERGE (w:DemoWidget {sku: 'W-002'})
  ON CREATE SET w.name = 'Second'
RETURN w.sku, w.name;

MERGE (w:DemoWidget {sku: 'W-002'})
  ON CREATE SET w.name = 'Should not fire'
  ON MATCH  SET w.seen = coalesce(w.seen, 0) + 1
RETURN w.sku, w.name, w.seen;

// Example 6: Uniqueness allows NULL. A node missing the property entirely does
// not violate the constraint - and any number of such nodes may exist.
CREATE (:DemoWidget {name: 'No SKU at all'});
CREATE (:DemoWidget {name: 'Also no SKU'});

MATCH (w:DemoWidget) RETURN w.sku, w.name ORDER BY w.name;

// To require the property as well, you need a node key or existence
// constraint - both Enterprise.

// Example 7: Composite uniqueness - the COMBINATION must be unique, while
// each property individually may repeat
CREATE CONSTRAINT demo_variant_unique IF NOT EXISTS
FOR (v:DemoVariant) REQUIRE (v.sku, v.size) IS UNIQUE;

CALL db.awaitIndexes(60);

CREATE (:DemoVariant {sku: 'W-001', size: 'S'});
CREATE (:DemoVariant {sku: 'W-001', size: 'M'});   // fine - size differs
CREATE (:DemoVariant {sku: 'W-002', size: 'S'});   // fine - sku differs

// This fails - the pair already exists:
// CREATE (:DemoVariant {sku: 'W-001', size: 'S'});

MATCH (v:DemoVariant) RETURN v.sku, v.size ORDER BY v.sku, v.size;

// Example 8: Relationship uniqueness constraints (Neo4j 5.7+)
CREATE CONSTRAINT demo_order_ref IF NOT EXISTS
FOR ()-[r:DEMO_SUPPLIES]-() REQUIRE r.reference IS UNIQUE;

CALL db.awaitIndexes(60);

MATCH (a:DemoWidget {sku: 'W-001'}), (b:DemoWidget {sku: 'W-002'})
CREATE (a)-[:DEMO_SUPPLIES {reference: 'REF-1'}]->(b);

// This fails - the reference is taken:
// MATCH (a:DemoWidget {sku: 'W-001'}), (b:DemoWidget {sku: 'W-002'})
// CREATE (a)-[:DEMO_SUPPLIES {reference: 'REF-1'}]->(b);

// ---------------------------------------------------------------------------
// Existence constraints (ENTERPRISE)
// ---------------------------------------------------------------------------
// Requires the property to be present. Does not create an index.
//
//   CREATE CONSTRAINT movie_title_exists IF NOT EXISTS
//   FOR (m:Movie) REQUIRE m.title IS NOT NULL;
//
//   CREATE CONSTRAINT acted_role_exists IF NOT EXISTS
//   FOR ()-[r:ACTED_IN]-() REQUIRE r.roles IS NOT NULL;
//
// With that in place:
//   CREATE (:Movie {released: 2024});     // fails - title missing
//   MATCH (m:Movie) SET m.title = null;   // fails - would remove it
//
// On Community, audit instead:
MATCH (m:Movie) WHERE m.title IS NULL RETURN count(m) AS movies_missing_title;

// ---------------------------------------------------------------------------
// Node key constraints (ENTERPRISE)
// ---------------------------------------------------------------------------
// Uniqueness AND existence together - the closest thing to a SQL primary key.
//
//   CREATE CONSTRAINT movie_key IF NOT EXISTS
//   FOR (m:Movie) REQUIRE (m.title, m.released) IS NODE KEY;
//
// Enforces: both properties present, and the combination unique.
// Creates a backing index like a uniqueness constraint does.
//
// The relationship equivalent (5.7+):
//   CREATE CONSTRAINT rated_key IF NOT EXISTS
//   FOR ()-[r:RATED]-() REQUIRE (r.stars, r.at) IS RELATIONSHIP KEY;

// ---------------------------------------------------------------------------
// Property type constraints (ENTERPRISE, Neo4j 5.9+)
// ---------------------------------------------------------------------------
//   CREATE CONSTRAINT movie_released_type IF NOT EXISTS
//   FOR (m:Movie) REQUIRE m.released IS :: INTEGER;
//
//   CREATE CONSTRAINT movie_title_type IF NOT EXISTS
//   FOR (m:Movie) REQUIRE m.title IS :: STRING;
//
//   CREATE CONSTRAINT roles_type IF NOT EXISTS
//   FOR ()-[r:ACTED_IN]-() REQUIRE r.roles IS :: LIST<STRING NOT NULL>;
//
// The type predicate itself works in every edition, so you can audit:
MATCH (m:Movie)
WHERE NOT m.released IS :: INTEGER
RETURN m.title, m.released, valueType(m.released) AS actual_type;

MATCH (m:Movie)
RETURN valueType(m.released) AS released_type, count(*) AS nodes
ORDER BY nodes DESC;

// ---------------------------------------------------------------------------
// Creating constraints on existing data
// ---------------------------------------------------------------------------

// Example 9: A constraint fails to create if the current data violates it.
// Find the violations first.
CREATE (:DemoDupe {code: 'X'});
CREATE (:DemoDupe {code: 'X'});
CREATE (:DemoDupe {code: 'Y'});

MATCH (d:DemoDupe)
WITH d.code AS code, count(*) AS n, collect(d) AS nodes
WHERE n > 1
RETURN code, n, [x IN nodes | elementId(x)] AS element_ids;

// This fails while the duplicate exists:
// CREATE CONSTRAINT demo_dupe_code FOR (d:DemoDupe) REQUIRE d.code IS UNIQUE;

// Example 10: Resolve the duplicates, then create the constraint
MATCH (d:DemoDupe)
WITH d.code AS code, collect(d) AS nodes
WHERE size(nodes) > 1
FOREACH (extra IN nodes[1..] | DETACH DELETE extra);

CREATE CONSTRAINT demo_dupe_code IF NOT EXISTS
FOR (d:DemoDupe) REQUIRE d.code IS UNIQUE;

CALL db.awaitIndexes(60);

MATCH (d:DemoDupe) RETURN d.code ORDER BY d.code;

// For real merges you would relink the duplicates' relationships onto the
// survivor first - apoc.refactor.mergeNodes does exactly that. See
// 16-data-modeling/Refactoring.cypher.

// ---------------------------------------------------------------------------
// Constraints and performance
// ---------------------------------------------------------------------------
// - A uniqueness or key constraint creates a backing index, so it makes reads
//   on that property faster as well as safer
// - Existence and type constraints have no index; they cost a check per write
// - Every constraint adds work to writes. Create the ones you need, not one
//   per property.
// - During a bulk load, constraints slow inserts but prevent the duplicate
//   mess that is far more expensive to clean up later. Create them first.

// Example 11: Compare - MERGE with and without the backing index
EXPLAIN MERGE (w:DemoWidget {sku: 'W-999'});        // NodeUniqueIndexSeek
EXPLAIN MERGE (d:DemoUnconstrained {code: 'Z'});    // NodeByLabelScan

// ---------------------------------------------------------------------------
// Naming and lifecycle
// ---------------------------------------------------------------------------

// Example 12: Always name them; IF NOT EXISTS makes scripts rerunnable
SHOW CONSTRAINTS YIELD name, type, labelsOrTypes, properties
RETURN name, type, labelsOrTypes, properties
ORDER BY name;

// Example 13: Drop by name
DROP CONSTRAINT demo_dupe_code IF EXISTS;

// Example 14: APOC can generate the full schema as statements - useful for
// capturing an existing database's schema into a migration file
CALL apoc.schema.nodes()
YIELD label, properties, type, name
RETURN label, properties, type, name
ORDER BY label;

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
DROP CONSTRAINT demo_widget_sku IF EXISTS;
DROP CONSTRAINT demo_variant_unique IF EXISTS;
DROP CONSTRAINT demo_order_ref IF EXISTS;
DROP CONSTRAINT demo_dupe_code IF EXISTS;

MATCH (n) WHERE n:DemoWidget OR n:DemoVariant OR n:DemoDupe OR n:DemoUnconstrained
DETACH DELETE n;

SHOW CONSTRAINTS YIELD name RETURN collect(name) AS remaining_constraints;
