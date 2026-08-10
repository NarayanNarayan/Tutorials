// Time Series and Versioning
// Modelling events over time, linked lists, time trees, and entities whose
// state changes - without losing the history.
//
// Requires: nothing - this file builds its own data
// Writes: scratch nodes carry the :Demo label and are deleted at the end.

// ---------------------------------------------------------------------------
// Option 1: a timestamp property and an index
// ---------------------------------------------------------------------------
// Start here. For most workloads a datetime property with a range index is
// the whole answer - it handles ranges and ordering, and costs nothing to
// maintain. Reach for the fancier structures only when this stops working.

CREATE INDEX demo_reading_at IF NOT EXISTS FOR (r:Demo) ON (r.at);

CREATE (s:Demo:Sensor {id: 'sensor-1', location: 'boiler room'});

MATCH (s:Demo:Sensor {id: 'sensor-1'})
UNWIND range(0, 23) AS hour
CREATE (r:Demo:Reading {
  at: datetime('2024-03-01T00:00:00Z') + duration({hours: hour}),
  celsius: 60.0 + (hour % 7) * 1.5
})
CREATE (s)-[:MEASURED]->(r);

// Example 1: a range scan over the index - the bread-and-butter time query.
MATCH (s:Demo:Sensor {id: 'sensor-1'})-[:MEASURED]->(r:Demo:Reading)
WHERE r.at >= datetime('2024-03-01T06:00:00Z')
  AND r.at <  datetime('2024-03-01T12:00:00Z')
RETURN r.at AS at, r.celsius AS celsius
ORDER BY at;

// Example 2: aggregate by a component of the timestamp. No extra structure
// needed - temporal values expose their parts directly.
MATCH (:Demo:Sensor {id: 'sensor-1'})-[:MEASURED]->(r:Demo:Reading)
RETURN r.at.hour / 6 AS quarter_of_day,
       round(avg(r.celsius), 2) AS avg_celsius,
       max(r.celsius) AS peak
ORDER BY quarter_of_day;

// ---------------------------------------------------------------------------
// Option 2: the linked list
// ---------------------------------------------------------------------------
// Chain events with a :NEXT relationship when you care about *sequence*:
// "the reading before this one", "the next three events", "walk forward until
// a condition holds". Those are traversals, not range scans, and they stay
// O(1) per step no matter how much history exists.

// Example 3: link the readings in time order. collect() then apoc.nodes.link
// is the concise way; the manual version follows.
MATCH (:Demo:Sensor {id: 'sensor-1'})-[:MEASURED]->(r:Demo:Reading)
WITH r ORDER BY r.at
WITH collect(r) AS readings
CALL apoc.nodes.link(readings, 'NEXT')
RETURN size(readings) AS linked;

// The same thing in plain Cypher, for when APOC is not available: pair each
// row with its successor using collect() and list indexing.
//   WITH collect(r) AS rs
//   UNWIND range(0, size(rs) - 2) AS i
//   WITH rs[i] AS a, rs[i + 1] AS b
//   CREATE (a)-[:NEXT]->(b)

// Example 4: the previous and next reading - one hop each, whatever the size
// of the series.
MATCH (r:Demo:Reading {at: datetime('2024-03-01T12:00:00Z')})
OPTIONAL MATCH (prev:Demo:Reading)-[:NEXT]->(r)
OPTIONAL MATCH (r)-[:NEXT]->(next:Demo:Reading)
RETURN prev.celsius AS previous, r.celsius AS current, next.celsius AS next;

// Example 5: a window of the following readings, in order.
MATCH (start:Demo:Reading {at: datetime('2024-03-01T09:00:00Z')})
MATCH path = (start)-[:NEXT*0..4]->(r:Demo:Reading)
RETURN length(path) AS steps_ahead, r.at AS at, r.celsius AS celsius
ORDER BY steps_ahead;

// Example 6: deltas between consecutive readings - trivial with the chain,
// awkward without it.
MATCH (a:Demo:Reading)-[:NEXT]->(b:Demo:Reading)
RETURN a.at AS from_time,
       round(b.celsius - a.celsius, 2) AS delta
ORDER BY abs(b.celsius - a.celsius) DESC, from_time
LIMIT 5;

