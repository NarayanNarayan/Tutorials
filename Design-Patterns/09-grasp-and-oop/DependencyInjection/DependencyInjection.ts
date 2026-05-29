/*
 * DependencyInjection Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * Supply dependencies from outside rather than creating them inside a class.
 */
class Logger { info(msg) { console.log(`[Logger] ${msg}`); } }
class OrderService { constructor(logger) { this.logger = logger; }
  place(id) { this.logger.info(`placed order ${id}`); } }
function run(): void { new OrderService(new Logger()).place(42); }
function main() {
  console.log("=== DependencyInjection Demo ===");
  run();
  console.log("=== Done ===");
}
main();
