/**
 * Demonstrates Function Overloads in TypeScript
 *
 * Key concepts:
 * - Multiple overload signatures
 * - Single implementation signature
 * - Overloads for different parameter/return combinations
 */

function makeDate(timestamp: number): Date;
function makeDate(year: number, month: number, day: number): Date;
function makeDate(yearOrTimestamp: number, month?: number, day?: number): Date {
  if (month !== undefined && day !== undefined) {
    return new Date(yearOrTimestamp, month - 1, day);
  }
  return new Date(yearOrTimestamp);
}

function parseInput(input: string): string;
function parseInput(input: number): number;
function parseInput(input: string | number): string | number {
  if (typeof input === "string") {
    return input.trim().toLowerCase();
  }
  return Math.abs(input);
}

function demonstrateDateOverloads(): void {
  console.log("--- Date Overloads ---");

  const fromTimestamp = makeDate(Date.now());
  const fromParts = makeDate(2024, 6, 15);

  console.log("from timestamp:", fromTimestamp.toISOString().slice(0, 10));
  console.log("from parts:", fromParts.toISOString().slice(0, 10));
  console.log();
}

function demonstrateParseOverloads(): void {
  console.log("--- Parse Overloads ---");

  console.log(`parseInput("  HELLO  ") = "${parseInput("  HELLO  ")}"`);
  console.log(`parseInput(-42) = ${parseInput(-42)}`);
  console.log();
}

function main(): void {
  console.log("=== Function Overloads ===\n");
  demonstrateDateOverloads();
  demonstrateParseOverloads();
}

main();
