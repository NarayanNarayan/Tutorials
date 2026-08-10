// Shared Sample Dataset - the "movie graph" used by most chapters
//
// Run this once after the container is healthy:
//   docker exec -i neo4j-tutorial cypher-shell -u neo4j -p tutorialpass < SampleDataset.cypher
//
// The script is idempotent: it uses MERGE on business keys, so running it
// twice does not duplicate anything. To start completely fresh, run
// ResetDatabase.cypher first.
//
// Graph shape
// -----------
//   (:Person {name, born})
//   (:Movie  {title, released, tagline, budget, revenue, runtime})
//   (:Genre  {name})
//   (:Studio {name, country})
//   (:User   {name, joined})
//
//   (:Person)-[:ACTED_IN {roles, billing}]->(:Movie)
//   (:Person)-[:DIRECTED]->(:Movie)
//   (:Person)-[:WROTE]->(:Movie)
//   (:Person)-[:PRODUCED]->(:Movie)
//   (:Movie)-[:IN_GENRE]->(:Genre)
//   (:Movie)-[:PRODUCED_BY]->(:Studio)
//   (:User)-[:RATED {stars, at}]->(:Movie)
//   (:User)-[:FOLLOWS {since}]->(:User)

// ---------------------------------------------------------------------------
// Constraints - these also create the backing range indexes, so every MERGE
// below is an indexed lookup rather than a label scan.
// ---------------------------------------------------------------------------
CREATE CONSTRAINT person_name IF NOT EXISTS FOR (p:Person) REQUIRE p.name IS UNIQUE;
CREATE CONSTRAINT movie_title IF NOT EXISTS FOR (m:Movie)  REQUIRE m.title IS UNIQUE;
CREATE CONSTRAINT genre_name  IF NOT EXISTS FOR (g:Genre)  REQUIRE g.name IS UNIQUE;
CREATE CONSTRAINT studio_name IF NOT EXISTS FOR (s:Studio) REQUIRE s.name IS UNIQUE;
CREATE CONSTRAINT user_name   IF NOT EXISTS FOR (u:User)   REQUIRE u.name IS UNIQUE;

// ---------------------------------------------------------------------------
// People
// ---------------------------------------------------------------------------
UNWIND [
  {name: 'Keanu Reeves',      born: 1964}, {name: 'Carrie-Anne Moss',  born: 1967},
  {name: 'Laurence Fishburne',born: 1961}, {name: 'Hugo Weaving',      born: 1960},
  {name: 'Lana Wachowski',    born: 1965}, {name: 'Lilly Wachowski',   born: 1967},
  {name: 'Joel Silver',       born: 1952}, {name: 'Charlize Theron',   born: 1975},
  {name: 'Al Pacino',         born: 1940}, {name: 'Taylor Hackford',   born: 1944},
  {name: 'Tom Cruise',        born: 1962}, {name: 'Jack Nicholson',    born: 1937},
  {name: 'Demi Moore',        born: 1962}, {name: 'Kevin Bacon',       born: 1958},
  {name: 'Kiefer Sutherland', born: 1966}, {name: 'Rob Reiner',        born: 1947},
  {name: 'Aaron Sorkin',      born: 1961}, {name: 'Val Kilmer',        born: 1959},
  {name: 'Meg Ryan',          born: 1961}, {name: 'Tony Scott',        born: 1944},
  {name: 'Cuba Gooding Jr.',  born: 1968}, {name: 'Renee Zellweger',   born: 1969},
  {name: 'Cameron Crowe',     born: 1957}, {name: 'Tom Hanks',         born: 1956},
  {name: 'Halle Berry',       born: 1966}, {name: 'Jim Broadbent',     born: 1949},
  {name: 'Tom Tykwer',        born: 1965}, {name: 'Natalie Portman',   born: 1981},
  {name: 'Stephen Rea',       born: 1946}, {name: 'John Hurt',         born: 1940},
  {name: 'James McTeigue',    born: 1967}, {name: 'Rain',              born: 1982},
  {name: 'Naomie Harris',     born: 1976}, {name: 'Diane Keaton',      born: 1946},
  {name: 'Nancy Meyers',      born: 1949}, {name: 'Gene Hackman',      born: 1930},
  {name: 'Orlando Jones',     born: 1968}, {name: 'Howard Deutch',     born: 1950},
  {name: 'Patrick Swayze',    born: 1952}, {name: 'Gary Busey',        born: 1944},
  {name: 'Kathryn Bigelow',   born: 1951}, {name: 'Jan de Bont',       born: 1943},
  {name: 'Dennis Hopper',     born: 1936}, {name: 'Sandra Bullock',    born: 1964},
  {name: 'Ron Howard',        born: 1954}, {name: 'Bill Paxton',       born: 1955},
  {name: 'Ed Harris',         born: 1950}, {name: 'Gary Sinise',       born: 1955},
  {name: 'Robert Zemeckis',   born: 1951}, {name: 'Helen Hunt',        born: 1963},
  {name: 'Nora Ephron',       born: 1941}, {name: 'Greg Kinnear',      born: 1963},
  {name: 'Willem Dafoe',      born: 1955}
] AS row
MERGE (p:Person {name: row.name})
  SET p.born = row.born;

