/*
 * Proactor Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Initiate async I/O and notify completion handlers when done.
 */
class Proactor {
  asyncRead(onComplete) {
    console.log("[Proactor] async read started");
    onComplete("payload");
  }
}
function run(): void {
  const p = new Proactor();
  p.asyncRead(d => console.log(`[Handler] read complete: ${d}`));
}
function main() {
  console.log("=== Proactor Demo ===");
  run();
  console.log("=== Done ===");
}
main();
