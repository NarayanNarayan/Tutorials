/**
 * Demonstrates Generic Functions in TypeScript
 *
 * Key concepts:
 * - Type parameters <T>
 * - Generic functions preserve type information
 * - Multiple type parameters
 */

function identity<T>(value: T): T {
  return value;
}

function firstElement<T>(arr: T[]): T | undefined {
  return arr[0];
}

function pair<T, U>(first: T, second: U): [T, U] {
  return [first, second];
}

function demonstrateIdentity(): void {
  console.log("--- Generic Identity ---");

  console.log(`identity(42) = ${identity(42)}`);
  console.log(`identity("hello") = ${identity("hello")}`);
  console.log();
}

function demonstrateArrayGeneric(): void {
  console.log("--- Generic Array Functions ---");

  console.log(`firstElement([1, 2, 3]) = ${firstElement([1, 2, 3])}`);
  console.log(`firstElement(["a", "b"]) = ${firstElement(["a", "b"])}`);
  console.log();
}

function demonstrateMultipleTypeParams(): void {
  console.log("--- Multiple Type Parameters ---");

  const p = pair("name", 42);
  console.log(`pair("name", 42) = [${p[0]}, ${p[1]}]`);
  console.log();
}

function main(): void {
  console.log("=== Generic Functions ===\n");
  demonstrateIdentity();
  demonstrateArrayGeneric();
  demonstrateMultipleTypeParams();
}

main();
