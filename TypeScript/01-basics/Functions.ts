/**
 * Demonstrates Basic Function Typing in TypeScript
 *
 * Key concepts:
 * - Parameter and return type annotations
 * - Arrow functions vs function declarations
 * - Void return type
 */

function add(a: number, b: number): number {
  return a + b;
}

const multiply = (a: number, b: number): number => a * b;

function greet(name: string, greeting: string = "Hello"): string {
  return `${greeting}, ${name}!`;
}

function logMessage(message: string): void {
  console.log(message);
}

function demonstrateFunctionDeclarations(): void {
  console.log("--- Function Declarations ---");
  console.log(`add(3, 4) = ${add(3, 4)}`);
  console.log(`multiply(5, 6) = ${multiply(5, 6)}`);
  console.log();
}

function demonstrateDefaultParameters(): void {
  console.log("--- Default Parameters ---");
  console.log(greet("Alice"));
  console.log(greet("Bob", "Hi"));
  console.log();
}

function demonstrateVoidReturn(): void {
  console.log("--- Void Return Type ---");
  logMessage("This function returns void (no value)");
  console.log();
}

function main(): void {
  console.log("=== Basic Functions ===\n");
  demonstrateFunctionDeclarations();
  demonstrateDefaultParameters();
  demonstrateVoidReturn();
}

main();
