/**
 * Demonstrates Function Types in TypeScript
 *
 * Key concepts:
 * - Function type expressions
 * - Call signatures in interfaces
 * - Higher-order functions
 */

type MathOperation = (a: number, b: number) => number;

interface SearchFn {
  (query: string, limit?: number): string[];
}

const add: MathOperation = (a, b) => a + b;
const subtract: MathOperation = (a, b) => a - b;

function applyOperation(a: number, b: number, op: MathOperation): number {
  return op(a, b);
}

const search: SearchFn = (query, limit = 10) => {
  return Array.from({ length: Math.min(limit, 3) }, (_, i) => `${query}-${i + 1}`);
};

function demonstrateFunctionTypeAlias(): void {
  console.log("--- Function Type Alias ---");

  console.log(`add(10, 5) = ${add(10, 5)}`);
  console.log(`subtract(10, 5) = ${subtract(10, 5)}`);
  console.log(`applyOperation(8, 2, multiply) = ${applyOperation(8, 2, (a, b) => a * b)}`);
  console.log();
}

function demonstrateCallSignature(): void {
  console.log("--- Call Signature Interface ---");

  console.log("search results:", search("typescript", 5).join(", "));
  console.log();
}

function demonstrateHigherOrder(): void {
  console.log("--- Higher-Order Functions ---");

  function createMultiplier(factor: number): (n: number) => number {
    return (n) => n * factor;
  }

  const double = createMultiplier(2);
  const triple = createMultiplier(3);

  console.log(`double(5) = ${double(5)}`);
  console.log(`triple(5) = ${triple(5)}`);
  console.log();
}

function main(): void {
  console.log("=== Function Types ===\n");
  demonstrateFunctionTypeAlias();
  demonstrateCallSignature();
  demonstrateHigherOrder();
}

main();
