/*
 * LazyLoad Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Delay loading of associated data until it is actually accessed.
 */
class OrderLinesProxy {
  constructor(oid) { this.oid = oid; this.lines = null; this.loaded = false; }
  getLines() {
    if (!this.loaded) { this.lines = [`item-${this.oid}-A`, `item-${this.oid}-B`]; this.loaded = true;
      console.log(`[LazyLoad] loaded lines for order ${this.oid}`); }
    return this.lines;
  }
}
function run(): void {
  const p = new OrderLinesProxy(42);
  console.log("[LazyLoad] proxy created");
  console.log(`Count: ${p.getLines().length}`);
}
function main() {
  console.log("=== LazyLoad Demo ===");
  run();
  console.log("=== Done ===");
}
main();
