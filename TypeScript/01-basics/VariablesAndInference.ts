/**
 * Demonstrates Variables and Type Inference in TypeScript
 *
 * Key concepts:
 * - let vs const
 * - Explicit type annotations
 * - Type inference from initializers
 * - const assertions (intro)
 */

function demonstrateLetAndConst(): void {
  console.log("--- let vs const ---");

  let mutableCount = 0;
  mutableCount = 1;
  mutableCount = 2;

  const immutableName = "TypeScript";
  // immutableName = "JavaScript"; // Error: cannot assign to const

  console.log(`mutableCount: ${mutableCount}`);
  console.log(`immutableName: ${immutableName}`);
  console.log();
}

function demonstrateExplicitAnnotations(): void {
  console.log("--- Explicit Type Annotations ---");

  let score: number = 100;
  let label: string = "High";
  let enabled: boolean = false;

  // Annotation without initializer — value assigned later
  let message: string;
  message = "Hello, TypeScript!";

  console.log(`score: ${score}, label: ${label}, enabled: ${enabled}`);
  console.log(`message: ${message}`);
  console.log();
}

function demonstrateInference(): void {
  console.log("--- Type Inference ---");

  // TypeScript infers number from literal
  const inferredNumber = 42;

  // Infers string[]
  const inferredArray = ["a", "b", "c"];

  // Infers { x: number; y: number }
  const inferredObject = { x: 10, y: 20 };

  console.log(`inferredNumber: ${inferredNumber} (type: number)`);
  console.log(`inferredArray: [${inferredArray.join(", ")}]`);
  console.log(`inferredObject: x=${inferredObject.x}, y=${inferredObject.y}`);
  console.log();
}

function demonstrateConstAssertion(): void {
  console.log("--- const assertion ---");

  const colors = ["red", "green", "blue"] as const;
  // colors is readonly ["red", "green", "blue"]
  console.log("colors:", colors.join(", "));
  console.log();
}

function main(): void {
  console.log("=== Variables and Type Inference ===\n");
  demonstrateLetAndConst();
  demonstrateExplicitAnnotations();
  demonstrateInference();
  demonstrateConstAssertion();
}

main();
