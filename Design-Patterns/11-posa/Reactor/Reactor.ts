/*
 * Reactor Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Demultiplex events synchronously and dispatch to handlers (reactive event loop).
 */
class Reactor {
  constructor() { this.handlers = {}; }
  register(event, fn) { (this.handlers[event] ||= []).push(fn); }
  dispatch(event) {
    console.log(`[Reactor] demux ${event}`);
    (this.handlers[event] || []).forEach(fn => fn());
  }
}
function run(): void {
  const r = new Reactor();
  r.register("read", () => console.log("[Handler] socket readable"));
  r.dispatch("read");
}
function main() {
  console.log("=== Reactor Demo ===");
  run();
  console.log("=== Done ===");
}
main();
