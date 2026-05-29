// FirstClassFunctions demonstrates functions as values and higher-order functions.
package main

import "fmt"

func main() {
	fmt.Println("=== First-Class Functions ===\n")
	demonstrateFunctionTypes()
	demonstrateHigherOrder()
	demonstrateCallbacks()
}

func demonstrateFunctionTypes() {
	fmt.Println("--- Function Types ---")
	var op func(int, int) int
	op = add
	fmt.Println("add(5,3):", op(5, 3))
	op = multiply
	fmt.Println("multiply(5,3):", op(5, 3))
	fmt.Println()
}

func demonstrateHigherOrder() {
	fmt.Println("--- Higher-Order Functions ---")
	nums := []int{1, 2, 3, 4, 5}
	doubled := applyToAll(nums, func(n int) int { return n * 2 })
	fmt.Println("doubled:", doubled)
	fmt.Println()
}

func demonstrateCallbacks() {
	fmt.Println("--- Callbacks ---")
	process(10, func(result int) {
		fmt.Println("callback received:", result)
	})
	fmt.Println()
}

func add(a, b int) int       { return a + b }
func multiply(a, b int) int { return a * b }

func applyToAll(nums []int, fn func(int) int) []int {
	out := make([]int, len(nums))
	for i, n := range nums {
		out[i] = fn(n)
	}
	return out
}

func process(n int, callback func(int)) {
	callback(n * n)
}
