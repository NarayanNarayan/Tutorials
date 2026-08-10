// Built-In Procedures
// The db.*, dbms.*, and SHOW commands that let you inspect and operate a
// Neo4j instance from Cypher.
//
// Requires: 00-setup/SampleDataset.cypher
// Read-only.

// ---------------------------------------------------------------------------
// Discovery
// ---------------------------------------------------------------------------

// Example 1: Every procedure available, grouped by namespace
SHOW PROCEDURES
YIELD name, description, mode
RETURN split(name, '.')[0] AS namespace, count(*) AS procedures
ORDER BY procedures DESC;

// Example 2: Every function
SHOW FUNCTIONS
YIELD name, category, isBuiltIn
RETURN isBuiltIn, count(*) AS functions;

// Example 3: Find one by name, with its full signature
SHOW PROCEDURES
YIELD name, signature, description, mode
WHERE name STARTS WITH 'db.index.fulltext'
RETURN name, signature, mode;

// Example 4: Procedure modes - READ, WRITE, SCHEMA, DBMS. The mode determines
// which privileges a caller needs and whether it can run on a read replica.
SHOW PROCEDURES
YIELD name, mode
WHERE name STARTS WITH 'db.'
RETURN mode, count(*) AS procedures, collect(name)[0..4] AS examples
ORDER BY procedures DESC;

// ---------------------------------------------------------------------------
// Schema inspection
// ---------------------------------------------------------------------------

// Example 5: Labels, relationship types, property keys
CALL db.labels() YIELD label RETURN label ORDER BY label;

CALL db.relationshipTypes() YIELD relationshipType
RETURN relationshipType ORDER BY relationshipType;

CALL db.propertyKeys() YIELD propertyKey RETURN propertyKey ORDER BY propertyKey;

// Example 6: The visual schema - which labels connect to which, by what type.
// This is sampled metadata, not a declared schema.
CALL db.schema.visualization();

// Example 7: Node type properties - the observed property types per label
CALL db.schema.nodeTypeProperties()
YIELD nodeType, nodeLabels, propertyName, propertyTypes, mandatory
RETURN nodeLabels, propertyName, propertyTypes, mandatory
ORDER BY nodeLabels[0], propertyName;

// Example 8: The same for relationships
CALL db.schema.relTypeProperties()
YIELD relType, propertyName, propertyTypes, mandatory
RETURN relType, propertyName, propertyTypes, mandatory
ORDER BY relType, propertyName;

// These are extremely useful on an unfamiliar database - they tell you what
// the data actually looks like rather than what someone documented.

// ---------------------------------------------------------------------------
// Indexes and constraints
// ---------------------------------------------------------------------------

// Example 9: SHOW commands replaced the old db.indexes()/db.constraints()
SHOW INDEXES
YIELD name, type, entityType, labelsOrTypes, properties, state, populationPercent
RETURN name, type, entityType, labelsOrTypes, properties, state
ORDER BY type, name;

SHOW CONSTRAINTS
YIELD name, type, entityType, labelsOrTypes, properties, ownedIndex
RETURN name, type, labelsOrTypes, properties, ownedIndex
ORDER BY name;

// Example 10: Wait for index population, and resample statistics
CALL db.awaitIndexes(60);

CALL db.resampleOutdatedIndexes();

// Example 11: Full-text analyzers
CALL db.index.fulltext.listAvailableAnalyzers()
YIELD analyzer, description
RETURN analyzer, description
ORDER BY analyzer
LIMIT 10;

// ---------------------------------------------------------------------------
// Server and database information
// ---------------------------------------------------------------------------

// Example 12: Version and edition
CALL dbms.components()
YIELD name, versions, edition
RETURN name, versions[0] AS version, edition;

// Example 13: Databases
SHOW DATABASES
YIELD name, type, currentStatus, default, home, address
RETURN name, type, currentStatus, default, home, address;

// Example 14: Settings. There are hundreds; filter.
SHOW SETTINGS
YIELD name, value, isDynamic, description
WHERE name STARTS WITH 'server.memory' OR name STARTS WITH 'db.transaction'
RETURN name, value, isDynamic
ORDER BY name;

// isDynamic tells you whether the setting can be changed at runtime with
// `CALL dbms.setConfigValue(name, value)` or needs a restart.

