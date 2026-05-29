// ArraysAndSlices demonstrates arrays and slices.
package main

import "fmt"

func main() {
	fmt.Println("=== Arrays and Slices ===\n")
	demonstrateArrays()
	demonstrateSlices()
}

func demonstrateArrays() {
	fmt.Println("--- Arrays (fixed size) ---")
	var a [3]int
	a[0] = 1
	b := [3]int{1, 2, 3}
	c := [...]int{4, 5, 6}
	fmt.Println("a:", a)
	fmt.Println("b:", b)
	fmt.Println("c:", c, "len:", len(c))
	fmt.Println()
}

func demonstrateSlices() {
	fmt.Println("--- Slices (dynamic) ---")
	s := []int{1, 2, 3}
	fmt.Println("slice:", s, "len:", len(s), "cap:", cap(s))
	s = append(s, 4, 5)
	fmt.Println("after append:", s)
	sub := s[1:4]
	fmt.Println("subslice [1:4]:", sub)
	fmt.Println()
}
