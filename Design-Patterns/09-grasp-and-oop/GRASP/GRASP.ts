/*
 * GRASP Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * General Responsibility Assignment Software Patterns — guidelines for assigning OOP responsibilities.
 */
class Order {
  constructor(lines) { this.lines = lines; }
  total() { return this.lines.reduce((s, [p, q]) => s + p * q, 0); }
}
class OrderController { checkout(order) { console.log(`[Controller] checkout total=$${order.total()}`); } }
function run(): void { new OrderController().checkout(new Order([[10, 2], [5, 1]])); }
function main() {
  console.log("=== GRASP Demo ===");
  run();
  console.log("=== Done ===");
}
main();
