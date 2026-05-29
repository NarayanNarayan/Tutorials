// StringsAndRunes demonstrates UTF-8 strings and rune handling.
package main

import "fmt"

func main() {
	fmt.Println("=== Strings and Runes ===\n")
	demonstrateStringBasics()
	demonstrateRunes()
	demonstrateRangeOverString()
}

func demonstrateStringBasics() {
	fmt.Println("--- String Basics ---")
	s := "Hello, 世界"
	fmt.Println("string:", s)
	fmt.Println("byte length:", len(s))
	fmt.Println("rune count:", len([]rune(s)))
	fmt.Println()
}

func demonstrateRunes() {
	fmt.Println("--- Runes ---")
	for _, r := range "Go" {
		fmt.Printf("rune: %c code point: %U\n", r, r)
	}
	fmt.Println()
}

func demonstrateRangeOverString() {
	fmt.Println("--- Range over String ---")
	s := "Hi"
	for i, r := range s {
		fmt.Printf("index %d: %c\n", i, r)
	}
	fmt.Println()
}