// ---------------------------------------------------------------------------
// Movies
// ---------------------------------------------------------------------------
UNWIND [
  {title: 'The Matrix', released: 1999, tagline: 'Welcome to the Real World',
   budget: 63000000, revenue: 463517383, runtime: 136},
  {title: 'The Matrix Reloaded', released: 2003, tagline: 'Free your mind',
   budget: 150000000, revenue: 738599701, runtime: 138},
  {title: 'The Matrix Revolutions', released: 2003, tagline: 'Everything that has a beginning has an end',
   budget: 150000000, revenue: 427343298, runtime: 129},
  {title: 'John Wick', released: 2014, tagline: "Don't set him off",
   budget: 20000000, revenue: 86011000, runtime: 101},
  {title: 'Speed', released: 1994, tagline: 'Get ready for rush hour',
   budget: 30000000, revenue: 350448145, runtime: 116},
  {title: 'Point Break', released: 1991, tagline: '100% pure adrenaline',
   budget: 24000000, revenue: 83531958, runtime: 122},
  {title: "The Devil's Advocate", released: 1997, tagline: 'Evil has its winning ways',
   budget: 57000000, revenue: 152944831, runtime: 144},
  {title: 'A Few Good Men', released: 1992, tagline: 'You can\'t handle the truth',
   budget: 40000000, revenue: 243240178, runtime: 138},
  {title: 'Top Gun', released: 1986, tagline: 'I feel the need, the need for speed',
   budget: 15000000, revenue: 357288178, runtime: 110},
  {title: 'Jerry Maguire', released: 1996, tagline: 'The rest of his life begins now',
   budget: 50000000, revenue: 273552592, runtime: 139},
  {title: 'Cloud Atlas', released: 2012, tagline: 'Everything is connected',
   budget: 102000000, revenue: 130482868, runtime: 172},
  {title: 'V for Vendetta', released: 2005, tagline: 'Freedom! Forever!',
   budget: 54000000, revenue: 132511035, runtime: 132},
  {title: 'Ninja Assassin', released: 2009, tagline: 'Prepare to enter a secret world of assassins',
   budget: 40000000, revenue: 61607465, runtime: 99},
  {title: "Something's Gotta Give", released: 2003, tagline: null,
   budget: 80000000, revenue: 266727664, runtime: 128},
  {title: 'The Replacements', released: 2000, tagline: 'Pain heals, chicks dig scars, glory lasts forever',
   budget: 50000000, revenue: 50054511, runtime: 118},
  {title: 'Apollo 13', released: 1995, tagline: 'Houston, we have a problem',
   budget: 52000000, revenue: 355237933, runtime: 140},
  {title: 'Cast Away', released: 2000, tagline: 'At the edge of the world, his journey begins',
   budget: 90000000, revenue: 429632142, runtime: 143},
  {title: "You've Got Mail", released: 1998, tagline: 'At odds in life, in love on-line',
   budget: 65000000, revenue: 250821495, runtime: 119}
] AS row
MERGE (m:Movie {title: row.title})
  SET m.released = row.released,
      m.tagline  = row.tagline,
      m.budget   = row.budget,
      m.revenue  = row.revenue,
      m.runtime  = row.runtime;

