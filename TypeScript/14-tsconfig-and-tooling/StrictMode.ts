/**
 * Demonstrates Strict Mode Behavior in TypeScript
 *
 * Key concepts:
 * - strictNullChecks: null/undefined handling
 * - noImplicitAny: requiring explicit types
 * - strictFunctionTypes: contravariant parameter checking
 * - noUncheckedIndexedAccess: safe array/object access
 */

function demonstrateNullChecks(name: string | null): string {
  // With strictNullChecks, must narrow before use
  if (name === null) {
    return "Anonymous";
  }
  return name.toUpperCase();
}

function demonstrateExplicitTypes(items: number[]): number {
  // noImplicitAny ensures callback params are typed
  return items.reduce((sum, n) => sum + n, 0);
}

function demonstrateIndexedAccess(data: Record<string, string>, key: string): string | undefined {
  // noUncheckedIndexedAccess: result is string | undefined
  return data[key];
}

function main(): void {
  console.log("=== Strict Mode Examples ===\n");

  console.log("--- strictNullChecks ---");
  console.log(`  name: ${demonstrateNullChecks("alice")}`);
  console.log(`  null: ${demonstrateNullChecks(null)}`);
  console.log();

  console.log("--- noImplicitAny ---");
  console.log(`  sum: ${demonstrateExplicitTypes([1, 2, 3, 4, 5])}`);
  console.log();

  console.log("--- noUncheckedIndexedAccess ---");
  const map = { a: "alpha", b: "beta" };
  console.log(`  data["a"]: ${demonstrateIndexedAccess(map, "a")}`);
  console.log(`  data["z"]: ${demonstrateIndexedAccess(map, "z")}`);
  console.log();
}

main();
