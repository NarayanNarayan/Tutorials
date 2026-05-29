/**
 * Demonstrates Assertion Functions in TypeScript
 *
 * Key concepts:
 * - asserts condition
 * - asserts value is Type
 * - Narrowing after assertion function calls
 */

function assertDefined<T>(value: T | null | undefined, message?: string): asserts value is T {
  if (value === null || value === undefined) {
    throw new Error(message ?? "Value must be defined");
  }
}

function assertIsString(value: unknown): asserts value is string {
  if (typeof value !== "string") {
    throw new TypeError("Expected string");
  }
}

function processUserName(name: string | null): string {
  assertDefined(name, "User name is required");
  // name is narrowed to string here
  return name.trim().toUpperCase();
}

function parseConfig(input: unknown): { host: string } {
  assertIsString(input);
  // input is narrowed to string here
  return { host: input };
}

function demonstrateAssertDefined(): void {
  console.log("--- assertDefined ---");

  console.log(`processUserName("alice") = ${processUserName("alice")}`);
  try {
    processUserName(null);
  } catch (e) {
    console.log(`  Error: ${(e as Error).message}`);
  }
  console.log();
}

function demonstrateAssertIsString(): void {
  console.log("--- assertIsString ---");

  const config = parseConfig("localhost");
  console.log("config:", JSON.stringify(config));
  console.log();
}

function main(): void {
  console.log("=== Assertion Functions ===\n");
  demonstrateAssertDefined();
  demonstrateAssertIsString();
}

main();
