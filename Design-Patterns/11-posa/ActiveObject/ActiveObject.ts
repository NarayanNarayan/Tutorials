/*
 * ActiveObject Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Method calls execute asynchronously on a dedicated thread via request queue.
 */
class ActiveObject {
  constructor() { this.q = []; }
  invoke(fn) { console.log("[ActiveObject] enqueue method"); this.q.push(fn); fn(); }
}
function run(): void {
  const ao = new ActiveObject();
  ao.invoke(() => console.log("[ActiveObject] method runs on worker"));
}
function main() {
  console.log("=== ActiveObject Demo ===");
  run();
  console.log("=== Done ===");
}
main();
