/*
 * Visitor Pattern (behavioral)
 * Theme: Notifications and orders
 * Apply multiple operations to order event nodes.
 */
interface EventNode { accept(v: EventVisitor): void; }
class CreatedEvent implements EventNode { constructor(public id: string) {} accept(v: EventVisitor): void { v.visitCreated(this); } }
class ShippedEvent implements EventNode { constructor(public id: string) {} accept(v: EventVisitor): void { v.visitShipped(this); } }
interface EventVisitor { visitCreated(e: CreatedEvent): void; visitShipped(e: ShippedEvent): void; }
class LogVisitor implements EventVisitor { visitCreated(e: CreatedEvent): void { console.log(`[log] created ${e.id}`); } visitShipped(e: ShippedEvent): void { console.log(`[log] shipped ${e.id}`); } }
function main(): void { console.log("=== Visitor Demo ==="); const nodes: EventNode[] = [new CreatedEvent("A-300"), new ShippedEvent("A-300")]; const log = new LogVisitor(); nodes.forEach((n) => n.accept(log)); console.log("=== Done ==="); }
main();
