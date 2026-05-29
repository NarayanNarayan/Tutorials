/**
 * Demonstrates Index Access and keyof in TypeScript
 * Verified via: npm run typecheck
 *
 * Key concepts:
 * - keyof operator
 * - typeof operator
 * - Indexed access types T[K]
 * - Accessing array/tuple element types
 */

interface Person {
  name: string;
  age: number;
  address: {
    city: string;
    zip: string;
  };
}

type PersonKeys = keyof Person; // "name" | "age" | "address"
type NameType = Person["name"]; // string
type AddressType = Person["address"]; // { city: string; zip: string }
type CityType = Person["address"]["city"]; // string

const colors = {
  red: "#ff0000",
  green: "#00ff00",
  blue: "#0000ff",
} as const;

type ColorKeys = keyof typeof colors; // "red" | "green" | "blue"
type ColorValue = (typeof colors)[ColorKeys]; // "#ff0000" | "#00ff00" | "#0000ff"

type Tuple = [string, number, boolean];
type TupleFirst = Tuple[0]; // string
type TupleLast = Tuple[2]; // boolean
type TupleLength = Tuple["length"]; // 3

type ArrayElement<T> = T extends readonly (infer U)[] ? U : never;
type StringArrayElement = ArrayElement<string[]>; // string

export type { PersonKeys, NameType, ColorKeys, ArrayElement };
