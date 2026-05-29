/*
 * RealtimePush Pattern (08-frontend)
 * Theme: UI state and data flow
 * Server pushes updates to clients without polling.
 */
class EventStream {
  constructor() { this.subs = []; }
  subscribe(fn) { this.subs.push(fn); }
  push(event) {
    console.log(`[Stream] push`, event);
    this.subs.forEach(fn => fn(event));
  }
}
function run(): void {
  const s = new EventStream();
  s.subscribe(e => console.log(`[Client] SSE received ${e.type}`));
  s.push({ type: "price_update", value: 42.5 });
}
function main() {
  console.log("=== RealtimePush Demo ===");
  run();
  console.log("=== Done ===");
}
main();
