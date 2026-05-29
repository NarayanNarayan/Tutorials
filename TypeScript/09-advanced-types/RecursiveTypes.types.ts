/**
 * Demonstrates Recursive Types in TypeScript
 * Verified via: npm run typecheck
 *
 * Key concepts:
 * - Self-referential type aliases
 * - Recursive JSON types
 * - Tree structures
 */

type Json =
  | string
  | number
  | boolean
  | null
  | Json[]
  | { [key: string]: Json };

const validJson: Json = {
  name: "Alice",
  scores: [95, 87, 92],
  nested: { active: true, count: null },
};

interface TreeNode<T> {
  value: T;
  children: TreeNode<T>[];
}

const tree: TreeNode<number> = {
  value: 1,
  children: [
    { value: 2, children: [] },
    {
      value: 3,
      children: [{ value: 4, children: [] }],
    },
  ],
};

// Deep partial — recursive mapped type
type DeepPartial<T> = {
  [K in keyof T]?: T[K] extends object ? DeepPartial<T[K]> : T[K];
};

interface Config {
  server: {
    host: string;
    port: number;
    ssl: { enabled: boolean; cert: string };
  };
}

type PartialConfig = DeepPartial<Config>;
const partial: PartialConfig = { server: { port: 3000 } };

export type { Json, TreeNode, DeepPartial };
