/**
 * Demonstrates Generic Constraints in TypeScript
 *
 * Key concepts:
 * - extends constraint on type parameters
 * - keyof constraint
 * - Constraining to object shapes
 */

interface HasLength {
  length: number;
}

function logLength<T extends HasLength>(item: T): void {
  console.log(`  length: ${item.length}`);
}

function getProperty<T, K extends keyof T>(obj: T, key: K): T[K] {
  return obj[key];
}

function demonstrateLengthConstraint(): void {
  console.log("--- extends HasLength ---");

  logLength("hello");
  logLength([1, 2, 3]);
  logLength({ length: 10, data: "custom" });
  console.log();
}

function demonstrateKeyofConstraint(): void {
  console.log("--- keyof Constraint ---");

  const user = { name: "Alice", age: 30, active: true };
  console.log(`name: ${getProperty(user, "name")}`);
  console.log(`age: ${getProperty(user, "age")}`);
  console.log();
}

function main(): void {
  console.log("=== Generic Constraints ===\n");
  demonstrateLengthConstraint();
  demonstrateKeyofConstraint();
}

main();
