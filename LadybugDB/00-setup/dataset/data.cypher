// Tutorial dataset: a small open-source ecosystem.
//
// 10 people, 12 packages, 4 companies. Small enough to hold in your head,
// but the dependency graph is a real DAG, so recursive queries and the graph
// algorithms in section 12 return interesting answers.

// -------------------------------------------------------------- people ---

CREATE (:Person {name: 'Ada Reyes',    country: 'Ireland', joined: date('2015-03-01'), karma: 980, languages: ['C++', 'Rust']});
CREATE (:Person {name: 'Bo Lindqvist', country: 'Sweden',  joined: date('2016-07-14'), karma: 610, languages: ['Python']});
CREATE (:Person {name: 'Chen Wei',     country: 'Canada',  joined: date('2017-01-20'), karma: 1450, languages: ['Rust', 'Go', 'C']});
CREATE (:Person {name: 'Dana Okafor',  country: 'Nigeria', joined: date('2018-11-05'), karma: 720, languages: ['Python', 'SQL']});
CREATE (:Person {name: 'Eli Moreau',   country: 'France',  joined: date('2019-02-28'), karma: 330, languages: ['JavaScript']});
CREATE (:Person {name: 'Fay Ndlovu',   country: 'South Africa', joined: date('2019-09-09'), karma: 1180, languages: ['Go', 'Python']});
CREATE (:Person {name: 'Gus Halvorsen', country: 'Norway', joined: date('2020-05-17'), karma: 205, languages: ['TypeScript']});
CREATE (:Person {name: 'Hana Sato',    country: 'Japan',   joined: date('2021-04-02'), karma: 890, languages: ['C++', 'Python']});
CREATE (:Person {name: 'Iva Petrova',  country: 'Bulgaria', joined: date('2022-08-23'), karma: 460, languages: ['Rust']});
CREATE (:Person {name: 'Jon Adeyemi',  country: 'Nigeria', joined: date('2023-01-11'), karma: 140, languages: ['JavaScript', 'TypeScript']});

// ------------------------------------------------------------ packages ---
// `embedding` is a 4-dimensional FLOAT array, used by the vector index in
// section 09. Real embeddings have hundreds of dimensions; four keeps the
// data readable.

CREATE (:Package {name: 'core-utils',    language: 'C++',        downloads: 9800000, released: date('2014-01-15'), stars: 21000, description: 'Low level utilities and data structures for systems programming', embedding: [0.91, 0.10, 0.05, 0.22]});
CREATE (:Package {name: 'json-parse',    language: 'C++',        downloads: 7400000, released: date('2015-06-02'), stars: 15400, description: 'Fast streaming JSON parser and serializer', embedding: [0.84, 0.19, 0.11, 0.30]});
CREATE (:Package {name: 'http-client',   language: 'Rust',       downloads: 5100000, released: date('2016-09-30'), stars: 12750, description: 'Async HTTP client with connection pooling and retries', embedding: [0.70, 0.42, 0.18, 0.25]});
CREATE (:Package {name: 'web-framework', language: 'Rust',       downloads: 3200000, released: date('2018-03-12'), stars: 18900, description: 'Ergonomic async web framework for building HTTP services', embedding: [0.65, 0.55, 0.20, 0.28]});
CREATE (:Package {name: 'orm-lite',      language: 'Python',     downloads: 2450000, released: date('2017-11-08'), stars: 6300, description: 'Small object relational mapper for SQL databases', embedding: [0.30, 0.80, 0.25, 0.15]});
CREATE (:Package {name: 'data-frame',    language: 'Python',     downloads: 8600000, released: date('2016-02-19'), stars: 24500, description: 'Columnar data frames for analytics and data science', embedding: [0.20, 0.88, 0.40, 0.12]});
CREATE (:Package {name: 'viz-plot',      language: 'Python',     downloads: 4300000, released: date('2019-05-21'), stars: 9100, description: 'Declarative plotting and charting for data analysis', embedding: [0.15, 0.83, 0.52, 0.10]});
CREATE (:Package {name: 'ml-toolkit',    language: 'Python',     downloads: 6100000, released: date('2018-08-14'), stars: 31200, description: 'Machine learning models and training utilities', embedding: [0.18, 0.79, 0.61, 0.14]});
CREATE (:Package {name: 'test-runner',   language: 'Go',         downloads: 1900000, released: date('2020-01-30'), stars: 4200, description: 'Parallel test runner with coverage reporting', embedding: [0.45, 0.22, 0.70, 0.35]});
CREATE (:Package {name: 'cli-kit',       language: 'Go',         downloads: 2750000, released: date('2019-10-04'), stars: 7800, description: 'Toolkit for building command line interfaces', embedding: [0.52, 0.18, 0.66, 0.40]});
CREATE (:Package {name: 'auth-guard',    language: 'TypeScript', downloads: 1350000, released: date('2021-07-19'), stars: 3600, description: 'Authentication and authorization middleware', embedding: [0.60, 0.35, 0.30, 0.75]});
CREATE (:Package {name: 'cache-store',   language: 'Rust',       downloads: 3900000, released: date('2017-04-25'), stars: 10400, description: 'In memory cache with eviction policies and persistence', embedding: [0.78, 0.24, 0.16, 0.33]});

