/**
 * Demonstrates Declaration Merging in TypeScript
 * Verified via: npm run typecheck
 *
 * Key concepts:
 * - Interface merging (same name interfaces combine)
 * - Namespace merging with classes/functions
 * - Enum merging with namespace
 */

interface Box {
  height: number;
  width: number;
}

interface Box {
  depth: number;
}

const box: Box = { height: 10, width: 20, depth: 5 };

function buildLabel(name: string): string {
  return `Label: ${name}`;
}

namespace buildLabel {
  export const suffix = "!";
  export function format(name: string): string {
    return `${name}${suffix}`;
  }
}

enum Color {
  Red,
  Green,
  Blue,
}

namespace Color {
  export function toHex(c: Color): string {
    const map = ["#ff0000", "#00ff00", "#0000ff"];
    return map[c];
  }
}

const label = buildLabel("Item");
const formatted = buildLabel.format("Item");
const hex = Color.toHex(Color.Red);

export { box, label, formatted, hex };