// ---------------------------------------------------------------------------
// Genres and studios
// ---------------------------------------------------------------------------
UNWIND ['Action', 'Sci-Fi', 'Drama', 'Romance', 'Thriller', 'Comedy', 'Adventure'] AS name
MERGE (:Genre {name: name});

UNWIND [
  {name: 'Warner Bros.',       country: 'USA', founded: 1923},
  {name: 'Paramount Pictures', country: 'USA', founded: 1912},
  {name: 'Universal Pictures', country: 'USA', founded: 1912},
  {name: 'Columbia Pictures',  country: 'USA', founded: 1924},
  {name: '20th Century Fox',   country: 'USA', founded: 1935}
] AS row
MERGE (s:Studio {name: row.name})
  SET s.country = row.country, s.founded = row.founded;

// ---------------------------------------------------------------------------
// ACTED_IN - the roles property is a list, and billing is the credit order
// ---------------------------------------------------------------------------
UNWIND [
  ['Keanu Reeves',       'The Matrix',              ['Neo'],            1],
  ['Carrie-Anne Moss',   'The Matrix',              ['Trinity'],        2],
  ['Laurence Fishburne', 'The Matrix',              ['Morpheus'],       3],
  ['Hugo Weaving',       'The Matrix',              ['Agent Smith'],    4],
  ['Keanu Reeves',       'The Matrix Reloaded',     ['Neo'],            1],
  ['Carrie-Anne Moss',   'The Matrix Reloaded',     ['Trinity'],        2],
  ['Laurence Fishburne', 'The Matrix Reloaded',     ['Morpheus'],       3],
  ['Hugo Weaving',       'The Matrix Reloaded',     ['Agent Smith'],    4],
  ['Keanu Reeves',       'The Matrix Revolutions',  ['Neo'],            1],
  ['Carrie-Anne Moss',   'The Matrix Revolutions',  ['Trinity'],        2],
  ['Laurence Fishburne', 'The Matrix Revolutions',  ['Morpheus'],       3],
  ['Hugo Weaving',       'The Matrix Revolutions',  ['Agent Smith'],    4],
  ['Keanu Reeves',       'John Wick',               ['John Wick'],      1],
  ['Willem Dafoe',       'John Wick',               ['Marcus'],         2],
  ['Keanu Reeves',       'Speed',                   ['Jack Traven'],    1],
  ['Sandra Bullock',     'Speed',                   ['Annie'],          2],
  ['Dennis Hopper',      'Speed',                   ['Howard Payne'],   3],
  ['Keanu Reeves',       'Point Break',             ['Johnny Utah'],    1],
  ['Patrick Swayze',     'Point Break',             ['Bodhi'],          2],
  ['Gary Busey',         'Point Break',             ['Angelo Pappas'],  3],
  ['Keanu Reeves',       "The Devil's Advocate",    ['Kevin Lomax'],    1],
  ['Al Pacino',          "The Devil's Advocate",    ['John Milton'],    2],
  ['Charlize Theron',    "The Devil's Advocate",    ['Mary Ann Lomax'], 3],
  ['Keanu Reeves',       'The Replacements',        ['Shane Falco'],    1],
  ['Gene Hackman',       'The Replacements',        ['Jimmy McGinty'],  2],
  ['Orlando Jones',      'The Replacements',        ['Clifford Franklin'], 3],
  ['Tom Cruise',         'A Few Good Men',          ['Lt. Daniel Kaffee'], 1],
  ['Jack Nicholson',     'A Few Good Men',          ['Col. Nathan R. Jessup'], 2],
  ['Demi Moore',         'A Few Good Men',          ['Lt. Cdr. JoAnne Galloway'], 3],
  ['Kevin Bacon',        'A Few Good Men',          ['Capt. Jack Ross'], 4],
  ['Kiefer Sutherland',  'A Few Good Men',          ['Lt. Jonathan Kendrick'], 5],
  ['Tom Cruise',         'Top Gun',                 ['Maverick'],       1],
  ['Val Kilmer',         'Top Gun',                 ['Iceman'],         2],
  ['Meg Ryan',           'Top Gun',                 ['Carole'],         3],
  ['Tom Cruise',         'Jerry Maguire',           ['Jerry Maguire'],  1],
  ['Cuba Gooding Jr.',   'Jerry Maguire',           ['Rod Tidwell'],    2],
  ['Renee Zellweger',    'Jerry Maguire',           ['Dorothy Boyd'],   3],
  ['Tom Hanks',          'Apollo 13',               ['Jim Lovell'],     1],
  ['Kevin Bacon',        'Apollo 13',               ['Jack Swigert'],   2],
  ['Bill Paxton',        'Apollo 13',               ['Fred Haise'],     3],
  ['Ed Harris',          'Apollo 13',               ['Gene Kranz'],     4],
  ['Gary Sinise',        'Apollo 13',               ['Ken Mattingly'],  5],
  ['Tom Hanks',          'Cast Away',               ['Chuck Noland'],   1],
  ['Helen Hunt',         'Cast Away',               ['Kelly Frears'],   2],
  ['Tom Hanks',          "You've Got Mail",         ['Joe Fox'],        1],
  ['Meg Ryan',           "You've Got Mail",         ['Kathleen Kelly'], 2],
  ['Greg Kinnear',       "You've Got Mail",         ['Frank Navasky'],  3],
  ['Tom Hanks',          'Cloud Atlas',             ['Zachry', 'Dr. Henry Goose'], 1],
  ['Halle Berry',        'Cloud Atlas',             ['Luisa Rey', 'Meronym'], 2],
  ['Jim Broadbent',      'Cloud Atlas',             ['Vyvyan Ayrs', 'Timothy Cavendish'], 3],
  ['Hugo Weaving',       'Cloud Atlas',             ['Bill Smoke', 'Old Georgie'], 4],
  ['Natalie Portman',    'V for Vendetta',          ['Evey Hammond'],   1],
  ['Hugo Weaving',       'V for Vendetta',          ['V'],              2],
  ['Stephen Rea',        'V for Vendetta',          ['Eric Finch'],     3],
  ['John Hurt',          'V for Vendetta',          ['Adam Sutler'],    4],
  ['Natalie Portman',    'Ninja Assassin',          ['Mika Coretti'],   2],
  ['Rain',               'Ninja Assassin',          ['Raizo'],          1],
  ['Naomie Harris',      'Ninja Assassin',          ['Ryoko'],          3],
  ['Jack Nicholson',     "Something's Gotta Give",  ['Harry Sanborn'],  1],
  ['Diane Keaton',       "Something's Gotta Give",  ['Erica Barry'],    2],
  ['Keanu Reeves',       "Something's Gotta Give",  ['Julian Mercer'],  3]
] AS row
MERGE (p:Person {name: row[0]})
MERGE (m:Movie  {title: row[1]})
MERGE (p)-[r:ACTED_IN]->(m)
  SET r.roles = row[2], r.billing = row[3];

