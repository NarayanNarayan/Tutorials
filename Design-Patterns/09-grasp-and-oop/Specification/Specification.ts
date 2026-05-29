/*
 * Specification Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * Encapsulate business rules as composable predicate objects.
 */
class AgeOver { constructor(n) { this.n = n; } isSatisfiedBy(c) { return c.age >= this.n; } }
class ActiveSpec { isSatisfiedBy(c) { return c.active; } }
function run(): void {
  const rule = c => new AgeOver(18).isSatisfiedBy(c) && new ActiveSpec().isSatisfiedBy(c);
  console.log(`[Spec] Ada eligible=${rule({ name: "Ada", age: 30, active: true })}`);
}
function main() {
  console.log("=== Specification Demo ===");
  run();
  console.log("=== Done ===");
}
main();
