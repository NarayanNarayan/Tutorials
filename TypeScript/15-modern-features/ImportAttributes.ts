/**
 * Demonstrates Import Attributes in TypeScript
 *
 * Key concepts:
 * - import ... with { type: "json" }
 * - Type-safe JSON module imports (requires resolveJsonModule)
 *
 * Note: Uses inline JSON data to avoid external file dependency in tutorial.
 */

// Simulated JSON import pattern (TypeScript 5.x+ syntax)
// import config from "./config.json" with { type: "json" };

interface AppConfig {
  name: string;
  version: string;
  features: string[];
}

const config: AppConfig = {
  name: "TypeScript Tutorial",
  version: "1.0.0",
  features: ["generics", "decorators", "satisfies"],
};

function demonstrateImportAttributes(): void {
  console.log("--- Import Attributes (pattern) ---");

  console.log(`  app: ${config.name} v${config.version}`);
  console.log(`  features: ${config.features.join(", ")}`);
  console.log();
  console.log("  Syntax: import data from './file.json' with { type: 'json' };");
  console.log("  Requires: resolveJsonModule in tsconfig.json");
  console.log();
}

function main(): void {
  console.log("=== Import Attributes ===\n");
  demonstrateImportAttributes();
}

main();