// ---------------------------------------------------------------------------
// DIRECTED / WROTE / PRODUCED
// ---------------------------------------------------------------------------
UNWIND [
  ['Lana Wachowski',   'The Matrix'],            ['Lilly Wachowski',  'The Matrix'],
  ['Lana Wachowski',   'The Matrix Reloaded'],   ['Lilly Wachowski',  'The Matrix Reloaded'],
  ['Lana Wachowski',   'The Matrix Revolutions'],['Lilly Wachowski',  'The Matrix Revolutions'],
  ['Lana Wachowski',   'Cloud Atlas'],           ['Lilly Wachowski',  'Cloud Atlas'],
  ['Tom Tykwer',       'Cloud Atlas'],           ['James McTeigue',   'V for Vendetta'],
  ['James McTeigue',   'Ninja Assassin'],        ['Taylor Hackford',  "The Devil's Advocate"],
  ['Rob Reiner',       'A Few Good Men'],        ['Tony Scott',       'Top Gun'],
  ['Cameron Crowe',    'Jerry Maguire'],         ['Nancy Meyers',     "Something's Gotta Give"],
  ['Howard Deutch',    'The Replacements'],      ['Kathryn Bigelow',  'Point Break'],
  ['Jan de Bont',      'Speed'],                 ['Ron Howard',       'Apollo 13'],
  ['Robert Zemeckis',  'Cast Away'],             ['Nora Ephron',      "You've Got Mail"]
] AS row
MERGE (p:Person {name: row[0]})
MERGE (m:Movie  {title: row[1]})
MERGE (p)-[:DIRECTED]->(m);

