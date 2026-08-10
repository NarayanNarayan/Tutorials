// SET and REMOVE
// Updating properties and labels on existing nodes and relationships.
//
// Writes: everything here carries the :Demo label and is deleted at the end.

// ---------------------------------------------------------------------------
// Setup
// ---------------------------------------------------------------------------
CREATE (:Demo:Employee {name: 'Ada',   department: 'Engineering', salary: 95000, level: 3}),
       (:Demo:Employee {name: 'Grace', department: 'Engineering', salary: 105000, level: 4}),
       (:Demo:Employee {name: 'Alan',  department: 'Research',    salary: 88000, level: 3}),
       (:Demo:Employee {name: 'Edsger',department: 'Research',    salary: 99000, level: 4}),
       (:Demo:Employee {name: 'Barbara', department: 'Engineering', salary: 112000, level: 5});

MATCH (a:Demo {name: 'Grace'}), (b:Demo {name: 'Ada'})
CREATE (a)-[:MANAGES {since: date('2022-01-01')}]->(b);

MATCH (a:Demo {name: 'Barbara'}), (b:Demo {name: 'Grace'})
CREATE (a)-[:MANAGES {since: date('2021-06-01')}]->(b);

// ---------------------------------------------------------------------------
// SET a single property
// ---------------------------------------------------------------------------

// Example 1: Set one property on one node
MATCH (e:Demo:Employee {name: 'Ada'})
SET e.title = 'Senior Engineer'
RETURN e.name, e.title;

// Example 2: Set several properties in one SET, comma separated
MATCH (e:Demo:Employee {name: 'Alan'})
SET e.title = 'Research Lead',
    e.remote = true,
    e.startedAt = date('2019-03-01')
RETURN properties(e) AS employee;

// Example 3: Set from an expression referencing the current value
MATCH (e:Demo:Employee)
WHERE e.department = 'Engineering'
SET e.salary = round(e.salary * 1.05)
RETURN e.name, e.salary
ORDER BY e.name;

// Example 4: Set on every matched row - SET has no LIMIT, so the WHERE is the
// only thing standing between you and updating the whole label.
MATCH (e:Demo:Employee)
SET e.reviewedOn = date('2024-06-30')
RETURN count(e) AS rows_updated;

// ---------------------------------------------------------------------------
// SET with a map: = replaces, += merges
// ---------------------------------------------------------------------------

// Example 5: += merges. Keys not mentioned are preserved.
MATCH (e:Demo:Employee {name: 'Grace'})
SET e += {title: 'Principal Engineer', remote: false}
RETURN properties(e) AS after_merge;

// Example 6: = REPLACES the entire property map. Everything else is gone.
MATCH (e:Demo:Employee {name: 'Edsger'})
SET e = {name: 'Edsger', department: 'Research'}
RETURN properties(e) AS after_replace;   // salary, level, reviewedOn all gone

// Example 7: Copy the property map from one node to another
MATCH (source:Demo:Employee {name: 'Barbara'})
MATCH (target:Demo:Employee {name: 'Edsger'})
SET target += source { .department, .level, .salary }
RETURN target.name, properties(target) AS after_copy;

// Example 8: SET from a parameter map (the driver-friendly form)
WITH {title: 'Distinguished Engineer', remote: true} AS updates
MATCH (e:Demo:Employee {name: 'Barbara'})
SET e += updates
RETURN e.name, e.title, e.remote;

// ---------------------------------------------------------------------------
// SET on relationships
// ---------------------------------------------------------------------------

// Example 9: Relationship properties behave exactly like node properties
MATCH (:Demo)-[r:MANAGES]->(:Demo {name: 'Ada'})
SET r.dottedLine = false, r.reviewCycle = 'H1'
RETURN properties(r) AS relationship;

// Example 10: Update every relationship of a type
MATCH ()-[r:MANAGES]->()
SET r.verified = true
RETURN count(r) AS relationships_updated;

