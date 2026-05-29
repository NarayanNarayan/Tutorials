/*
 * Mediator Pattern (behavioral)
 * Theme: Notifications and orders
 * Coordinate order status updates between services.
 */
class OrderMediator {
  notify(sender, event) { if (sender === "Payment" && event === "confirmed") console.log("Notify Warehouse to pack"); if (sender === "Warehouse" && event === "packed") console.log("Notify Customer via Email"); }
}
class PaymentService { constructor(mediator) { this.mediator = mediator; } confirm() { console.log("Payment confirmed"); this.mediator.notify("Payment", "confirmed"); } }
class WarehouseService { constructor(mediator) { this.mediator = mediator; } packed() { console.log("Warehouse packed order"); this.mediator.notify("Warehouse", "packed"); } }
function main() { console.log("=== Mediator Demo ==="); const m = new OrderMediator(); new PaymentService(m).confirm(); new WarehouseService(m).packed(); console.log("=== Done ==="); }
main();
