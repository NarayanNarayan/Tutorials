/*
 * Bulkhead Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Isolate resources so failure in one pool does not exhaust all resources.
 */
class Pool {
  constructor(name, limit) { this.name = name; this.limit = limit; this.inUse = 0; }
  acquire() {
    if (this.inUse >= this.limit) { console.log(`[Bulkhead] ${this.name} pool full`); return false; }
    this.inUse++; console.log(`[Bulkhead] ${this.name} acquired (${this.inUse}/${this.limit})`); return true;
  }
  release() { this.inUse--; }
}
function run(): void {
  const critical = new Pool("critical", 2);
  critical.acquire(); critical.acquire(); critical.acquire();
}
function main() {
  console.log("=== Bulkhead Demo ===");
  run();
  console.log("=== Done ===");
}
main();
