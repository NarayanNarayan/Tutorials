// HelloWorld demonstrates the basic structure of a Go program.
//
// Key concepts:
// - package main: executable entry point
// - import: bring in packages from the standard library or modules
// - func main(): program entry point (no parameters, no return)
package main

import "fmt"

func main() {
	fmt.Println("=== Hello World ===\n")

	demonstrateBasicOutput()
	demonstrateFormattedOutput()
}

func demonstrateBasicOutput() {
	fmt.Println("--- Basic Output ---")
	fmt.Println("Hello, World!")
	fmt.Println()
}

func demonstrateFormattedOutput() {
	fmt.Println("--- Formatted Output ---")
	name := "Go"
	version := 1.22
	fmt.Printf("Language: %s\n", name)
	fmt.Printf("Version: %.2f\n", version)
	fmt.Printf("Type of version: %T\n", version)
	fmt.Println()
}
