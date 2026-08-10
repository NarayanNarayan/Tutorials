// Modeling Principles
// The four decisions that define a graph model: what becomes a node, what
// stays a property, what becomes a relationship, and how specific the
// relationship types should be.
//
// Requires: 00-setup/SampleDataset.cypher
// Writes: scratch nodes carry the :Demo label and are deleted at the end.

// ---------------------------------------------------------------------------
// Decision 1: node or property?
// ---------------------------------------------------------------------------
// A value should become a node when you want to traverse to it, share it
// between entities, or hang further data off it. It should stay a property
// when it is only ever read as an attribute of its owner.
//
// The test: "will I ever start a query from this value, or ask what else
// shares it?" If yes, it is a node.

// Example 1: In the sample graph, genre is a node. That is what makes this
// query - "what else is in the genres Keanu works in" - a traversal rather
// than a scan over a string property.
MATCH (p:Person {name: 'Keanu Reeves'})-[:ACTED_IN]->(:Movie)-[:IN_GENRE]->(g:Genre)
MATCH (g)<-[:IN_GENRE]-(other:Movie)
WHERE NOT EXISTS { (p)-[:ACTED_IN]->(other) }
RETURN g.name AS genre, collect(DISTINCT other.title)[0..3] AS also_in_genre
ORDER BY genre;

// Example 2: runtime stays a property. Nothing is ever "connected by runtime",
// and a :Runtime node would create one of the densest nodes in the graph for
// no traversal benefit.
MATCH (m:Movie)
WHERE m.runtime > 130
RETURN m.title AS title, m.runtime AS runtime
ORDER BY runtime DESC
LIMIT 5;

// Example 3: the same fact modelled both ways, so you can compare.
CREATE (:Demo:Film {title: 'Property Model', genre: 'Sci-Fi', studio: 'Warner Bros.'});

CREATE (f:Demo:Film {title: 'Graph Model'})
CREATE (g:Demo:FilmGenre {name: 'Sci-Fi'})
CREATE (f)-[:IN_GENRE]->(g);

// With the property model, finding films that share a genre means comparing
// strings across a label scan.
MATCH (a:Demo:Film), (b:Demo:Film)
WHERE a.genre = b.genre AND elementId(a) < elementId(b)
RETURN a.title AS a, b.title AS b, a.genre AS shared;

// With the graph model, it is a two-hop traversal from a single anchor - and
// it stays fast as the graph grows.
MATCH (a:Demo:Film)-[:IN_GENRE]->(g:Demo:FilmGenre)<-[:IN_GENRE]-(b:Demo:Film)
RETURN a.title AS a, b.title AS b, g.name AS shared;

// ---------------------------------------------------------------------------
// Decision 2: how specific should relationship types be?
// ---------------------------------------------------------------------------
// Relationship type is the cheapest filter in the database - the traversal
// skips non-matching types without reading them. A type property is the most
// expensive: every relationship must be read and compared.

// Example 4: specific types. The planner touches only ACTED_IN relationships.
MATCH (p:Person)-[:ACTED_IN]->(m:Movie)
RETURN count(*) AS acting_credits;

// Example 5: the anti-pattern, for contrast. One generic type plus a property
// forces every relationship of that type to be read.
CREATE (a:Demo:Actor {name: 'Generic Ada'})
CREATE (m:Demo:Picture {title: 'Generic Film'})
CREATE (a)-[:RELATED_TO {type: 'ACTED_IN'}]->(m)
CREATE (a)-[:RELATED_TO {type: 'DIRECTED'}]->(m);

MATCH (a:Demo:Actor)-[r:RELATED_TO]->(m:Demo:Picture)
WHERE r.type = 'ACTED_IN'
RETURN a.name AS person, m.title AS film, r.type AS how;

// Example 6: the middle ground. Where a dimension genuinely varies, keep the
// type specific and put the *detail* in a property.
//   good:  -[:ACTED_IN {roles: ['Neo']}]->
//   bad:   -[:RELATED_TO {type: 'ACTED_IN', roles: ['Neo']}]->
MATCH (p:Person)-[r:ACTED_IN]->(m:Movie {title: 'The Matrix'})
RETURN p.name AS actor, r.roles AS roles, r.billing AS billing
ORDER BY r.billing;

// Example 7: several types at once, when a query spans them. This is still
// cheaper than a property comparison.
MATCH (p:Person)-[r:DIRECTED|WROTE|PRODUCED]->(m:Movie {title: 'Cloud Atlas'})
RETURN p.name AS person, collect(type(r)) AS contributions
ORDER BY person;

// ---------------------------------------------------------------------------
// Decision 3: when a relationship needs to become a node
// ---------------------------------------------------------------------------
// A relationship connects exactly two nodes and cannot itself be connected to
// anything. The moment a connection needs its own relationships - or needs to
// be shared, or versioned - it must be reified into a node.
//
// Three signals that it is time:
//   1. the connection involves more than two entities
//   2. you want to point at the connection from somewhere else
//   3. the same pair connects repeatedly and each occurrence has an identity

// Example 8: a simple relationship is enough - two entities, one fact.
CREATE (p:Demo:Employee {name: 'Simple Sam'})
CREATE (c:Demo:Company {name: 'Acme'})
CREATE (p)-[:WORKS_AT {since: date('2020-01-15')}]->(c);

