/*
 * LayeredArchitecture Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Organize code into horizontal layers with strict dependency direction.
 */
class DataLayer { getUser(i) { return `user-${i}`; } }
class ServiceLayer { constructor(d) { this.data = d; } greet(i) { return `Hello, ${this.data.getUser(i)}`; } }
class PresentationLayer { constructor(s) { this.svc = s; } show(i) { console.log(`[Presentation] ${this.svc.greet(i)}`); } }
function run(): void { new PresentationLayer(new ServiceLayer(new DataLayer())).show(1); }
function main() {
  console.log("=== LayeredArchitecture Demo ===");
  run();
  console.log("=== Done ===");
}
main();
