// Relational to Graph
// Translating a normalized SQL schema into a property graph, one rule at a
// time, using a small e-commerce schema as the worked example.
//
// Requires: nothing - this file builds its own data
// Writes: scratch nodes carry the :Demo label and are deleted at the end.
//
// The source schema
// -----------------
//   customers(id PK, name, email, country)
//   products(id PK, name, price, category_id FK)
//   categories(id PK, name, parent_id FK)
//   orders(id PK, customer_id FK, placed_at, status)
//   order_lines(order_id FK, product_id FK, quantity, unit_price)   -- join table
//
// The translation rules
// ---------------------
//   1. table row            -> node, table name -> label
//   2. column               -> property
//   3. foreign key          -> relationship (drop the key column)
//   4. join table, no extra columns    -> a relationship
//   5. join table, extra columns       -> a node, or a relationship with
//                                         properties (see rule 5 below)
//   6. lookup/enum table    -> a node if you traverse to it, else a property
//   7. self-referencing FK  -> a relationship to the same label

// ---------------------------------------------------------------------------
// Rule 1 and 2: rows become nodes, columns become properties
// ---------------------------------------------------------------------------

// Example 1: customers. The primary key survives as a property because
// external systems still refer to it - but it is no longer how rows join.
UNWIND [
  {id: 1, name: 'Ada Lovelace',   email: 'ada@example.com',   country: 'UK'},
  {id: 2, name: 'Alan Turing',    email: 'alan@example.com',  country: 'UK'},
  {id: 3, name: 'Grace Hopper',   email: 'grace@example.com', country: 'USA'},
  {id: 4, name: 'Edsger Dijkstra',email: 'edsger@example.com',country: 'NL'}
] AS row
CREATE (c:Demo:Customer)
  SET c = row;

// `SET c = row` copies the whole map in one go, which is the tidiest way to
// load a row. It replaces *properties* only - labels are set by the CREATE and
// are unaffected, because labels are not properties.
MATCH (c:Demo:Customer) RETURN c.id AS id, c.name AS name, c.country AS country ORDER BY id;

// Example 2: categories, including the self-referencing parent_id (rule 7).
UNWIND [
  {id: 10, name: 'Books',     parent: null},
  {id: 11, name: 'Computing', parent: 10},
  {id: 12, name: 'Fiction',   parent: 10},
  {id: 20, name: 'Hardware',  parent: null},
  {id: 21, name: 'Keyboards', parent: 20}
] AS row
CREATE (c:Demo:Category {id: row.id, name: row.name, parentId: row.parent});

// The FK becomes a relationship, and then the column goes away.
MATCH (child:Demo:Category), (parent:Demo:Category)
WHERE child.parentId = parent.id
CREATE (child)-[:IN_CATEGORY]->(parent);

MATCH (c:Demo:Category) REMOVE c.parentId;

MATCH (child:Demo:Category)-[:IN_CATEGORY]->(parent:Demo:Category)
RETURN child.name AS child, parent.name AS parent ORDER BY parent, child;

// Example 3: products, with the category FK resolved at creation time.
UNWIND [
  {id: 100, name: 'Graph Databases',   price: 39.99, category: 11},
  {id: 101, name: 'The Pragmatic Programmer', price: 44.50, category: 11},
  {id: 102, name: 'Dune',              price: 12.99, category: 12},
  {id: 200, name: 'Mechanical Keyboard', price: 129.00, category: 21},
  {id: 201, name: 'Ergonomic Keyboard',  price: 89.00,  category: 21}
] AS row
CREATE (p:Demo:Product {id: row.id, name: row.name, price: row.price})
WITH p, row
MATCH (c:Demo:Category {id: row.category})
CREATE (p)-[:IN_CATEGORY]->(c);

// ---------------------------------------------------------------------------
// Rule 3: a foreign key becomes a relationship - and the column disappears
// ---------------------------------------------------------------------------
// This is the rule people skip. Keeping `customer_id` on the order node *and*
// adding the relationship means two sources of truth that will drift.

