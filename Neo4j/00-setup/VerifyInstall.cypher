// Verify the installation
//
//   docker exec -i neo4j-tutorial cypher-shell -u neo4j -p tutorialpass < VerifyInstall.cypher
//
// Every statement below should return rows without error. If the APOC or GDS
// checks fail, the plugins did not download - see the Troubleshooting section
// of README.md.

// 1. The database answers queries at all
RETURN 'Neo4j is reachable' AS status, 1 + 1 AS arithmetic;

// 2. Which Neo4j edition and version am I on?
CALL dbms.components()
YIELD name, versions, edition
RETURN name, versions[0] AS version, edition;

// 3. Which databases exist? `neo4j` is the default, `system` holds metadata.
SHOW DATABASES
YIELD name, currentStatus, default, home
RETURN name, currentStatus, default, home;

// 4. APOC is installed - this should return a non-zero count
SHOW PROCEDURES
YIELD name
WHERE name STARTS WITH 'apoc.'
RETURN count(*) AS apoc_procedures;

RETURN apoc.version() AS apoc_version;

// 5. GDS is installed (skip if you removed it from NEO4J_PLUGINS)
RETURN gds.version() AS gds_version;

// 6. Current settings worth knowing about
SHOW SETTINGS
YIELD name, value
WHERE name IN [
  'server.memory.heap.max_size',
  'server.memory.pagecache.size',
  'server.directories.import',
  'db.transaction.timeout'
]
RETURN name, value
ORDER BY name;

// 7. What does the graph currently hold? Zero rows here just means you have
//    not loaded SampleDataset.cypher yet.
MATCH (n)
RETURN labels(n) AS labels, count(*) AS nodes
ORDER BY nodes DESC;

// 8. Indexes and constraints currently defined
SHOW INDEXES YIELD name, type, entityType, labelsOrTypes, properties
RETURN name, type, entityType, labelsOrTypes, properties
ORDER BY name;

SHOW CONSTRAINTS YIELD name, type, labelsOrTypes, properties
RETURN name, type, labelsOrTypes, properties
ORDER BY name;
