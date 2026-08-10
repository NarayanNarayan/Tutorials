// Users, Roles, and Privileges
// Authentication and authorization.
//
// Run against the SYSTEM database:
//   docker exec -i neo4j-tutorial cypher-shell -u neo4j -p tutorialpass -d system < UsersRolesPrivileges.cypher
//
// EDITION NOTE: Community Edition supports USER management only, with a single
// implicit role. ROLES, PRIVILEGES, and fine-grained access control are
// ENTERPRISE features. Enterprise-only statements are commented out so this
// file runs clean on the tutorial container.

// ---------------------------------------------------------------------------
// Users (all editions)
// ---------------------------------------------------------------------------

// Example 1: Who exists
SHOW USERS
YIELD user, roles, passwordChangeRequired, suspended, home
RETURN user, roles, passwordChangeRequired, suspended, home;

// Example 2: Create a user. CHANGE REQUIRED forces a password reset on first
// login; CHANGE NOT REQUIRED skips it.
CREATE USER analyst IF NOT EXISTS
SET PASSWORD 'analystpass123'
CHANGE NOT REQUIRED;

CREATE USER auditor IF NOT EXISTS
SET PASSWORD 'auditorpass123'
CHANGE REQUIRED;

SHOW USERS YIELD user, passwordChangeRequired, suspended
RETURN user, passwordChangeRequired, suspended
ORDER BY user;

// Example 3: Alter a user
ALTER USER auditor SET PASSWORD 'newauditorpass123' CHANGE NOT REQUIRED;

// Suspending an account is Enterprise-only - on Community this raises
// "'SET STATUS' is not available in community edition", even though the
// `suspended` column still shows up in SHOW USERS:
//   ALTER USER auditor SET STATUS SUSPENDED;
//   ALTER USER auditor SET STATUS ACTIVE;

SHOW USERS YIELD user, suspended RETURN user, suspended ORDER BY user;

// Example 4: A user changing their own password
//   ALTER CURRENT USER SET PASSWORD FROM 'oldpass' TO 'newpass';

// Example 5: Home database per user (Enterprise, since it needs >1 database)
//   ALTER USER analyst SET HOME DATABASE analytics;

// Example 6: Rename and drop
RENAME USER auditor TO reviewer;

SHOW USERS YIELD user RETURN collect(user) AS users;

DROP USER reviewer IF EXISTS;

// ---------------------------------------------------------------------------
// Roles (ENTERPRISE)
// ---------------------------------------------------------------------------
// Built-in roles, from least to most privileged:
//
//   PUBLIC        every user has it; access to the home database, nothing more
//   reader        read all data on all databases
//   editor        reader + create/update/delete data (but not schema)
//   publisher     editor + create new labels, types, and property keys
//   architect     publisher + index and constraint management
//   admin         everything, including user and database management
//
// Custom roles:
//   SHOW ROLES YIELD role, isBuiltIn RETURN role, isBuiltIn;
//   CREATE ROLE analyst_role IF NOT EXISTS;
//   CREATE ROLE junior_analyst IF NOT EXISTS AS COPY OF analyst_role;
//   GRANT ROLE analyst_role TO analyst;
//   REVOKE ROLE analyst_role FROM analyst;
//   DROP ROLE analyst_role IF EXISTS;
//
//   SHOW ROLES WITH USERS YIELD role, member RETURN role, collect(member);
//   SHOW ROLES FOR USER analyst YIELD role RETURN role;

// ---------------------------------------------------------------------------
// Privileges (ENTERPRISE)
// ---------------------------------------------------------------------------
// Privileges are GRANTed, DENYed, or REVOKEd. DENY always beats GRANT, which
// makes DENY the tool for carving exceptions out of a broad grant.

// --- Database-level ---------------------------------------------------------
//   GRANT ACCESS ON DATABASE neo4j TO analyst_role;
//   GRANT START ON DATABASE neo4j TO ops_role;
//   GRANT STOP ON DATABASE neo4j TO ops_role;
//   GRANT CREATE INDEX ON DATABASE neo4j TO architect_role;
//   GRANT DROP CONSTRAINT ON DATABASE neo4j TO architect_role;
//   GRANT NAME MANAGEMENT ON DATABASE neo4j TO publisher_role;
//   GRANT TRANSACTION MANAGEMENT ON DATABASE neo4j TO ops_role;
//   GRANT ALL DATABASE PRIVILEGES ON DATABASE neo4j TO admin_role;

// --- Graph-level: read ------------------------------------------------------
//   GRANT TRAVERSE ON GRAPH neo4j NODES Movie TO analyst_role;
//   GRANT TRAVERSE ON GRAPH neo4j RELATIONSHIPS ACTED_IN TO analyst_role;
//   GRANT TRAVERSE ON GRAPH neo4j ELEMENTS * TO analyst_role;
//   GRANT READ {title, released} ON GRAPH neo4j NODES Movie TO analyst_role;
//   GRANT READ {*} ON GRAPH neo4j NODES Movie TO analyst_role;
//   GRANT MATCH {*} ON GRAPH neo4j ELEMENTS * TO analyst_role;   // TRAVERSE + READ
//
// TRAVERSE means "you may see that this node exists and walk through it".
// READ means "you may see these property values". MATCH is both. A node you
// cannot TRAVERSE is invisible - it does not appear in results, and paths
// through it are not returned.

