/**
 * Demonstrates Type Aliases in TypeScript
 *
 * Key concepts:
 * - type vs interface
 * - Union types with type aliases
 * - Intersection types with type aliases
 * - When to use type vs interface
 */

type Point = {
  x: number;
  y: number;
};

type ID = string | number;

type Callback = (data: string) => void;

type Result<T> = { success: true; data: T } | { success: false; error: string };

function demonstrateTypeAlias(): void {
  console.log("--- Type Alias for Objects ---");

  const origin: Point = { x: 0, y: 0 };
  console.log("origin:", JSON.stringify(origin));
  console.log();
}

function demonstrateUnionAlias(): void {
  console.log("--- Union Type Alias ---");

  const id1: ID = "abc-123";
  const id2: ID = 42;
  console.log(`id1: ${id1}, id2: ${id2}`);
  console.log();
}

function demonstrateResultType(): void {
  console.log("--- Discriminated Result Type ---");

  function fetchData(shouldFail: boolean): Result<string> {
    if (shouldFail) {
      return { success: false, error: "Network error" };
    }
    return { success: true, data: "payload" };
  }

  const ok = fetchData(false);
  const fail = fetchData(true);

  if (ok.success) {
    console.log("data:", ok.data);
  }
  if (!fail.success) {
    console.log("error:", fail.error);
  }
  console.log();
}

function main(): void {
  console.log("=== Type Aliases ===\n");
  demonstrateTypeAlias();
  demonstrateUnionAlias();
  demonstrateResultType();
}

main();