// Example 4: orders. customer_id becomes -[:PLACED]-> and is not stored.
UNWIND [
  {id: 1000, customer: 1, placedAt: datetime('2024-01-15T10:30:00Z'), status: 'SHIPPED'},
  {id: 1001, customer: 1, placedAt: datetime('2024-02-03T14:05:00Z'), status: 'SHIPPED'},
  {id: 1002, customer: 2, placedAt: datetime('2024-02-11T09:12:00Z'), status: 'PENDING'},
  {id: 1003, customer: 3, placedAt: datetime('2024-03-01T16:45:00Z'), status: 'SHIPPED'},
  {id: 1004, customer: 4, placedAt: datetime('2024-03-22T11:00:00Z'), status: 'CANCELLED'}
] AS row
MATCH (c:Demo:Customer {id: row.customer})
CREATE (c)-[:PLACED]->(o:Demo:Order {
  id: row.id, placedAt: row.placedAt, status: row.status
});

// Example 5: the join that needed an index and a JOIN clause in SQL
//   SELECT c.name, o.id FROM customers c JOIN orders o ON o.customer_id = c.id
// is now a traversal with no join at all.
MATCH (c:Demo:Customer)-[:PLACED]->(o:Demo:Order)
RETURN c.name AS customer, collect(o.id) AS orders
ORDER BY customer;

// ---------------------------------------------------------------------------
// Rule 4 and 5: join tables
// ---------------------------------------------------------------------------
// A join table with no extra columns is *only* a relationship - it has no
// business meaning of its own and should leave no node behind.
//
// order_lines has extra columns (quantity, unit_price), so there is a choice:
//   (a) a relationship with properties  - simpler, fewer hops
//   (b) a node                          - when the line itself is an entity
//                                         (returns, shipments, serial numbers)
// Prefer (a) until something needs to point *at* the line.

// Example 6: option (a) - the line as a relationship with properties.
UNWIND [
  {order: 1000, product: 100, qty: 1, unitPrice: 39.99},
  {order: 1000, product: 102, qty: 2, unitPrice: 12.99},
  {order: 1001, product: 200, qty: 1, unitPrice: 129.00},
  {order: 1002, product: 101, qty: 1, unitPrice: 44.50},
  {order: 1002, product: 102, qty: 3, unitPrice: 12.99},
  {order: 1003, product: 201, qty: 2, unitPrice: 89.00},
  {order: 1004, product: 100, qty: 1, unitPrice: 39.99}
] AS row
MATCH (o:Demo:Order {id: row.order})
MATCH (p:Demo:Product {id: row.product})
CREATE (o)-[:CONTAINS {quantity: row.qty, unitPrice: row.unitPrice}]->(p);

// The classic three-table join is now one pattern.
MATCH (c:Demo:Customer)-[:PLACED]->(o:Demo:Order)-[line:CONTAINS]->(p:Demo:Product)
RETURN c.name AS customer, o.id AS order, p.name AS product,
       line.quantity AS qty, line.quantity * line.unitPrice AS line_total
ORDER BY order, product;

// Example 7: option (b) - the same line reified, for when a line needs its own
// identity (a return, a partial shipment, a serial number).
MATCH (o:Demo:Order {id: 1000})-[line:CONTAINS]->(p:Demo:Product)
CREATE (l:Demo:OrderLine {
  quantity: line.quantity, unitPrice: line.unitPrice
})
CREATE (o)-[:HAS_LINE]->(l)
CREATE (l)-[:OF_PRODUCT]->(p);

// Now a single line can be pointed at - here, one of them is returned. With
// option (a) there was nothing for the return to attach to.
MATCH (:Demo:Order {id: 1000})-[:HAS_LINE]->(l:Demo:OrderLine)-[:OF_PRODUCT]->(p:Demo:Product {name: 'Dune'})
CREATE (l)-[:WAS_RETURNED]->(:Demo:Return {id: 1, at: date('2024-01-28'), reason: 'damaged'});

MATCH (o:Demo:Order {id: 1000})-[:HAS_LINE]->(l:Demo:OrderLine)-[:OF_PRODUCT]->(p:Demo:Product)
OPTIONAL MATCH (l)-[:WAS_RETURNED]->(ret:Demo:Return)
RETURN o.id AS order, p.name AS product, l.quantity AS qty,
       ret.reason AS returned_because;

