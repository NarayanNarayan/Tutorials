/**
 * Demonstrates Enums in TypeScript
 *
 * Key concepts:
 * - Numeric enums (default)
 * - String enums
 * - const enums (inlined at compile time)
 * - Enum as union alternative
 */

enum Direction {
  North,
  South,
  East,
  West,
}

enum HttpStatus {
  OK = 200,
  NotFound = 404,
  ServerError = 500,
}

enum Color {
  Red = "RED",
  Green = "GREEN",
  Blue = "BLUE",
}

const enum LogLevel {
  Debug,
  Info,
  Warn,
  Error,
}

function move(direction: Direction): string {
  const names = ["North", "South", "East", "West"];
  return `Moving ${names[direction]}`;
}

function demonstrateNumericEnum(): void {
  console.log("--- Numeric Enum ---");

  console.log(move(Direction.North));
  console.log(`Direction.East = ${Direction.East}`);
  console.log();
}

function demonstrateStringEnum(): void {
  console.log("--- String Enum ---");

  console.log(`Color.Red = ${Color.Red}`);
  console.log(`HttpStatus.OK = ${HttpStatus.OK}`);
  console.log();
}

function demonstrateConstEnum(): void {
  console.log("--- const Enum ---");

  const level = LogLevel.Info;
  console.log(`Log level: ${level} (inlined at compile time)`);
  console.log();
}

function main(): void {
  console.log("=== Enums ===\n");
  demonstrateNumericEnum();
  demonstrateStringEnum();
  demonstrateConstEnum();
}

main();
