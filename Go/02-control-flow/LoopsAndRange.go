// LoopsAndRange demonstrates for loops and range iteration.
package main

import "fmt"

func main() {
	fmt.Println("=== Loops and Range ===\n")
	demonstrateForLoops()
	demonstrateRange()
	demonstrateBreakContinue()
}

func demonstrateForLoops() {
	fmt.Println("--- For Loops ---")
	for i := 0; i < 3; i++ {
		fmt.Printf("i=%d ", i)
	}
	fmt.Println()

	sum := 0
	for sum < 10 {
		sum += 2
	}
	fmt.Println("while-style sum:", sum)

	// infinite loop with break
	count := 0
	for {
		count++
		if count >= 3 {
			break
		}
	}
	fmt.Println("infinite with break, count:", count)
	fmt.Println()
}

func demonstrateRange() {
	fmt.Println("--- Range ---")
	nums := []int{10, 20, 30}
	for i, v := range nums {
		fmt.Printf("index %d value %d\n", i, v)
	}

	m := map[string]int{"a": 1, "b": 2}
	for k, v := range m {
		fmt.Printf("key %s value %d\n", k, v)
	}

	for i, ch := range "Go" {
		fmt.Printf("rune %d: %c\n", i, ch)
	}
	fmt.Println()
}

func demonstrateBreakContinue() {
	fmt.Println("--- Break and Continue ---")
	for i := 0; i < 5; i++ {
		if i%2 == 0 {
			continue
		}
		if i == 3 {
			break
		}
		fmt.Println("odd:", i)
	}
	fmt.Println()
}
