/**
 * Demonstrates Literal Types in TypeScript
 *
 * Key concepts:
 * - String literal types
 * - Number literal types
 * - Boolean literal types
 * - Literal types in unions (enum-like patterns)
 */

type Direction = "north" | "south" | "east" | "west";
type DiceRoll = 1 | 2 | 3 | 4 | 5 | 6;
type Success = true;

function move(direction: Direction): string {
  return `Moving ${direction}`;
}

function rollDice(): DiceRoll {
  return (Math.floor(Math.random() * 6) + 1) as DiceRoll;
}

function demonstrateStringLiterals(): void {
  console.log("--- String Literal Types ---");

  console.log(move("north"));
  console.log(move("east"));
  // move("up"); // Error: "up" is not assignable to Direction
  console.log();
}

function demonstrateNumberLiterals(): void {
  console.log("--- Number Literal Types ---");

  const roll = rollDice();
  console.log(`Rolled: ${roll}`);
  console.log();
}

function demonstrateBooleanLiteral(): void {
  console.log("--- Boolean Literal Type ---");

  const result: Success = true;
  console.log(`Operation succeeded: ${result}`);
  console.log();
}

function demonstrateLiteralUnion(): void {
  console.log("--- Literal Union (HTTP methods) ---");

  type HttpMethod = "GET" | "POST" | "PUT" | "DELETE";

  function request(method: HttpMethod, url: string): void {
    console.log(`${method} ${url}`);
  }

  request("GET", "/api/users");
  request("POST", "/api/users");
  console.log();
}

function main(): void {
  console.log("=== Literal Types ===\n");
  demonstrateStringLiterals();
  demonstrateNumberLiterals();
  demonstrateBooleanLiteral();
  demonstrateLiteralUnion();
}

main();