// ----------------------------------------------------------- companies ---

CREATE (:Company {name: 'Northwind Labs', founded: 2009, hq: {city: 'Dublin',    country: 'Ireland'}});
CREATE (:Company {name: 'Meridian Systems', founded: 2013, hq: {city: 'Toronto', country: 'Canada'}});
CREATE (:Company {name: 'Kestrel Data',   founded: 2016, hq: {city: 'Cape Town', country: 'South Africa'}});
CREATE (:Company {name: 'Aurora Compute', founded: 2020, hq: {city: 'Kyoto',     country: 'Japan'}});

// --------------------------------------------------------- employment ---

MATCH (p:Person {name: 'Ada Reyes'}),     (c:Company {name: 'Northwind Labs'})   CREATE (p)-[:WorksAt {role: 'Principal Engineer', since: date('2015-04-01')}]->(c);
MATCH (p:Person {name: 'Bo Lindqvist'}),  (c:Company {name: 'Northwind Labs'})   CREATE (p)-[:WorksAt {role: 'Engineer', since: date('2018-01-15')}]->(c);
MATCH (p:Person {name: 'Chen Wei'}),      (c:Company {name: 'Meridian Systems'}) CREATE (p)-[:WorksAt {role: 'Staff Engineer', since: date('2017-03-01')}]->(c);
MATCH (p:Person {name: 'Dana Okafor'}),   (c:Company {name: 'Kestrel Data'})     CREATE (p)-[:WorksAt {role: 'Data Engineer', since: date('2019-01-07')}]->(c);
MATCH (p:Person {name: 'Eli Moreau'}),    (c:Company {name: 'Meridian Systems'}) CREATE (p)-[:WorksAt {role: 'Frontend Engineer', since: date('2020-06-01')}]->(c);
MATCH (p:Person {name: 'Fay Ndlovu'}),    (c:Company {name: 'Kestrel Data'})     CREATE (p)-[:WorksAt {role: 'Head of Platform', since: date('2019-10-01')}]->(c);
MATCH (p:Person {name: 'Hana Sato'}),     (c:Company {name: 'Aurora Compute'})   CREATE (p)-[:WorksAt {role: 'Research Engineer', since: date('2021-05-10')}]->(c);
MATCH (p:Person {name: 'Iva Petrova'}),   (c:Company {name: 'Aurora Compute'})   CREATE (p)-[:WorksAt {role: 'Engineer', since: date('2022-09-01')}]->(c);

// -------------------------------------------------------- contributions ---

