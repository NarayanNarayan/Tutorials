/*
 * NullObject Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * Use a no-op object instead of null checks.
 */
class Logger { info(msg) { console.log(`[Logger] ${msg}`); } }
class NullLogger { info(msg) {} }
function greet(logger, name) { logger.info(`hello ${name}`); console.log(`[App] greeted ${name}`); }
function run(): void { greet(new NullLogger(), "Ada"); greet(new Logger(), "Lin"); }
function main() {
  console.log("=== NullObject Demo ===");
  run();
  console.log("=== Done ===");
}
main();
