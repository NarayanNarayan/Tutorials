/*
 * DatabasePerService Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Each microservice owns its private database; no direct cross-service DB access.
 */
const OrdersDb = { save(id) { console.log(`[OrdersDB] saved ${id}`); } };
const InventoryDb = { reserve(sku) { console.log(`[InventoryDB] reserved ${sku}`); } };
function run(): void { OrdersDb.save(1); InventoryDb.reserve("WIDGET"); }
function main() {
  console.log("=== DatabasePerService Demo ===");
  run();
  console.log("=== Done ===");
}
main();
