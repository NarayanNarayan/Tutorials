// Closures demonstrates functions that capture variables from enclosing scope.
package main

import "fmt"

func main() {
	fmt.Println("=== Closures ===\n")
	demonstrateBasicClosure()
	demonstrateCounter()
	demonstrateClosureInLoop()
}

func demonstrateBasicClosure() {
	fmt.Println("--- Basic Closure ---")
	multiply := makeMultiplier(3)
	fmt.Println("3 * 7 =", multiply(7))
	fmt.Println()
}

func demonstrateCounter() {
	fmt.Println("--- Counter Closure ---")
	next := newCounter()
	for i := 0; i < 5; i++ {
		fmt.Print(next(), " ")
	}
	fmt.Println("\n")
}

func demonstrateClosureInLoop() {
	fmt.Println("--- Closure in Loop (correct pattern) ---")
	funcs := make([]func(), 3)
	for i := 0; i < 3; i++ {
		i := i // capture loop variable
		funcs[i] = func() { fmt.Printf("i=%d ", i) }
	}
	for _, f := range funcs {
		f()
	}
	fmt.Println("\n")
}

func makeMultiplier(factor int) func(int) int {
	return func(n int) int {
		return factor * n
	}
}

func newCounter() func() int {
	count := 0
	return func() int {
		count++
		return count
	}
}
