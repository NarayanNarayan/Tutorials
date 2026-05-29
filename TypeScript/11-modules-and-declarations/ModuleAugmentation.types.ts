/**
 * Demonstrates Module Augmentation in TypeScript
 * Verified via: npm run typecheck
 *
 * Key concepts:
 * - Extending types from existing modules
 * - Augmenting global scope
 * - Augmenting class prototypes via interface merging
 */

// Simulate augmenting a third-party module
declare module "./ESModules.js" {
  interface Logger {
    error(message: string): void;
  }
}

// Global augmentation
declare global {
  interface Window {
    appConfig?: { theme: string };
  }

  interface Array<T> {
    /** Tutorial-only extension — last element or undefined */
    last(): T | undefined;
  }
}

// Implementation of augmented Array method (for typecheck demo)
Array.prototype.last = function <T>(this: T[]): T | undefined {
  return this[this.length - 1];
};

import { createLogger } from "./ESModules.js";

const logger = createLogger("Augment");
logger.log("standard log");
// After augmentation, error would be available if implemented:
// logger.error("error log");

const nums = [1, 2, 3];
const last = nums.last();

export { logger, last };
