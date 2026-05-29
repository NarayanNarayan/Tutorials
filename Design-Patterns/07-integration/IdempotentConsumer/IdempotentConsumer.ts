/*
 * IdempotentConsumer Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Process the same message multiple times without duplicate side effects.
 */
class IdempotentConsumer {
  constructor() { this.seen = new Set(); }
  handle(msgId, body) {
    if (this.seen.has(msgId)) { console.log(`[Consumer] duplicate ${msgId} — skip`); return; }
    this.seen.add(msgId); console.log(`[Consumer] processed ${msgId}: ${body}`);
  }
}
function run(): void { const c = new IdempotentConsumer(); c.handle("m-1", "pay"); c.handle("m-1", "pay"); }
function main() {
  console.log("=== IdempotentConsumer Demo ===");
  run();
  console.log("=== Done ===");
}
main();
