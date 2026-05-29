/*
 * Microservices Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Structure an application as a collection of loosely coupled, independently deployable services.
 */
class OrdersService { static create(id) { return { orderId: id, status: "created" }; } }
class InventoryService { static reserve(sku) { return { sku, reserved: true }; } }
function run(): void {
  console.log("[HTTP] POST /orders", OrdersService.create(1));
  console.log("[HTTP] POST /inventory", InventoryService.reserve("WIDGET"));
}
function main() {
  console.log("=== Microservices Demo ===");
  run();
  console.log("=== Done ===");
}
main();
