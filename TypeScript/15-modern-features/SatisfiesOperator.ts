/**
 * Demonstrates the satisfies Operator in TypeScript
 *
 * Key concepts:
 * - Validates type without widening inferred type
 * - Preserves literal types while checking structure
 * - Alternative to type assertion (as)
 */

type Color = "red" | "green" | "blue";

interface Theme {
  primary: Color;
  secondary: Color;
  fontSize: number;
}

function demonstrateSatisfies(): void {
  console.log("--- satisfies Operator ---");

  // Without satisfies: type widens to { primary: string; ... }
  // With satisfies: validates against Theme but keeps Color literals
  const theme = {
    primary: "red",
    secondary: "blue",
    fontSize: 16,
  } satisfies Theme;

  // theme.primary is "red" (literal), not string
  const primaryColor: Color = theme.primary;
  console.log(`  primary: ${primaryColor}, fontSize: ${theme.fontSize}`);

  const palette = {
    red: "#ff0000",
    green: "#00ff00",
    blue: "#0000ff",
  } as const satisfies Record<Color, string>;

  console.log(`  palette.red: ${palette.red}`);
  console.log();
}

function demonstrateVsAssertion(): void {
  console.log("--- satisfies vs as ---");

  // 'as Theme' would lose literal types
  // 'satisfies Theme' keeps them while validating
  const config = {
    primary: "green" as Color,
    secondary: "red" as Color,
    fontSize: 14,
  } satisfies Theme;

  console.log(`  config validated: primary=${config.primary}`);
  console.log();
}

function main(): void {
  console.log("=== satisfies Operator ===\n");
  demonstrateSatisfies();
  demonstrateVsAssertion();
}

main();
