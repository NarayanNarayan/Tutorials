/*
 * TransactionScript Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Organize business logic as procedural scripts, one procedure per use case.
 */
class ProcessOrderScript {
  static run(orderId, amount) {
    console.log(`[TransactionScript] validate order ${orderId}`);
    console.log(`[TransactionScript] charge $${amount}`);
    console.log(`[TransactionScript] send confirmation`);
  }
}
function run(): void { ProcessOrderScript.run(99, 120.5); }
function main() {
  console.log("=== TransactionScript Demo ===");
  run();
  console.log("=== Done ===");
}
main();