UNWIND [
  ['Lana Wachowski',  'The Matrix'],     ['Lilly Wachowski', 'The Matrix'],
  ['Lana Wachowski',  'Cloud Atlas'],    ['Lilly Wachowski', 'Cloud Atlas'],
  ['Tom Tykwer',      'Cloud Atlas'],    ['Aaron Sorkin',    'A Few Good Men'],
  ['Cameron Crowe',   'Jerry Maguire'],  ['Nancy Meyers',    "Something's Gotta Give"],
  ['Nora Ephron',     "You've Got Mail"],['Lana Wachowski',  'V for Vendetta'],
  ['Lilly Wachowski', 'V for Vendetta']
] AS row
MERGE (p:Person {name: row[0]})
MERGE (m:Movie  {title: row[1]})
MERGE (p)-[:WROTE]->(m);

UNWIND [
  ['Joel Silver',     'The Matrix'],             ['Joel Silver', 'The Matrix Reloaded'],
  ['Joel Silver',     'The Matrix Revolutions'], ['Joel Silver', 'V for Vendetta'],
  ['Joel Silver',     'Ninja Assassin'],         ['Ron Howard',  'Apollo 13'],
  ['Cameron Crowe',   'Jerry Maguire'],          ['Nancy Meyers', "Something's Gotta Give"]
] AS row
MERGE (p:Person {name: row[0]})
MERGE (m:Movie  {title: row[1]})
MERGE (p)-[:PRODUCED]->(m);

// ---------------------------------------------------------------------------
// IN_GENRE / PRODUCED_BY
// ---------------------------------------------------------------------------
UNWIND [
  ['The Matrix',              ['Action', 'Sci-Fi']],
  ['The Matrix Reloaded',     ['Action', 'Sci-Fi']],
  ['The Matrix Revolutions',  ['Action', 'Sci-Fi']],
  ['John Wick',               ['Action', 'Thriller']],
  ['Speed',                   ['Action', 'Thriller']],
  ['Point Break',             ['Action', 'Thriller']],
  ["The Devil's Advocate",    ['Drama', 'Thriller']],
  ['A Few Good Men',          ['Drama', 'Thriller']],
  ['Top Gun',                 ['Action', 'Drama']],
  ['Jerry Maguire',           ['Drama', 'Romance', 'Comedy']],
  ['Cloud Atlas',             ['Drama', 'Sci-Fi', 'Adventure']],
  ['V for Vendetta',          ['Action', 'Sci-Fi', 'Thriller']],
  ['Ninja Assassin',          ['Action', 'Thriller']],
  ["Something's Gotta Give",  ['Comedy', 'Romance']],
  ['The Replacements',        ['Comedy', 'Drama']],
  ['Apollo 13',               ['Drama', 'Adventure']],
  ['Cast Away',               ['Drama', 'Adventure']],
  ["You've Got Mail",         ['Comedy', 'Romance']]
] AS row
MATCH (m:Movie {title: row[0]})
UNWIND row[1] AS genreName
MATCH (g:Genre {name: genreName})
MERGE (m)-[:IN_GENRE]->(g);