// Example 15: Which user am I, and what can I do?
CALL dbms.showCurrentUser()
YIELD username, roles
RETURN username, roles;

// Example 16: Cluster topology. dbms.cluster.overview() is an Enterprise
// clustering procedure and is absent on the Community container - check first
// rather than assuming:
SHOW PROCEDURES YIELD name
WHERE name STARTS WITH 'dbms.cluster'
RETURN collect(name) AS clustering_procedures_available;

// On Enterprise:
//   CALL dbms.cluster.overview() YIELD id, addresses, databases
//   RETURN id, addresses, databases;

// ---------------------------------------------------------------------------
// Transactions and queries
// ---------------------------------------------------------------------------

// Example 17: What is running
SHOW TRANSACTIONS
YIELD transactionId, username, currentQuery, elapsedTime, status
RETURN transactionId, username, currentQuery, elapsedTime, status;

// Example 18: Terminate one
//   TERMINATE TRANSACTION 'neo4j-transaction-42';

// Example 19: Clear the query plan cache
CALL db.clearQueryCaches() YIELD value RETURN value;

// ---------------------------------------------------------------------------
// Statistics and counts
// ---------------------------------------------------------------------------

// Example 20: Store statistics the planner uses. These are the counts behind
// every cardinality estimate.
CALL db.stats.retrieve('GRAPH COUNTS')
YIELD section, data
RETURN section, data;

// Example 21: A readable summary of the graph
MATCH (n)
RETURN labels(n) AS labels, count(*) AS nodes
ORDER BY nodes DESC;

MATCH ()-[r]->()
RETURN type(r) AS relationship, count(*) AS count
ORDER BY count DESC;

// Example 22: Degree distribution - the shape of the graph, and where the
// supernodes are
MATCH (n)
WITH COUNT { (n)--() } AS degree
RETURN degree, count(*) AS nodes
ORDER BY degree DESC
LIMIT 15;

// ---------------------------------------------------------------------------
// Ping and diagnostics
// ---------------------------------------------------------------------------

// Example 23: A cheap liveness check for a health probe
CALL db.ping() YIELD success RETURN success;

// Example 24: Query the log settings so you know where to look
SHOW SETTINGS YIELD name, value
WHERE name STARTS WITH 'server.logs' OR name STARTS WITH 'db.logs'
RETURN name, value ORDER BY name;

// Logs live in /logs inside the container:
//   docker exec neo4j-tutorial tail -f /logs/neo4j.log
//   docker exec neo4j-tutorial tail -f /logs/debug.log
//   docker exec neo4j-tutorial tail -f /logs/query.log

// ---------------------------------------------------------------------------
// Deprecated procedures you will still see
// ---------------------------------------------------------------------------
//   db.indexes()            -> SHOW INDEXES
//   db.constraints()        -> SHOW CONSTRAINTS
//   dbms.procedures()       -> SHOW PROCEDURES
//   dbms.functions()        -> SHOW FUNCTIONS
//   dbms.listTransactions() -> SHOW TRANSACTIONS
//   dbms.killTransaction()  -> TERMINATE TRANSACTION
//   dbms.listQueries()      -> SHOW TRANSACTIONS
//   db.createIndex()        -> CREATE INDEX
//   id(n)                   -> elementId(n)
//
// All the left-hand forms were removed in Neo4j 5. If a tutorial you find
// online uses them, it predates Neo4j 5 and its other advice may be stale too.

// ---------------------------------------------------------------------------
// Calling procedures
// ---------------------------------------------------------------------------

// Example 25: YIELD names the output columns; without it, all columns come
// back and the CALL must be the last clause.
CALL db.labels();

CALL db.labels() YIELD label RETURN label ORDER BY label;

// Example 26: Filter and join procedure output like any other rows
CALL db.labels() YIELD label
WHERE label STARTS WITH 'M'
RETURN label;

// Example 27: A procedure inside a larger query
CALL db.labels() YIELD label
CALL apoc.cypher.run('MATCH (n:`' + label + '`) RETURN count(n) AS c', {})
YIELD value
RETURN label, value.c AS nodes
ORDER BY nodes DESC;

// Example 28: Procedures that take arguments
CALL db.awaitIndex('movie_title', 30);

// Example 29: A procedure with no output columns is called bare
CALL db.clearQueryCaches();
