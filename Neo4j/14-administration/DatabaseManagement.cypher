// Database Management
// Databases, aliases, and the system database.
//
// Run against the SYSTEM database:
//   docker exec -i neo4j-tutorial cypher-shell -u neo4j -p tutorialpass -d system < DatabaseManagement.cypher
//
// EDITION NOTE: Community Edition supports exactly one user database (named
// `neo4j` by default) plus `system`. CREATE DATABASE, aliases, and composite
// databases are ENTERPRISE features. Statements for them are commented out so
// this file runs clean on the tutorial container.

// ---------------------------------------------------------------------------
// The system database
// ---------------------------------------------------------------------------
// Every DBMS has two kinds of database:
//   system    metadata: databases, users, roles, privileges. Not for your data.
//   user      where the graph lives. `neo4j` is the default.
//
// Administration commands must run against `system`. In cypher-shell:
//   :use system
// or start the shell with -d system.

// Example 1: Which databases exist
SHOW DATABASES
YIELD name, type, aliases, currentStatus, requestedStatus, default, home, address
RETURN name, type, currentStatus, default, home, address;

// Example 2: Just the default and home databases
SHOW DEFAULT DATABASE YIELD name, currentStatus RETURN name, currentStatus;

SHOW HOME DATABASE YIELD name, currentStatus RETURN name, currentStatus;

// Example 3: Detail for one database
SHOW DATABASE neo4j
YIELD name, currentStatus, requestedStatus, statusMessage, store, lastCommittedTxn
RETURN name, currentStatus, requestedStatus, statusMessage, store, lastCommittedTxn;

// ---------------------------------------------------------------------------
// Creating databases (ENTERPRISE)
// ---------------------------------------------------------------------------
//   CREATE DATABASE analytics;
//   CREATE DATABASE analytics IF NOT EXISTS;
//   CREATE OR REPLACE DATABASE analytics;
//
// With options:
//   CREATE DATABASE staging
//   OPTIONS {existingData: 'use', existingDataSeedInstance: 'instance-1'};
//
// Multiple databases give you real isolation: separate stores, separate
// transaction logs, separate privileges. Use them for multi-tenancy, or to
// keep an analytics copy away from the transactional workload.

// ---------------------------------------------------------------------------
// Lifecycle (ENTERPRISE)
// ---------------------------------------------------------------------------
//   STOP DATABASE analytics;      // offline, data retained, no connections
//   START DATABASE analytics;     // back online
//   DROP DATABASE analytics;      // delete it and its store
//   DROP DATABASE analytics IF EXISTS;
//   DROP DATABASE analytics DUMP DATA;         // dump before dropping
//   DROP DATABASE analytics DESTROY DATA;      // explicit, irreversible
//
// A stopped database keeps its files and can be restarted; a dropped one is
// gone.

// ---------------------------------------------------------------------------
// Switching databases
// ---------------------------------------------------------------------------

// Example 4: In cypher-shell or Browser, `:use <name>` switches the session.
// In a driver, pass the database in the session config:
//
//   driver.session(database='analytics')          # Python
//   driver.session({database: 'analytics'})       // JavaScript
//
// In Cypher itself, USE targets one query at a time (Enterprise / composite):
//   USE neo4j MATCH (n) RETURN count(n);

// Example 5: The default database for new sessions
//   ALTER DATABASE neo4j SET ACCESS READ ONLY;
//   ALTER DATABASE neo4j SET ACCESS READ WRITE;
//
// And per user:
//   ALTER USER analyst SET HOME DATABASE analytics;

// ---------------------------------------------------------------------------
// Aliases (ENTERPRISE)
// ---------------------------------------------------------------------------
// An alias is a name that points at a database, so applications can keep a
// stable connection string while the underlying database is swapped.
//
//   CREATE ALIAS current FOR DATABASE analytics_v2;
//   ALTER ALIAS current SET DATABASE TARGET analytics_v3;   // atomic cutover
//   DROP ALIAS current FOR DATABASE;
//
//   SHOW ALIASES FOR DATABASE YIELD name, database, location;
//
// A remote alias points at a database on another DBMS:
//   CREATE ALIAS remote_analytics FOR DATABASE analytics
//   AT 'neo4j+s://other-host:7687'
//   USER neo4j PASSWORD 'secret';

// ---------------------------------------------------------------------------
// Composite databases (ENTERPRISE)
// ---------------------------------------------------------------------------
// A composite database federates several databases so one query can span them.
//
//   CREATE COMPOSITE DATABASE federation;
//   CREATE ALIAS federation.sales FOR DATABASE sales;
//   CREATE ALIAS federation.support FOR DATABASE support;
//
//   USE federation
//   CALL {
//     USE federation.sales
//     MATCH (c:Customer) RETURN c.id AS id, c.name AS name
//   }
//   CALL {
//     USE federation.support
//     MATCH (t:Ticket) RETURN t.customerId AS id, count(t) AS tickets
//   }
//   RETURN id, name, tickets;

// ---------------------------------------------------------------------------
// Store information
// ---------------------------------------------------------------------------

// Example 6: Size and transaction state
SHOW DATABASES
YIELD name, currentStatus, store, lastCommittedTxn, replicationLag
RETURN name, currentStatus, store, lastCommittedTxn;

// Example 7: In Neo4j Browser, `:sysinfo` gives store sizes, page cache hit
// ratio, and transaction counts in one panel. From the shell, the settings
// tell you where things live:
SHOW SETTINGS YIELD name, value
WHERE name STARTS WITH 'server.directories'
RETURN name, value ORDER BY name;

// ---------------------------------------------------------------------------
// Runtime configuration
// ---------------------------------------------------------------------------

// Example 8: Which settings can be changed without a restart
SHOW SETTINGS
YIELD name, value, isDynamic, description
WHERE isDynamic
RETURN name, value
ORDER BY name
LIMIT 20;

// Example 9: Change one at runtime
//   CALL dbms.setConfigValue('db.logs.query.threshold', '500ms');
//
// This is not persisted - it reverts on restart. Put permanent changes in
// docker-compose.yml as NEO4J_* environment variables.

// ---------------------------------------------------------------------------
// Working with a single database (Community)
// ---------------------------------------------------------------------------
// Without multiple databases, isolate tenants or environments with:
//
//   - a label prefix per tenant (:AcmeCustomer, :GlobexCustomer) - simple but
//     leaky; a forgotten label filter crosses the boundary
//   - a tenant property plus a composite index on (tenantId, businessKey)
//   - a separate Neo4j container per tenant, which the Docker setup makes easy:
//     copy docker-compose.yml, change the container name, ports, and volumes

// Example 10: The tenant-property pattern, sketched
//   CREATE CONSTRAINT customer_key IF NOT EXISTS
//   FOR (c:Customer) REQUIRE (c.tenantId, c.customerId) IS UNIQUE;
//
//   MATCH (c:Customer {tenantId: $tenant})     // every query carries it
//   RETURN c;
//
// The weakness is that nothing enforces the filter. In Enterprise, a separate
// database per tenant does, and so does row-level security via privileges -
// see Privileges.cypher.

// ---------------------------------------------------------------------------
// Checking what you can do
// ---------------------------------------------------------------------------

// Example 11: Current user and roles
CALL dbms.showCurrentUser() YIELD username, roles RETURN username, roles;

// Example 12: Edition, which determines most of the above
CALL dbms.components() YIELD name, versions, edition
RETURN name, versions[0] AS version, edition;
