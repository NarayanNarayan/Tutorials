/*
 * ServiceLayer Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Define an application's boundary and set of available operations as a layer of services.
 */
class OrderRepo { save(id, total) { console.log(`[Repo] saved order ${id}`); } }
class Order { constructor(id, items) { this.id=id; this.items=items; } total() { return this.items.reduce((a,b)=>a+b,0); } }
class OrderService { constructor(repo) { this.repo=repo; }
  place(o) { const t=o.total(); console.log(`[ServiceLayer] place ${o.id} total=${t}`); this.repo.save(o.id,t); } }
function run(): void { new OrderService(new OrderRepo()).place(new Order(10,[9.5,4.0])); }
function main() {
  console.log("=== ServiceLayer Demo ===");
  run();
  console.log("=== Done ===");
}
main();
