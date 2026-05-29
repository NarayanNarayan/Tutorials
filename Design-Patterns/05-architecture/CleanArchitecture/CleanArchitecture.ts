/*
 * CleanArchitecture Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Dependency rule: source code dependencies point inward toward entities.
 */
class OrderGateway { save(o) { console.log(`[Gateway] persisted order ${o.id}`); } }
class PlaceOrderUseCase { constructor(gw) { this.gw = gw; }
  execute(id) { console.log(`[UseCase] place order ${id}`); this.gw.save({ id }); } }
function run(): void { new PlaceOrderUseCase({ save(o) { console.log(`[Gateway] persisted ${o.id}`); } }).execute(5); }
function main() {
  console.log("=== CleanArchitecture Demo ===");
  run();
  console.log("=== Done ===");
}
main();
