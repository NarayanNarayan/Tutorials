/**
 * Demonstrates readonly and as const in TypeScript
 *
 * Key concepts:
 * - readonly modifier on properties and arrays
 * - Readonly<T> utility type
 * - as const for deep immutability
 * - const assertion on objects and arrays
 */

function demonstrateReadonlyProperties(): void {
  console.log("--- readonly Properties ---");

  interface Config {
    readonly apiUrl: string;
    readonly version: number;
  }

  const config: Config = { apiUrl: "https://api.example.com", version: 1 };
  console.log("config:", JSON.stringify(config));
  // config.version = 2; // Error: cannot assign to readonly property
  console.log();
}

function demonstrateReadonlyArray(): void {
  console.log("--- readonly Array ---");

  const frozen: readonly number[] = [1, 2, 3];
  console.log("frozen:", frozen.join(", "));
  // frozen.push(4); // Error: push does not exist on readonly array
  console.log();
}

function demonstrateAsConst(): void {
  console.log("--- as const ---");

  const routes = ["home", "about", "contact"] as const;
  type Route = (typeof routes)[number]; // "home" | "about" | "contact"

  const theme = {
    colors: {
      primary: "#007bff",
      secondary: "#6c757d",
    },
  } as const;

  function navigate(route: Route): void {
    console.log(`Navigating to: ${route}`);
  }

  navigate("home");
  console.log("theme.colors.primary:", theme.colors.primary);
  // theme.colors.primary = "#000"; // Error: readonly
  console.log();
}

function main(): void {
  console.log("=== readonly and as const ===\n");
  demonstrateReadonlyProperties();
  demonstrateReadonlyArray();
  demonstrateAsConst();
}

main();
