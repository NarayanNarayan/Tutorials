/*
 * Hexagonal Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Isolate core application logic from external systems via ports and adapters.
 */
class InMemoryAdapter { find(id) { console.log(`[Adapter] find ${id}`); return "Ada"; } }
class ApiService { constructor(port) { this.port = port; }
  handle(id) { console.log(`[API] user=${this.port.find(id)}`); } }
function run(): void { new ApiService(new InMemoryAdapter()).handle(1); }
function main() {
  console.log("=== Hexagonal Demo ===");
  run();
  console.log("=== Done ===");
}
main();
