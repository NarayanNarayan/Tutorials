/**
 * Demonstrates Tuples in TypeScript
 *
 * Key concepts:
 * - Fixed-length arrays with typed positions
 * - Optional and rest elements in tuples
 * - readonly tuples
 * - Labeled tuple elements
 */

type Point2D = [number, number];
type NamedPoint = [x: number, y: number, label?: string];
type StringNumberPair = [string, ...number[]];

function demonstrateBasicTuple(): void {
  console.log("--- Basic Tuple ---");

  const point: Point2D = [10, 20];
  console.log(`point: (${point[0]}, ${point[1]})`);
  console.log();
}

function demonstrateOptionalTuple(): void {
  console.log("--- Optional Tuple Element ---");

  const p1: NamedPoint = [0, 0];
  const p2: NamedPoint = [5, 5, "origin-offset"];

  console.log(`p1: (${p1[0]}, ${p1[1]})`);
  console.log(`p2: (${p2[0]}, ${p2[1]}) label=${p2[2]}`);
  console.log();
}

function demonstrateRestTuple(): void {
  console.log("--- Rest Tuple Element ---");

  const data: StringNumberPair = ["scores", 90, 85, 92];
  const [label, ...scores] = data;

  console.log(`${label}: ${scores.join(", ")}`);
  console.log();
}

function demonstrateReturnTuple(): void {
  console.log("--- Tuple as Return Type ---");

  function minMax(nums: number[]): [number, number] {
    return [Math.min(...nums), Math.max(...nums)];
  }

  const [min, max] = minMax([3, 1, 4, 1, 5]);
  console.log(`min: ${min}, max: ${max}`);
  console.log();
}

function main(): void {
  console.log("=== Tuples ===\n");
  demonstrateBasicTuple();
  demonstrateOptionalTuple();
  demonstrateRestTuple();
  demonstrateReturnTuple();
}

main();
