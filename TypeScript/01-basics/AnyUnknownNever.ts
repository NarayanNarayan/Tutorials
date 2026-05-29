/**
 * Demonstrates any, unknown, and never in TypeScript
 *
 * Key concepts:
 * - any: disables type checking (escape hatch)
 * - unknown: type-safe top type — must narrow before use
 * - never: bottom type — values that never occur
 */

function demonstrateAny(): void {
  console.log("--- any ---");

  let value: any = "hello";
  value = 42;
  value = { nested: true };
  // No compile error — any accepts anything
  console.log("any value:", value);
  console.log();
}

function demonstrateUnknown(): void {
  console.log("--- unknown ---");

  function processValue(input: unknown): string {
    if (typeof input === "string") {
      return input.toUpperCase();
    }
    if (typeof input === "number") {
      return input.toFixed(2);
    }
    return "unknown type";
  }

  console.log(processValue("hello"));
  console.log(processValue(3.14159));
  console.log(processValue(true));
  console.log();
}

function demonstrateNever(): void {
  console.log("--- never ---");

  function assertNever(x: never): never {
    throw new Error(`Unexpected value: ${x}`);
  }

  type Shape = "circle" | "square";

  function area(shape: Shape): number {
    switch (shape) {
      case "circle":
        return Math.PI;
      case "square":
        return 1;
      default:
        return assertNever(shape); // exhaustiveness check
    }
  }

  console.log(`circle area: ${area("circle")}`);
  console.log(`square area: ${area("square")}`);
  console.log();
}

function main(): void {
  console.log("=== any, unknown, never ===\n");
  demonstrateAny();
  demonstrateUnknown();
  demonstrateNever();
}

main();
