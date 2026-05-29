/*
 * Outbox Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Reliably publish events by writing them to an outbox table in the same DB transaction.
 */
const Db = { orders: [], outbox: [], txSave(id) { this.orders.push(id); this.outbox.push({ type: "OrderCreated", id }); console.log(`[DB] order ${id} + outbox`); } };
const Publisher = { drain() { while (Db.outbox.length) { const e = Db.outbox.shift(); console.log(`[Publisher] sent ${e.type} id=${e.id}`); } } };
function run(): void { Db.txSave(10); Publisher.drain(); }
function main() {
  console.log("=== Outbox Demo ===");
  run();
  console.log("=== Done ===");
}
main();
