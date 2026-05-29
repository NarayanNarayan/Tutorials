// Defer demonstrates deferred function calls (LIFO order).
package main

import "fmt"

func main() {
	fmt.Println("=== Defer ===\n")
	demonstrateDeferOrder()
	demonstrateDeferClosure()
	demonstrateDeferWithFunction()
}

func demonstrateDeferOrder() {
	fmt.Println("--- Defer Order (LIFO) ---")
	defer fmt.Println("1")
	defer fmt.Println("2")
	defer fmt.Println("3")
	fmt.Println("main body")
	fmt.Println()
}

func demonstrateDeferClosure() {
	fmt.Println("--- Defer and Loop (common pitfall) ---")
	// Arguments evaluated at defer time, not execution time
	for i := 0; i < 3; i++ {
		defer fmt.Printf("defer i=%d\n", i)
	}
	fmt.Println()
}

func demonstrateDeferWithFunction() {
	fmt.Println("--- Defer Cleanup Pattern ---")
	defer func() {
		fmt.Println("cleanup: closing resources")
	}()
	fmt.Println("doing work...")
	fmt.Println()
}
