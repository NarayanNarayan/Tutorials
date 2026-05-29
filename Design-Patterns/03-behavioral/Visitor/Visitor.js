/*
 * Visitor Pattern (behavioral)
 * Theme: Notifications and orders
 * Apply multiple operations to order event nodes.
 */
class CreatedEvent { constructor(id) { this.id = id; } accept(v) { v.visitCreated(this); } }
class ShippedEvent { constructor(id) { this.id = id; } accept(v) { v.visitShipped(this); } }
class LogVisitor { visitCreated(e) { console.log(`[log] created ${e.id}`); } visitShipped(e) { console.log(`[log] shipped ${e.id}`); } }
function main() { console.log("=== Visitor Demo ==="); const nodes = [new CreatedEvent("A-300"), new ShippedEvent("A-300")]; const log = new LogVisitor(); nodes.forEach((n) => n.accept(log)); console.log("=== Done ==="); }
main();
