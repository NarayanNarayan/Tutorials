/*
 * StranglerFig Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Incrementally replace legacy system by routing traffic to new implementation.
 */
class Router {
  constructor(newPct) { this.newPct = newPct; this.i = 0; }
  handle(req) {
    const impl = this.i++ % 3 === 0 ? "NEW" : "LEGACY";
    console.log(`[Strangler] ${req} -> ${impl} implementation`);
  }
}
function run(): void { const r = new Router(30); r.handle("/checkout"); r.handle("/checkout"); }
function main() {
  console.log("=== StranglerFig Demo ===");
  run();
  console.log("=== Done ===");
}
main();