// --- Graph-level: write -----------------------------------------------------
//   GRANT CREATE ON GRAPH neo4j NODES Comment TO contributor_role;
//   GRANT DELETE ON GRAPH neo4j NODES Comment TO contributor_role;
//   GRANT SET PROPERTY {status} ON GRAPH neo4j NODES Ticket TO agent_role;
//   GRANT SET LABEL Archived ON GRAPH neo4j TO agent_role;
//   GRANT REMOVE LABEL Archived ON GRAPH neo4j TO agent_role;
//   GRANT WRITE ON GRAPH neo4j TO editor_role;
//   GRANT MERGE {*} ON GRAPH neo4j ELEMENTS * TO editor_role;

// --- DBMS-level -------------------------------------------------------------
//   GRANT CREATE DATABASE ON DBMS TO dba_role;
//   GRANT USER MANAGEMENT ON DBMS TO dba_role;
//   GRANT ROLE MANAGEMENT ON DBMS TO dba_role;
//   GRANT EXECUTE PROCEDURE apoc.path.* ON DBMS TO analyst_role;
//   GRANT EXECUTE FUNCTION apoc.text.* ON DBMS TO analyst_role;
//   GRANT EXECUTE BOOSTED PROCEDURE apoc.* ON DBMS TO trusted_role;
//   DENY  EXECUTE PROCEDURE apoc.trigger.* ON DBMS TO analyst_role;
//
// BOOSTED means the procedure runs with elevated privileges regardless of the
// caller's own - use it sparingly and never for a role that untrusted users
// can reach.

// --- Inspecting -------------------------------------------------------------
//   SHOW PRIVILEGES;
//   SHOW PRIVILEGES AS COMMANDS;                     // reproducible statements
//   SHOW ROLE analyst_role PRIVILEGES AS COMMANDS;
//   SHOW USER analyst PRIVILEGES;
//   SHOW SUPPORTED PRIVILEGES;

// ---------------------------------------------------------------------------
// Fine-grained security patterns (ENTERPRISE)
// ---------------------------------------------------------------------------

// Pattern 1: Read-only analyst restricted to one subgraph
//   CREATE ROLE movie_analyst;
//   GRANT ACCESS ON DATABASE neo4j TO movie_analyst;
//   GRANT TRAVERSE ON GRAPH neo4j NODES Movie, Genre, Person TO movie_analyst;
//   GRANT TRAVERSE ON GRAPH neo4j RELATIONSHIPS ACTED_IN, IN_GENRE TO movie_analyst;
//   GRANT READ {*} ON GRAPH neo4j NODES Movie, Genre, Person TO movie_analyst;
//   GRANT ROLE movie_analyst TO analyst;
//
// The analyst can now query films and people but cannot even see that :User
// nodes exist.

// Pattern 2: Property-level redaction. Grant everything, then deny the
// sensitive columns - DENY wins.
//   GRANT READ {*} ON GRAPH neo4j NODES Person TO movie_analyst;
//   DENY READ {salary, homeAddress} ON GRAPH neo4j NODES Person TO movie_analyst;

// Pattern 3: Label-based row-level security. Model the sensitivity as a label,
// then deny traversal of it.
//   DENY TRAVERSE ON GRAPH neo4j NODES Confidential TO movie_analyst;
//
// A node labelled :Person:Confidential becomes invisible to that role, and any
// path through it disappears from results. This is the closest Neo4j gets to
// row-level security, and it composes well because labels are cheap to filter.

// Pattern 4: Write access limited to one label and one property
//   CREATE ROLE rating_writer;
//   GRANT ACCESS ON DATABASE neo4j TO rating_writer;
//   GRANT MATCH {*} ON GRAPH neo4j ELEMENTS * TO rating_writer;
//   GRANT CREATE ON GRAPH neo4j RELATIONSHIPS RATED TO rating_writer;
//   GRANT SET PROPERTY {stars, at} ON GRAPH neo4j RELATIONSHIPS RATED TO rating_writer;

// ---------------------------------------------------------------------------
// Authentication providers
// ---------------------------------------------------------------------------
// Beyond native users, Enterprise supports LDAP/Active Directory and OIDC/SSO.
// Configured in neo4j.conf (or NEO4J_* env vars in docker-compose.yml):
//
//   dbms.security.authentication_providers=oidc-mysso,native
//   dbms.security.authorization_providers=oidc-mysso,native
//   dbms.security.oidc.mysso.display_name=Company SSO
//   dbms.security.oidc.mysso.auth_flow=pkce
//   dbms.security.oidc.mysso.well_known_discovery_uri=https://idp.example.com/.well-known/openid-configuration
//
// Group-to-role mapping:
//   dbms.security.ldap.authorization.group_to_role_mapping=\
//     "cn=analysts,ou=groups,dc=example,dc=com"=movie_analyst;\
//     "cn=admins,ou=groups,dc=example,dc=com"=admin

// ---------------------------------------------------------------------------
// Operational security
// ---------------------------------------------------------------------------

// Example 7: Auth-related settings
SHOW SETTINGS YIELD name, value
WHERE name STARTS WITH 'dbms.security'
RETURN name, value ORDER BY name;

// Example 8: Failed-login lockout
SHOW SETTINGS YIELD name, value
WHERE name CONTAINS 'auth_lock' OR name CONTAINS 'auth_max_failed'
RETURN name, value;

// Checklist for a production instance:
//   - never leave the default neo4j/neo4j password
//   - enable TLS: bolt+s:// and https://, not bolt:// over a public network
//   - do not expose 7474/7687 to the internet; put them behind a VPN or proxy
//   - one role per application, granted the minimum it needs
//   - keep dbms.security.procedures.unrestricted as narrow as possible
//   - enable the security log and ship it somewhere
//   - rotate credentials; use SSO rather than native users where you can
//   - separate the admin account from the application account

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
DROP USER analyst IF EXISTS;

SHOW USERS YIELD user RETURN collect(user) AS remaining_users;