// Example 7: the head and tail of the chain.
MATCH (r:Demo:Reading) WHERE NOT ()-[:NEXT]->(r)
RETURN 'first' AS position, r.at AS at, r.celsius AS celsius
UNION
MATCH (r:Demo:Reading) WHERE NOT (r)-[:NEXT]->()
RETURN 'last' AS position, r.at AS at, r.celsius AS celsius;

// ---------------------------------------------------------------------------
// Option 3: the time tree
// ---------------------------------------------------------------------------
// Year -> Month -> Day nodes, with events hanging off the days. Useful when
// you want to attach data *to a period* (a holiday, a campaign, a target) or
// aggregate by walking the calendar. It is not a faster range scan than an
// index - do not build one just for that.

CREATE (y:Demo:Year {value: 2024})
WITH y
UNWIND [3, 4] AS monthValue
CREATE (y)-[:HAS_MONTH]->(m:Demo:Month {value: monthValue})
WITH m
UNWIND range(1, 5) AS dayValue
CREATE (m)-[:HAS_DAY]->(:Demo:Day {value: dayValue});

// Example 8: hang events on the calendar.
UNWIND [
  {month: 3, day: 1, name: 'deploy v1',   kind: 'RELEASE'},
  {month: 3, day: 2, name: 'incident',    kind: 'INCIDENT'},
  {month: 3, day: 4, name: 'deploy v1.1', kind: 'RELEASE'},
  {month: 4, day: 1, name: 'deploy v2',   kind: 'RELEASE'},
  {month: 4, day: 3, name: 'incident',    kind: 'INCIDENT'}
] AS row
MATCH (:Demo:Year {value: 2024})-[:HAS_MONTH]->(m:Demo:Month {value: row.month})
      -[:HAS_DAY]->(d:Demo:Day {value: row.day})
CREATE (d)<-[:ON_DAY]-(:Demo:Event {name: row.name, kind: row.kind});

// Example 9: aggregate by walking the tree.
MATCH (:Demo:Year {value: 2024})-[:HAS_MONTH]->(m:Demo:Month)-[:HAS_DAY]->(:Demo:Day)<-[:ON_DAY]-(e:Demo:Event)
RETURN m.value AS month, e.kind AS kind, count(*) AS events
ORDER BY month, kind;

// Example 10: attach a fact to a *period* - the thing a bare timestamp cannot
// do. Here, a code freeze covering specific days.
// One period node, linked to every day it covers. Creating it inside the
// MATCH would produce one period *per day* - a common slip.
CREATE (:Demo:Period {name: 'code freeze'});

MATCH (p:Demo:Period {name: 'code freeze'})
MATCH (:Demo:Year {value: 2024})-[:HAS_MONTH]->(:Demo:Month {value: 3})-[:HAS_DAY]->(d:Demo:Day)
WHERE d.value IN [2, 3]
CREATE (p)-[:COVERS]->(d);

MATCH (p:Demo:Period)-[:COVERS]->(d:Demo:Day)<-[:ON_DAY]-(e:Demo:Event)
RETURN p.name AS period, collect(e.name) AS events_during_period;

// ---------------------------------------------------------------------------
// Versioning: keeping the history of a changing entity
// ---------------------------------------------------------------------------
// SET overwrites. If the old value matters, the state has to become a node.
// The identity node stays stable so relationships keep pointing somewhere
// sensible, and versions hang off it.

CREATE (p:Demo:ProductId {sku: 'WIDGET-1'});

UNWIND [
  {price: 10.00, from: date('2024-01-01'), to: date('2024-03-01')},
  {price: 12.00, from: date('2024-03-01'), to: date('2024-06-01')},
  {price: 11.50, from: date('2024-06-01'), to: null}
] AS row
MATCH (p:Demo:ProductId {sku: 'WIDGET-1'})
CREATE (p)-[:HAS_VERSION]->(v:Demo:ProductVersion {
  price: row.price, validFrom: row.from, validTo: row.to
});

// Example 11: the current version - the one with no end date.
MATCH (p:Demo:ProductId {sku: 'WIDGET-1'})-[:HAS_VERSION]->(v:Demo:ProductVersion)
WHERE v.validTo IS NULL
RETURN p.sku AS sku, v.price AS current_price, v.validFrom AS since;

// Example 12: the price on a given date - a point-in-time query, which is the
// whole reason to model it this way.
WITH date('2024-04-15') AS asOf
MATCH (p:Demo:ProductId {sku: 'WIDGET-1'})-[:HAS_VERSION]->(v:Demo:ProductVersion)
WHERE v.validFrom <= asOf AND (v.validTo IS NULL OR v.validTo > asOf)
RETURN asOf AS as_of, v.price AS price_then;