MATCH (p:Person {name: 'Ada Reyes'}),    (k:Package {name: 'core-utils'})    CREATE (p)-[:ContributesTo {commits: 4210, since: date('2014-01-15')}]->(k);
MATCH (p:Person {name: 'Ada Reyes'}),    (k:Package {name: 'json-parse'})    CREATE (p)-[:ContributesTo {commits: 1870, since: date('2015-06-02')}]->(k);
MATCH (p:Person {name: 'Ada Reyes'}),    (k:Package {name: 'cache-store'})   CREATE (p)-[:ContributesTo {commits: 640,  since: date('2017-05-01')}]->(k);
MATCH (p:Person {name: 'Bo Lindqvist'}), (k:Package {name: 'orm-lite'})      CREATE (p)-[:ContributesTo {commits: 1520, since: date('2017-11-08')}]->(k);
MATCH (p:Person {name: 'Bo Lindqvist'}), (k:Package {name: 'data-frame'})    CREATE (p)-[:ContributesTo {commits: 430,  since: date('2019-03-11')}]->(k);
MATCH (p:Person {name: 'Chen Wei'}),     (k:Package {name: 'http-client'})   CREATE (p)-[:ContributesTo {commits: 3100, since: date('2016-09-30')}]->(k);
MATCH (p:Person {name: 'Chen Wei'}),     (k:Package {name: 'web-framework'}) CREATE (p)-[:ContributesTo {commits: 2680, since: date('2018-03-12')}]->(k);
MATCH (p:Person {name: 'Chen Wei'}),     (k:Package {name: 'cache-store'})   CREATE (p)-[:ContributesTo {commits: 990,  since: date('2017-04-25')}]->(k);
MATCH (p:Person {name: 'Dana Okafor'}),  (k:Package {name: 'data-frame'})    CREATE (p)-[:ContributesTo {commits: 2240, since: date('2018-02-01')}]->(k);
MATCH (p:Person {name: 'Dana Okafor'}),  (k:Package {name: 'viz-plot'})      CREATE (p)-[:ContributesTo {commits: 1310, since: date('2019-05-21')}]->(k);
MATCH (p:Person {name: 'Eli Moreau'}),   (k:Package {name: 'auth-guard'})    CREATE (p)-[:ContributesTo {commits: 780,  since: date('2021-07-19')}]->(k);
MATCH (p:Person {name: 'Fay Ndlovu'}),   (k:Package {name: 'cli-kit'})       CREATE (p)-[:ContributesTo {commits: 1960, since: date('2019-10-04')}]->(k);
MATCH (p:Person {name: 'Fay Ndlovu'}),   (k:Package {name: 'test-runner'})   CREATE (p)-[:ContributesTo {commits: 1420, since: date('2020-01-30')}]->(k);
MATCH (p:Person {name: 'Fay Ndlovu'}),   (k:Package {name: 'data-frame'})    CREATE (p)-[:ContributesTo {commits: 310,  since: date('2021-02-14')}]->(k);
MATCH (p:Person {name: 'Gus Halvorsen'}),(k:Package {name: 'auth-guard'})    CREATE (p)-[:ContributesTo {commits: 240,  since: date('2022-01-05')}]->(k);
MATCH (p:Person {name: 'Hana Sato'}),    (k:Package {name: 'ml-toolkit'})    CREATE (p)-[:ContributesTo {commits: 3450, since: date('2018-08-14')}]->(k);
MATCH (p:Person {name: 'Hana Sato'}),    (k:Package {name: 'data-frame'})    CREATE (p)-[:ContributesTo {commits: 870,  since: date('2019-06-30')}]->(k);
MATCH (p:Person {name: 'Iva Petrova'}),  (k:Package {name: 'http-client'})   CREATE (p)-[:ContributesTo {commits: 560,  since: date('2022-10-01')}]->(k);
MATCH (p:Person {name: 'Iva Petrova'}),  (k:Package {name: 'web-framework'}) CREATE (p)-[:ContributesTo {commits: 410,  since: date('2023-03-15')}]->(k);
MATCH (p:Person {name: 'Jon Adeyemi'}),  (k:Package {name: 'auth-guard'})    CREATE (p)-[:ContributesTo {commits: 95,   since: date('2023-05-20')}]->(k);

