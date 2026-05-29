/**
 * Demonstrates ES Modules in TypeScript
 *
 * Key concepts:
 * - Named exports and imports
 * - Default exports
 * - Re-exports
 * - import type for type-only imports
 */

export interface Logger {
  log(message: string): void;
  error(message: string): void;
}

export function createLogger(prefix: string): Logger {
  return {
    log(message: string) {
      console.log(`[${prefix}] ${message}`);
    },
    error(message: string) {
      console.error(`[${prefix}] ERROR: ${message}`);
    },
  };
}

export const VERSION = "1.0.0";

export default class App {
  constructor(private name: string) {}

  start(): void {
    console.log(`${this.name} started`);
  }
}

// --- Demo using local imports via dynamic inline usage ---

function demonstrateNamedExports(): void {
  console.log("--- Named Exports ---");

  const logger = createLogger("App");
  logger.log("Application initialized");
  console.log(`Version: ${VERSION}`);
  console.log();
}

function demonstrateDefaultExport(): void {
  console.log("--- Default Export ---");

  const app = new App("TypeScript Tutorial");
  app.start();
  console.log();
}

function main(): void {
  console.log("=== ES Modules ===\n");
  demonstrateNamedExports();
  demonstrateDefaultExport();
}

main();
