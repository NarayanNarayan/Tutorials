/*
 * MapReduce Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Process large datasets by map (transform) and reduce (aggregate) phases.
 */
function run(): void {
  const words = ["hello", "world", "hello", "map", "reduce", "map"];
  console.log(`[Map] emitted ${words.length} pairs`);
  const counts = words.reduce((m, w) => (m[w] = (m[w] || 0) + 1, m), {});
  console.log("[Reduce]", counts);
}
function main() {
  console.log("=== MapReduce Demo ===");
  run();
  console.log("=== Done ===");
}
main();
