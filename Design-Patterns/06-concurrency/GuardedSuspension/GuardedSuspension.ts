/*
 * GuardedSuspension Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Suspend execution until a condition becomes true, then proceed.
 */
function run(): void {
  const buffer = [];
  console.log("[Consumer] waiting...");
  setTimeout(() => { buffer.push(99); console.log("[Producer] produced 99"); console.log(`[Consumer] got ${buffer.shift()}`); }, 10);
}
function main() {
  console.log("=== GuardedSuspension Demo ===");
  run();
  console.log("=== Done ===");
}
main();