// ---------------------------------------------------------------------------
// SET labels
// ---------------------------------------------------------------------------

// Example 11: Add a label
MATCH (e:Demo:Employee)
WHERE e.level >= 4
SET e:Senior
RETURN e.name, labels(e) AS labels
ORDER BY e.name;

// Example 12: Add several labels at once
MATCH (e:Demo:Employee {name: 'Barbara'})
SET e:Manager:Executive
RETURN e.name, labels(e) AS labels;

// Example 13: Labels are a set - adding one twice is a no-op, not an error
MATCH (e:Demo:Employee {name: 'Barbara'})
SET e:Manager
RETURN labels(e) AS unchanged;

// ---------------------------------------------------------------------------
// REMOVE
// ---------------------------------------------------------------------------

// Example 14: Remove a property
MATCH (e:Demo:Employee {name: 'Ada'})
REMOVE e.reviewedOn
RETURN keys(e) AS remaining_keys;

// Example 15: Remove several properties
MATCH (e:Demo:Employee {name: 'Alan'})
REMOVE e.remote, e.startedAt
RETURN keys(e) AS remaining_keys;

// Example 16: Remove a label
MATCH (e:Demo:Employee {name: 'Barbara'})
REMOVE e:Executive
RETURN labels(e) AS labels;

// Example 17: Remove a property and a label in one clause
MATCH (e:Demo:Employee {name: 'Grace'})
REMOVE e:Senior, e.remote
RETURN e.name, labels(e) AS labels, keys(e) AS keys;

// Example 18: SET x = null is equivalent to REMOVE x. Useful when the value
// is computed and might be null anyway.
MATCH (e:Demo:Employee {name: 'Alan'})
SET e.title = null
RETURN keys(e) AS keys_after;

// Example 19: Removing a property that is not there is a no-op, not an error
MATCH (e:Demo:Employee {name: 'Alan'})
REMOVE e.neverExisted
RETURN 'no error' AS result;

// ---------------------------------------------------------------------------
// Conditional updates
// ---------------------------------------------------------------------------
// Cypher has no IF statement. Conditional writes are expressed with a WHERE
// that filters rows before the write, with CASE inside the value, or with
// FOREACH over a list that is empty when the condition is false.

// Example 20: Filter first - the ordinary way
MATCH (e:Demo:Employee)
WHERE e.salary > 100000
SET e.bracket = 'upper'
RETURN e.name, e.salary, e.bracket
ORDER BY e.name;

// Example 21: CASE inside the value - writes to every matched row, but the
// value depends on the row.
MATCH (e:Demo:Employee)
SET e.bracket = CASE
                  WHEN e.salary >= 110000 THEN 'upper'
                  WHEN e.salary >= 95000  THEN 'middle'
                  ELSE 'entry'
                END
RETURN e.name, e.salary, e.bracket
ORDER BY e.salary DESC;

// Example 22: The FOREACH trick - iterate a list that has one element when the
// condition holds and zero when it does not. See Foreach.cypher for detail.
MATCH (e:Demo:Employee)
FOREACH (_ IN CASE WHEN e.level >= 5 THEN [1] ELSE [] END |
  SET e.executiveTrack = true
);

MATCH (e:Demo:Employee)
RETURN e.name, e.level, e.executiveTrack
ORDER BY e.name;

// ---------------------------------------------------------------------------
// Counting what changed
// ---------------------------------------------------------------------------

// Example 23: The query summary reports propertiesSet, labelsAdded, and so on.
// To surface counts in the result itself, return them.
MATCH (e:Demo:Employee)
WHERE e.department = 'Research'
SET e.audited = true
RETURN count(e) AS nodes_audited, collect(e.name) AS names;

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
MATCH (n:Demo) DETACH DELETE n;

MATCH (n:Demo) RETURN count(n) AS demo_nodes_remaining;
