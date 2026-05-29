/*
 * Command Pattern (behavioral)
 * Theme: Notifications and orders
 * Encapsulate order operations as queueable commands.
 */
class OrderService { place(id) { console.log(`Placed order ${id}`); } cancel(id) { console.log(`Cancelled order ${id}`); } }
class PlaceOrder { constructor(service, id) { this.service = service; this.id = id; } execute() { this.service.place(this.id); } }
class CancelOrder { constructor(service, id) { this.service = service; this.id = id; } execute() { this.service.cancel(this.id); } }
function main() { console.log("=== Command Demo ==="); const service = new OrderService(); [new PlaceOrder(service, "A-100"), new CancelOrder(service, "A-099")].forEach((c) => c.execute()); console.log("=== Done ==="); }
main();
