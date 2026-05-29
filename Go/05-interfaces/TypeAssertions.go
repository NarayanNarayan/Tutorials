// TypeAssertions demonstrates extracting concrete types from interfaces.
package main

import "fmt"

func main() {
	fmt.Println("=== Type Assertions ===\n")
	demonstrateAssertion()
	demonstrateAssertionOk()
}

func describe(i any) {
	fmt.Println("--- Assertion on", i, "---")
	s, ok := i.(string)
	if ok {
		fmt.Println("string value:", s)
	} else {
		fmt.Println("not a string")
	}
	fmt.Println()
}

func demonstrateAssertion() {
	fmt.Println("--- Type Assertion ---")
	var i any = "hello"
	s := i.(string)
	fmt.Println("value:", s)
	fmt.Println()
}

func demonstrateAssertionOk() {
	fmt.Println("--- Type Assertion (ok form) ---")
	describe("hello")
	describe(42)
}
