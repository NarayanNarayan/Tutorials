/*
 * MVC Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Separate user interaction (Controller), presentation (View), and data (Model).
 */
class OrderModel { constructor() { this.total=0; } add(v) { this.total+=v; } }
class OrderView { render(t) { console.log(`[View] total=$${t}`); } }
class OrderController { constructor(m,v) { this.m=m; this.v=v; } addItem(x) { this.m.add(x); this.v.render(this.m.total); } }
function run(): void { new OrderController(new OrderModel(), new OrderView()).addItem(25); }
function main() {
  console.log("=== MVC Demo ===");
  run();
  console.log("=== Done ===");
}
main();
