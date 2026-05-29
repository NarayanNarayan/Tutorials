/*
 * CircuitBreaker Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Prevent cascading failures by stopping calls to failing dependencies.
 */
class CircuitBreaker {
  constructor(threshold = 2) { this.failures = 0; this.threshold = threshold; this.state = "CLOSED"; }
  call(fn) {
    if (this.state === "OPEN") { console.log("[CircuitBreaker] OPEN"); return "fallback"; }
    try { const r = fn(); this.failures = 0; console.log("[CircuitBreaker] success"); return r; }
    catch (e) { this.failures++; if (this.failures >= this.threshold) { this.state = "OPEN"; console.log("[CircuitBreaker] OPEN"); } throw e; }
  }
}
function run(): void {
  const cb = new CircuitBreaker(2);
  for (let i = 0; i < 3; i++) try { cb.call(() => { throw new Error("down"); }); } catch {}
  cb.call(() => "ok");
}
function main() {
  console.log("=== CircuitBreaker Demo ===");
  run();
  console.log("=== Done ===");
}
main();