UNWIND [
  ['The Matrix', 'Warner Bros.'],             ['The Matrix Reloaded', 'Warner Bros.'],
  ['The Matrix Revolutions', 'Warner Bros.'], ['V for Vendetta', 'Warner Bros.'],
  ['Ninja Assassin', 'Warner Bros.'],         ['Cloud Atlas', 'Warner Bros.'],
  ["Something's Gotta Give", 'Columbia Pictures'], ['The Replacements', 'Warner Bros.'],
  ['John Wick', 'Universal Pictures'],        ['Speed', '20th Century Fox'],
  ['Point Break', '20th Century Fox'],        ["The Devil's Advocate", 'Warner Bros.'],
  ['A Few Good Men', 'Columbia Pictures'],    ['Top Gun', 'Paramount Pictures'],
  ['Jerry Maguire', 'Columbia Pictures'],     ['Apollo 13', 'Universal Pictures'],
  ['Cast Away', '20th Century Fox'],          ["You've Got Mail", 'Warner Bros.']
] AS row
MATCH (m:Movie {title: row[0]})
MATCH (s:Studio {name: row[1]})
MERGE (m)-[:PRODUCED_BY]->(s);

// ---------------------------------------------------------------------------
// Users, ratings, and a small social network
// ---------------------------------------------------------------------------
UNWIND [
  {name: 'alice',   joined: date('2021-03-14')},
  {name: 'bob',     joined: date('2021-07-02')},
  {name: 'carol',   joined: date('2022-01-20')},
  {name: 'dave',    joined: date('2022-05-11')},
  {name: 'erin',    joined: date('2022-09-30')},
  {name: 'frank',   joined: date('2023-02-08')},
  {name: 'grace',   joined: date('2023-06-17')},
  {name: 'heidi',   joined: date('2024-01-05')}
] AS row
MERGE (u:User {name: row.name})
  SET u.joined = row.joined;

UNWIND [
  ['alice', 'The Matrix', 5], ['alice', 'The Matrix Reloaded', 4], ['alice', 'Cloud Atlas', 5],
  ['alice', 'V for Vendetta', 5], ['alice', 'Apollo 13', 4],
  ['bob',   'The Matrix', 5], ['bob', 'John Wick', 5], ['bob', 'Speed', 3],
  ['bob',   'Point Break', 4], ['bob', 'Top Gun', 4],
  ['carol', 'Jerry Maguire', 4], ['carol', "You've Got Mail", 5],
  ['carol', "Something's Gotta Give", 4], ['carol', 'Cast Away', 3],
  ['dave',  'The Matrix', 4], ['dave', 'A Few Good Men', 5], ['dave', 'Apollo 13', 5],
  ['dave',  'Cast Away', 4], ['dave', 'Top Gun', 2],
  ['erin',  'Cloud Atlas', 3], ['erin', 'V for Vendetta', 4], ['erin', 'Ninja Assassin', 2],
  ['erin',  'The Matrix', 5],
  ['frank', 'John Wick', 5], ['frank', 'The Replacements', 3], ['frank', 'Speed', 4],
  ['grace', "You've Got Mail", 4], ['grace', 'Jerry Maguire', 3], ['grace', 'The Matrix', 4],
  ['heidi', 'Apollo 13', 5], ['heidi', 'Cast Away', 5], ['heidi', 'A Few Good Men', 4]
] AS row
MATCH (u:User {name: row[0]})
MATCH (m:Movie {title: row[1]})
MERGE (u)-[r:RATED]->(m)
  SET r.stars = row[2],
      r.at    = datetime('2024-01-01T00:00:00Z') + duration({days: row[2] * 7});

UNWIND [
  ['alice', 'bob',   30],  ['alice', 'carol', 60],  ['bob',   'alice', 45],
  ['bob',   'dave',  90],  ['carol', 'dave',  120], ['carol', 'erin',  150],
  ['dave',  'erin',  180], ['erin',  'frank', 210], ['frank', 'grace', 240],
  ['grace', 'heidi', 270], ['heidi', 'alice', 300], ['dave',  'alice', 15]
] AS row
MATCH (a:User {name: row[0]})
MATCH (b:User {name: row[1]})
MERGE (a)-[f:FOLLOWS]->(b)
  SET f.since = date('2023-01-01') + duration({days: row[2]});

// ---------------------------------------------------------------------------
// Verify
// ---------------------------------------------------------------------------
MATCH (n)
RETURN labels(n) AS labels, count(*) AS nodes
ORDER BY nodes DESC;

MATCH ()-[r]->()
RETURN type(r) AS relationship, count(*) AS count
ORDER BY count DESC;
