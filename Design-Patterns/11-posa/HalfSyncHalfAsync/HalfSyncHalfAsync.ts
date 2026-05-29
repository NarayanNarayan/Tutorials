/*
 * HalfSyncHalfAsync Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Sync layer accepts requests; async layer processes them to simplify programming model.
 */
function run(): void {
  const q = [];
  const syncStage = req => { console.log(`[Sync] enqueue ${req}`); q.push(req); };
  const asyncStage = () => console.log(`[Async] handle ${q.shift()}`);
  syncStage("event-1"); asyncStage();
}
function main() {
  console.log("=== HalfSyncHalfAsync Demo ===");
  run();
  console.log("=== Done ===");
}
main();