// Example 9: reified. "Sam worked at Acme as an Engineer, in the Berlin
// office, from X to Y" involves four entities, so the employment itself
// becomes a node.
CREATE (p:Demo:Employee {name: 'Reified Rita'})
CREATE (c:Demo:Company {name: 'Globex'})
CREATE (r:Demo:Role {title: 'Engineer'})
CREATE (o:Demo:Office {city: 'Berlin'})
CREATE (e:Demo:Employment {from: date('2020-01-15'), to: date('2023-06-30')})
CREATE (p)-[:HAD_EMPLOYMENT]->(e)
CREATE (e)-[:AT_COMPANY]->(c)
CREATE (e)-[:AS_ROLE]->(r)
CREATE (e)-[:IN_OFFICE]->(o);

// The reified form answers questions the flat one cannot.
MATCH (p:Demo:Employee)-[:HAD_EMPLOYMENT]->(e:Demo:Employment)-[:AT_COMPANY]->(c:Demo:Company)
MATCH (e)-[:AS_ROLE]->(role:Demo:Role)
MATCH (e)-[:IN_OFFICE]->(office:Demo:Office)
RETURN p.name AS person, c.name AS company, role.title AS role,
       office.city AS office, e.from AS from, e.to AS to;

// Example 10: the cost of reification is one extra hop in every query that
// touches it. Do not reify a connection that never needed it.
MATCH (p:Demo:Employee {name: 'Simple Sam'})-[w:WORKS_AT]->(c:Demo:Company)
RETURN p.name AS person, c.name AS company, w.since AS since;

// ---------------------------------------------------------------------------
// Decision 4: labels
// ---------------------------------------------------------------------------
// A label is an index into the node store. Multiple labels on a node are fine
// and often better than a type property.

// Example 11: a label is a cheap, indexable filter; a property is not.
CREATE (:Demo:Person:Actor  {name: 'Labelled Lee'})
CREATE (:Demo:Person:Director {name: 'Labelled Dana'})
CREATE (:Demo:Person {name: 'Typed Tom', personType: 'Actor'});

MATCH (n:Demo:Actor) RETURN n.name AS by_label;
MATCH (n:Demo:Person) WHERE n.personType = 'Actor' RETURN n.name AS by_property;

// Example 12: label expressions (Neo4j 5) compose without a property read.
MATCH (n:Demo&(Actor|Director))
RETURN n.name AS name, labels(n) AS labels
ORDER BY name;

// Example 13: do not encode data in a label. `:Movie2003` produces an
// unbounded number of labels, none of them queryable as a range.
//   bad:   (:Movie2003), (:Movie2004), ...
//   good:  (:Movie {released: 2003})
MATCH (m:Movie)
WHERE m.released >= 2000 AND m.released < 2005
RETURN m.released AS year, count(*) AS films
ORDER BY year;

// ---------------------------------------------------------------------------
// Decision 5: direction
// ---------------------------------------------------------------------------
// Traversal costs the same in either direction, so direction carries meaning,
// not performance. Store one direction and query undirected when the
// distinction does not matter.

// Example 14: a naturally directed fact. Reversing it changes the meaning.
MATCH (p:Person)-[:DIRECTED]->(m:Movie)
RETURN p.name AS director, count(m) AS films
ORDER BY films DESC, director
LIMIT 3;

// Example 15: a symmetric fact - store it once, match it undirected. Creating
// both directions doubles the write cost and the storage for no gain.
CREATE (a:Demo:Player {name: 'Ana'})
CREATE (b:Demo:Player {name: 'Ben'})
CREATE (a)-[:TEAMMATE_OF {since: 2021}]->(b);

MATCH (p:Demo:Player)-[:TEAMMATE_OF]-(other:Demo:Player)
RETURN p.name AS player, other.name AS teammate
ORDER BY player;

// ---------------------------------------------------------------------------
// Model for your queries
// ---------------------------------------------------------------------------
// The relational instinct is to model the domain and then write queries. In a
// graph, the queries decide the model: write down the questions first, then
// build the shape that answers them in the fewest hops.

// Example 16: "which studios does an actor keep working with?" Three hops,
// because the model already has Person -> Movie -> Studio.
MATCH (p:Person {name: 'Keanu Reeves'})-[:ACTED_IN]->(:Movie)-[:PRODUCED_BY]->(s:Studio)
RETURN s.name AS studio, count(*) AS films
ORDER BY films DESC, studio;

// Example 17: if that question were asked constantly, a denormalized
// relationship would answer it in one hop. The trade is write cost and the
// risk of drift, so it is only worth it for a hot path.
MATCH (p:Person {name: 'Keanu Reeves'})-[:ACTED_IN]->(:Movie)-[:PRODUCED_BY]->(s:Studio)
WITH p, s, count(*) AS films
MERGE (p)-[w:DEMO_WORKED_WITH]->(s)
  SET w.films = films
RETURN p.name AS person, s.name AS studio, w.films AS films
ORDER BY films DESC, studio;

MATCH (p:Person {name: 'Keanu Reeves'})-[w:DEMO_WORKED_WITH]->(s:Studio)
RETURN s.name AS studio, w.films AS films
ORDER BY films DESC, studio;

// ---------------------------------------------------------------------------
// Verify
// ---------------------------------------------------------------------------
MATCH (n:Demo)
RETURN labels(n) AS labels, count(*) AS nodes
ORDER BY nodes DESC;

// ---------------------------------------------------------------------------
// Clean up - remove the denormalized relationship from the sample graph too
// ---------------------------------------------------------------------------
MATCH (:Person)-[w:DEMO_WORKED_WITH]->(:Studio) DELETE w;

MATCH (n:Demo) DETACH DELETE n;

MATCH (n:Demo) RETURN count(n) AS demo_nodes_remaining;
