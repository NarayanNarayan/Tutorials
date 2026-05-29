/**
 * Demonstrates Discriminated Unions in TypeScript
 *
 * Key concepts:
 * - Common discriminant property (tag)
 * - Exhaustive switch checking
 * - Type narrowing via discriminant
 */

type Circle = { kind: "circle"; radius: number };
type Rectangle = { kind: "rectangle"; width: number; height: number };
type Triangle = { kind: "triangle"; base: number; height: number };
type Shape = Circle | Rectangle | Triangle;

function area(shape: Shape): number {
  switch (shape.kind) {
    case "circle":
      return Math.PI * shape.radius ** 2;
    case "rectangle":
      return shape.width * shape.height;
    case "triangle":
      return (shape.base * shape.height) / 2;
  }
}

type Loading = { status: "loading" };
type Success = { status: "success"; data: string };
type Failure = { status: "error"; message: string };
type RequestState = Loading | Success | Failure;

function renderState(state: RequestState): string {
  switch (state.status) {
    case "loading":
      return "Loading...";
    case "success":
      return `Data: ${state.data}`;
    case "error":
      return `Error: ${state.message}`;
  }
}

function demonstrateShapeUnion(): void {
  console.log("--- Shape Discriminated Union ---");

  const shapes: Shape[] = [
    { kind: "circle", radius: 5 },
    { kind: "rectangle", width: 4, height: 6 },
    { kind: "triangle", base: 3, height: 4 },
  ];

  for (const shape of shapes) {
    console.log(`  ${shape.kind}: area = ${area(shape).toFixed(2)}`);
  }
  console.log();
}

function demonstrateStateMachine(): void {
  console.log("--- Request State Machine ---");

  const states: RequestState[] = [
    { status: "loading" },
    { status: "success", data: "user list" },
    { status: "error", message: "timeout" },
  ];

  for (const state of states) {
    console.log(`  ${renderState(state)}`);
  }
  console.log();
}

function main(): void {
  console.log("=== Discriminated Unions ===\n");
  demonstrateShapeUnion();
  demonstrateStateMachine();
}

main();