// ---------------------------------------------------------------------------
// Rule 6: lookup tables
// ---------------------------------------------------------------------------
// `status` is a small enum. As a property it filters with an index; as a node
// it would be one of the densest nodes in the graph - every order pointing at
// five values. Keep it a property unless you need to hang data off the status.

// Example 8: status as a property, filtered with an index.
CREATE INDEX demo_order_status IF NOT EXISTS FOR (o:Demo) ON (o.status);

MATCH (o:Demo:Order)
WHERE o.status = 'SHIPPED'
RETURN count(o) AS shipped_orders;

// Example 9: country, on the other hand, is worth a node - customers are
// grouped by it and you may later attach tax rules or regions to it.
MATCH (c:Demo:Customer)
MERGE (country:Demo:Country {code: c.country})
CREATE (c)-[:LOCATED_IN]->(country);

MATCH (c:Demo:Customer) REMOVE c.country;

MATCH (c:Demo:Customer)-[:LOCATED_IN]->(country:Demo:Country)
RETURN country.code AS country, collect(c.name) AS customers
ORDER BY country;

// ---------------------------------------------------------------------------
// What the translation buys you
// ---------------------------------------------------------------------------

// Example 10: "customers who bought what Ada bought" - a self-join over
// order_lines twice in SQL, a four-hop pattern here.
MATCH (ada:Demo:Customer {name: 'Ada Lovelace'})
      -[:PLACED]->(:Demo:Order)-[:CONTAINS]->(p:Demo:Product)
      <-[:CONTAINS]-(:Demo:Order)<-[:PLACED]-(other:Demo:Customer)
WHERE other <> ada
RETURN other.name AS also_bought, collect(DISTINCT p.name) AS shared_products;

// Example 11: category is a hierarchy, so "everything under Books" is a
// variable-length traversal - the recursive CTE that SQL makes you write.
MATCH (p:Demo:Product)-[:IN_CATEGORY]->(:Demo:Category)-[:IN_CATEGORY*0..]->(top:Demo:Category {name: 'Books'})
RETURN top.name AS top_category, collect(p.name) AS products;

// Example 12: revenue per category, aggregating across the traversal.
MATCH (o:Demo:Order)-[line:CONTAINS]->(p:Demo:Product)-[:IN_CATEGORY]->(c:Demo:Category)
WHERE o.status = 'SHIPPED'
RETURN c.name AS category,
       sum(line.quantity) AS units,
       round(sum(line.quantity * line.unitPrice), 2) AS revenue
ORDER BY revenue DESC;

// ---------------------------------------------------------------------------
// Constraints replace the schema you left behind
// ---------------------------------------------------------------------------
// A graph has no DDL enforcing the old primary and foreign keys. Uniqueness
// constraints restore the PK guarantee; the relationship *is* the FK, so
// referential integrity comes free - you cannot point at a node that is not
// there, and DETACH DELETE cannot leave a dangling edge.

// Example 13: the PK constraints this schema would need in production.
//   CREATE CONSTRAINT customer_id FOR (c:Customer) REQUIRE c.id IS UNIQUE;
//   CREATE CONSTRAINT order_id    FOR (o:Order)    REQUIRE o.id IS UNIQUE;
//   CREATE CONSTRAINT product_id  FOR (p:Product)  REQUIRE p.id IS UNIQUE;
SHOW CONSTRAINTS YIELD name, labelsOrTypes, properties, type
RETURN name, labelsOrTypes, properties, type
ORDER BY name;

// ---------------------------------------------------------------------------
// Verify
// ---------------------------------------------------------------------------
MATCH (n:Demo)
RETURN labels(n) AS labels, count(*) AS nodes
ORDER BY nodes DESC;

MATCH (:Demo)-[r]->(:Demo)
RETURN type(r) AS rel_type, count(*) AS count
ORDER BY count DESC;

// ---------------------------------------------------------------------------
// Clean up
// ---------------------------------------------------------------------------
DROP INDEX demo_order_status IF EXISTS;

MATCH (n:Demo) DETACH DELETE n;

MATCH (n:Demo) RETURN count(n) AS demo_nodes_remaining;
