// VariablesAndTypes demonstrates variable declaration and basic types.
//
// Types: bool, string, int, int8-64, uint, float32/64, complex64/128, byte, rune
// Declaration: var name type = value, var name = value, name := value
package main

import "fmt"

func main() {
	fmt.Println("=== Variables and Types ===\n")

	demonstrateDeclarations()
	demonstrateBasicTypes()
	demonstrateTypeConversion()
}

func demonstrateDeclarations() {
	fmt.Println("--- Variable Declarations ---")

	var explicit int = 42
	var inferred = "hello"
	short := 3.14

	fmt.Println("explicit:", explicit)
	fmt.Println("inferred:", inferred)
	fmt.Println("short declaration:", short)

	var a, b int = 1, 2
	var c, d = "x", true
	fmt.Printf("multiple: a=%d b=%d c=%s d=%v\n", a, b, c, d)
	fmt.Println()
}

func demonstrateBasicTypes() {
	fmt.Println("--- Basic Types ---")

	var flag bool = true
	var name string = "Go"
	var count int = 100
	var price float64 = 19.99
	var letter rune = 'A'
	var raw byte = 65

	fmt.Printf("bool: %v, string: %s, int: %d\n", flag, name, count)
	fmt.Printf("float64: %.2f, rune: %c, byte: %d\n", price, letter, raw)
	fmt.Println()
}

func demonstrateTypeConversion() {
	fmt.Println("--- Type Conversion ---")

	var i int = 42
	var f float64 = float64(i)
	var u uint = uint(f)

	fmt.Printf("int %d -> float64 %.1f -> uint %d\n", i, f, u)
	// Cannot mix types without conversion: i + 3.14 is invalid
	fmt.Println("Always convert explicitly; Go has no implicit numeric conversion")
	fmt.Println()
}
