/*
 * Saga Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Manage distributed transactions as a sequence of local transactions with compensations.
 */
class OrderSaga {
  run() {
    try { this.reserve(); this.charge(); this.confirm(); }
    catch (e) { console.log("[Saga] failure — compensating"); this.compensate(); }
  }
  reserve() { console.log("[Saga] reserve inventory"); }
  charge() { console.log("[Saga] charge (fail)"); throw new Error("declined"); }
  confirm() { console.log("[Saga] confirm"); }
  compensate() { console.log("[Saga] compensate: release inventory"); }
}
function run(): void { new OrderSaga().run(); }
function main() {
  console.log("=== Saga Demo ===");
  run();
  console.log("=== Done ===");
}
main();
