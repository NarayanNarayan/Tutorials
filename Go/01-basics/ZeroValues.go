// ZeroValues demonstrates default (zero) values for Go types.
//
// Each type has a zero value when declared without initialization:
// 0 for numbers, false for bool, "" for string, nil for pointers/slices/maps/channels
package main

import "fmt"

func main() {
	fmt.Println("=== Zero Values ===\n")

	demonstrateScalarZeroValues()
	demonstrateCompositeZeroValues()
}

func demonstrateScalarZeroValues() {
	fmt.Println("--- Scalar Zero Values ---")

	var i int
	var f float64
	var b bool
	var s string

	fmt.Printf("int: %d, float64: %f, bool: %v, string: %q\n", i, f, b, s)
	fmt.Println()
}

func demonstrateCompositeZeroValues() {
	fmt.Println("--- Composite Zero Values ---")

	var p *int
	var sl []int
	var m map[string]int
	var ch chan int

	fmt.Println("pointer:", p)
	fmt.Println("slice:", sl, "len:", len(sl))
	fmt.Println("map:", m)
	fmt.Println("channel:", ch)

	// nil slice is usable with append
	sl = append(sl, 1)
	fmt.Println("after append to nil slice:", sl)
	fmt.Println()
}