// --------------------------------------------------------- dependencies ---
// A DAG. core-utils is the root that almost everything reaches.

MATCH (a:Package {name: 'json-parse'}),    (b:Package {name: 'core-utils'}) CREATE (a)-[:DependsOn {version: '^2.1'}]->(b);
MATCH (a:Package {name: 'http-client'}),   (b:Package {name: 'json-parse'}) CREATE (a)-[:DependsOn {version: '^1.4'}]->(b);
MATCH (a:Package {name: 'http-client'}),   (b:Package {name: 'core-utils'}) CREATE (a)-[:DependsOn {version: '^2.0'}]->(b);
MATCH (a:Package {name: 'web-framework'}), (b:Package {name: 'http-client'}) CREATE (a)-[:DependsOn {version: '^3.2'}]->(b);
MATCH (a:Package {name: 'web-framework'}), (b:Package {name: 'json-parse'}) CREATE (a)-[:DependsOn {version: '^1.4'}]->(b);
MATCH (a:Package {name: 'orm-lite'}),      (b:Package {name: 'core-utils'}) CREATE (a)-[:DependsOn {version: '^2.1'}]->(b);
MATCH (a:Package {name: 'data-frame'}),    (b:Package {name: 'core-utils'}) CREATE (a)-[:DependsOn {version: '^2.0'}]->(b);
MATCH (a:Package {name: 'viz-plot'}),      (b:Package {name: 'data-frame'}) CREATE (a)-[:DependsOn {version: '^4.0'}]->(b);
MATCH (a:Package {name: 'ml-toolkit'}),    (b:Package {name: 'data-frame'}) CREATE (a)-[:DependsOn {version: '^4.1'}]->(b);
MATCH (a:Package {name: 'ml-toolkit'}),    (b:Package {name: 'core-utils'}) CREATE (a)-[:DependsOn {version: '^2.1', is_optional: true}]->(b);
MATCH (a:Package {name: 'test-runner'}),   (b:Package {name: 'core-utils'}) CREATE (a)-[:DependsOn {version: '^2.0'}]->(b);
MATCH (a:Package {name: 'cli-kit'}),       (b:Package {name: 'core-utils'}) CREATE (a)-[:DependsOn {version: '^2.1'}]->(b);
MATCH (a:Package {name: 'auth-guard'}),    (b:Package {name: 'http-client'}) CREATE (a)-[:DependsOn {version: '^3.0'}]->(b);
MATCH (a:Package {name: 'cache-store'}),   (b:Package {name: 'core-utils'}) CREATE (a)-[:DependsOn {version: '^2.0'}]->(b);

// ------------------------------------------------------------ sponsorship ---

MATCH (c:Company {name: 'Northwind Labs'}),   (k:Package {name: 'core-utils'})  CREATE (c)-[:Sponsors {amount: 120000.00, year: 2024}]->(k);
MATCH (c:Company {name: 'Meridian Systems'}), (k:Package {name: 'web-framework'}) CREATE (c)-[:Sponsors {amount: 85000.50, year: 2024}]->(k);
MATCH (c:Company {name: 'Aurora Compute'}),   (k:Package {name: 'ml-toolkit'})  CREATE (c)-[:Sponsors {amount: 240000.00, year: 2025}]->(k);
MATCH (c:Company {name: 'Kestrel Data'}),     (k:Package {name: 'data-frame'})  CREATE (c)-[:Sponsors {amount: 64000.75, year: 2025}]->(k);

// The Sponsors table has a second FROM-TO pair, so it can also point at people.
MATCH (c:Company {name: 'Northwind Labs'}), (p:Person {name: 'Chen Wei'})  CREATE (c)-[:Sponsors {amount: 15000.00, year: 2025}]->(p);
MATCH (c:Company {name: 'Aurora Compute'}), (p:Person {name: 'Fay Ndlovu'}) CREATE (c)-[:Sponsors {amount: 9000.00, year: 2025}]->(p);
