// Schema for the tutorial dataset: a small open-source ecosystem.
//
// LadybugDB is strictly typed — every node and relationship table must be
// declared before any data is inserted. This file exercises most of the DDL
// surface: primary keys, DEFAULT values, every common data type, LIST and
// STRUCT properties, relationship multiplicities, and multi-pair REL tables.

// ---------------------------------------------------------------- nodes ---

CREATE NODE TABLE IF NOT EXISTS Person (
    name      STRING PRIMARY KEY,
    country   STRING,
    joined    DATE,
    karma     INT64 DEFAULT 0,
    languages STRING[]            // variable-length LIST
);

CREATE NODE TABLE IF NOT EXISTS Package (
    name        STRING PRIMARY KEY,
    language    STRING,
    downloads   INT64 DEFAULT 0,
    released    DATE,
    description STRING,
    stars       INT64 DEFAULT 0,
    embedding   FLOAT[4]           // fixed-length ARRAY, for vector search
);

CREATE NODE TABLE IF NOT EXISTS Company (
    name    STRING PRIMARY KEY,
    founded INT64,
    hq      STRUCT(city STRING, country STRING)
);

// ------------------------------------------------------------ relations ---

// A person may contribute to many packages, and a package has many
// contributors: MANY_MANY is the default, stated here for clarity.
CREATE REL TABLE IF NOT EXISTS ContributesTo (
    FROM Person TO Package,
    commits INT64 DEFAULT 0,
    since   DATE,
    MANY_MANY
);

// The dependency graph. Recursive queries in section 05 walk this.
// `is_optional`, not `optional` — the latter is a reserved keyword and fails
// with "Parser exception: mismatched input 'optional'".
CREATE REL TABLE IF NOT EXISTS DependsOn (
    FROM Package TO Package,
    version     STRING,
    is_optional BOOL DEFAULT false
);

// A person works at one company: MANY_ONE constrains it.
CREATE REL TABLE IF NOT EXISTS WorksAt (
    FROM Person TO Company,
    role  STRING,
    since DATE,
    MANY_ONE
);

// One REL table can span several FROM-TO pairs. Note: no comma between
// FROM and TO, but a comma between pairs.
CREATE REL TABLE IF NOT EXISTS Sponsors (
    FROM Company TO Package,
    FROM Company TO Person,
    amount DECIMAL(10, 2),
    year   INT64
);
