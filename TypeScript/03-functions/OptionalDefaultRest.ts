/**
 * Demonstrates Optional, Default, and Rest Parameters
 *
 * Key concepts:
 * - Optional parameters (?)
 * - Default parameter values
 * - Rest parameters (...args)
 */

function buildUrl(base: string, path?: string, query?: Record<string, string>): string {
  let url = path ? `${base}/${path}` : base;
  if (query) {
    const params = new URLSearchParams(query).toString();
    url += `?${params}`;
  }
  return url;
}

function greet(name: string, greeting = "Hello"): string {
  return `${greeting}, ${name}!`;
}

function sum(...numbers: number[]): number {
  return numbers.reduce((acc, n) => acc + n, 0);
}

function demonstrateOptional(): void {
  console.log("--- Optional Parameters ---");

  console.log(buildUrl("https://api.example.com"));
  console.log(buildUrl("https://api.example.com", "users"));
  console.log(buildUrl("https://api.example.com", "users", { page: "1", limit: "10" }));
  console.log();
}

function demonstrateDefault(): void {
  console.log("--- Default Parameters ---");

  console.log(greet("Alice"));
  console.log(greet("Bob", "Hi"));
  console.log();
}

function demonstrateRest(): void {
  console.log("--- Rest Parameters ---");

  console.log(`sum() = ${sum()}`);
  console.log(`sum(1, 2, 3) = ${sum(1, 2, 3)}`);
  console.log(`sum(10, 20, 30, 40) = ${sum(10, 20, 30, 40)}`);
  console.log();
}

function main(): void {
  console.log("=== Optional, Default, and Rest Parameters ===\n");
  demonstrateOptional();
  demonstrateDefault();
  demonstrateRest();
}

main();
