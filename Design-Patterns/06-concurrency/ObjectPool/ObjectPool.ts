/*
 * ObjectPool Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Reuse expensive objects instead of creating and destroying them repeatedly.
 */
class Connection { static id = 0; constructor() { this.id = ++Connection.id; console.log(`[Pool] created ${this.id}`); } }
class ObjectPool {
  constructor(size) { this.free = Array.from({ length: size }, () => new Connection()); }
  acquire() { const c = this.free.pop(); console.log(`[Pool] acquire ${c.id}`); return c; }
  release(c) { this.free.push(c); console.log(`[Pool] release ${c.id}`); }
}
function run(): void { const p = new ObjectPool(2); const c = p.acquire(); p.release(c); p.acquire(); }
function main() {
  console.log("=== ObjectPool Demo ===");
  run();
  console.log("=== Done ===");
}
main();
