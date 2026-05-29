/*
 * Mediator Pattern (behavioral)
 * Theme: Notifications and orders
 * Coordinate order status updates between services.
 */
class OrderMediator {
  notify(sender: string, event: string): void {
    if (sender === "Payment" && event === "confirmed") console.log("Notify Warehouse to pack");
    if (sender === "Warehouse" && event === "packed") console.log("Notify Customer via Email");
  }
}
class PaymentService { constructor(private mediator: OrderMediator) {} confirm(): void { console.log("Payment confirmed"); this.mediator.notify("Payment", "confirmed"); } }
class WarehouseService { constructor(private mediator: OrderMediator) {} packed(): void { console.log("Warehouse packed order"); this.mediator.notify("Warehouse", "packed"); } }
function main(): void { console.log("=== Mediator Demo ==="); const m = new OrderMediator(); new PaymentService(m).confirm(); new WarehouseService(m).packed(); console.log("=== Done ==="); }
main();