// Example 13: the full history.
MATCH (:Demo:ProductId {sku: 'WIDGET-1'})-[:HAS_VERSION]->(v:Demo:ProductVersion)
RETURN v.validFrom AS from, coalesce(toString(v.validTo), 'current') AS to, v.price AS price
ORDER BY from;

// Example 14: a shortcut to the current version, so the hot path does not
// filter over every version. Maintain it whenever a new version is written.
MATCH (p:Demo:ProductId {sku: 'WIDGET-1'})-[:HAS_VERSION]->(v:Demo:ProductVersion)
WHERE v.validTo IS NULL
MERGE (p)-[:CURRENT]->(v);

MATCH (p:Demo:ProductId)-[:CURRENT]->(v:Demo:ProductVersion)
RETURN p.sku AS sku, v.price AS price;

// ---------------------------------------------------------------------------
// Time-bounded relationships
// ---------------------------------------------------------------------------
// Sometimes it is the *relationship* that has a lifetime, not the entity. Put
// the validity on the relationship and filter on it.

CREATE (e:Demo:Person {name: 'Mina'})
CREATE (c1:Demo:Org {name: 'First Corp'})
CREATE (c2:Demo:Org {name: 'Second Corp'})
CREATE (c3:Demo:Org {name: 'Side Consulting'})
CREATE (e)-[:WORKED_AT {from: date('2019-01-01'), to: date('2022-05-31')}]->(c1)
CREATE (e)-[:WORKED_AT {from: date('2022-06-01'), to: null}]->(c2)
CREATE (e)-[:WORKED_AT {from: date('2021-09-01'), to: date('2023-02-28')}]->(c3);

// Example 15: where did Mina work on a given date?
WITH date('2021-07-04') AS asOf
MATCH (p:Demo:Person {name: 'Mina'})-[w:WORKED_AT]->(o:Demo:Org)
WHERE w.from <= asOf AND (w.to IS NULL OR w.to >= asOf)
RETURN p.name AS person, o.name AS employer_then;

// Example 16: overlapping employment - two intervals that intersect. Two
// intervals overlap when each starts before the other ends; an open-ended
// interval is handled by coalescing the missing end to a far-future date.
MATCH (p:Demo:Person)-[a:WORKED_AT]->(o1:Demo:Org)
MATCH (p)-[b:WORKED_AT]->(o2:Demo:Org)
WHERE elementId(o1) < elementId(o2)
  AND a.from <= coalesce(b.to, date('9999-12-31'))
  AND b.from <= coalesce(a.to, date('9999-12-31'))
RETURN p.name AS person, o1.name AS org_a, o2.name AS org_b,
       CASE WHEN a.from > b.from THEN a.from ELSE b.from END AS overlap_from,
       CASE WHEN coalesce(a.to, date('9999-12-31')) < coalesce(b.to, date('9999-12-31'))
            THEN a.to ELSE b.to END AS overlap_to
ORDER BY overlap_from;

// ---------------------------------------------------------------------------
// Choosing between them
// ---------------------------------------------------------------------------
//   timestamp + index   ranges, ordering, aggregation        <- start here
//   linked list         "previous", "next", sequential walks
//   time tree           attaching data to periods, calendar joins
//   version nodes       history matters, point-in-time queries
//   dated relationships the *connection* has a lifetime
//
// They compose. A production time series often has an indexed timestamp *and*
// a :NEXT chain, because the two answer different questions.

// Example 17: both at once - a range scan that then walks the chain.
MATCH (r:Demo:Reading)
WHERE r.at >= datetime('2024-03-01T20:00:00Z')
WITH r ORDER BY r.at LIMIT 1
MATCH (r)-[:NEXT*0..3]->(later:Demo:Reading)
RETURN later.at AS at, later.celsius AS celsius
ORDER BY at;

// ---------------------------------------------------------------------------
// Verify
// ---------------------------------------------------------------------------
MATCH (n:Demo)
RETURN labels(n) AS labels, count(*) AS nodes
ORDER BY nodes DESC;

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
DROP INDEX demo_reading_at IF EXISTS;

MATCH (n:Demo) DETACH DELETE n;

MATCH (n:Demo) RETURN count(n) AS demo_nodes_remaining;
