/**
 * Demonstrates Default Type Parameters in TypeScript
 *
 * Key concepts:
 * - Default values for generic type parameters
 * - Partial specification of type arguments
 */

interface ApiResponse<T = unknown> {
  status: number;
  data: T;
  timestamp: string;
}

class Container<T = string> {
  constructor(private value: T) {}

  getValue(): T {
    return this.value;
  }
}

function createResponse<T = null>(data: T): ApiResponse<T> {
  return {
    status: 200,
    data,
    timestamp: new Date().toISOString(),
  };
}

function demonstrateDefaultOnInterface(): void {
  console.log("--- Default on Interface ---");

  const generic: ApiResponse = { status: 200, data: null, timestamp: "" };
  const typed: ApiResponse<{ id: number }> = {
    status: 200,
    data: { id: 1 },
    timestamp: new Date().toISOString(),
  };

  console.log("generic data type: unknown");
  console.log("typed data:", JSON.stringify(typed.data));
  console.log();
}

function demonstrateDefaultOnClass(): void {
  console.log("--- Default on Class ---");

  const stringContainer = new Container("hello");
  const numberContainer = new Container(42);

  console.log(`string: ${stringContainer.getValue()}`);
  console.log(`number: ${numberContainer.getValue()}`);
  console.log();
}

function main(): void {
  console.log("=== Generic Defaults ===\n");
  demonstrateDefaultOnInterface();
  demonstrateDefaultOnClass();
  console.log("createResponse(null):", JSON.stringify(createResponse(null)));
}

main();
