// VariadicAndInit demonstrates variadic functions and init().
package main

import "fmt"

var initialized bool

func init() {
	initialized = true
	fmt.Println("init() called: package-level setup")
}

func main() {
	fmt.Println("=== Variadic and Init ===\n")
	fmt.Println("initialized:", initialized)
	demonstrateVariadic()
	demonstrateSpreadSlice()
}

func demonstrateVariadic() {
	fmt.Println("--- Variadic Functions ---")
	fmt.Println("sum():", sum())
	fmt.Println("sum(1,2,3):", sum(1, 2, 3))
	fmt.Println("sum(10,20):", sum(10, 20))
	fmt.Println()
}

func demonstrateSpreadSlice() {
	fmt.Println("--- Spread Slice into Variadic ---")
	nums := []int{4, 5, 6}
	fmt.Println("sum(nums...):", sum(nums...))
	fmt.Println()
}

func sum(nums ...int) int {
	total := 0
	for _, n := range nums {
		total += n
	}
	return total
}
