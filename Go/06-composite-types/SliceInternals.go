// SliceInternals demonstrates len, cap, append, copy, and subslices.
package main

import "fmt"

func main() {
	fmt.Println("=== Slice Internals ===\n")
	demonstrateLenCap()
	demonstrateAppendGrowth()
	demonstrateCopy()
	demonstrateSubsliceSharing()
}

func demonstrateLenCap() {
	fmt.Println("--- len and cap ---")
	s := make([]int, 3, 10)
	fmt.Printf("make([]int, 3, 10): len=%d cap=%d %v\n", len(s), cap(s), s)
	fmt.Println()
}

func demonstrateAppendGrowth() {
	fmt.Println("--- append growth ---")
	s := []int{1}
	for i := 0; i < 5; i++ {
		fmt.Printf("len=%d cap=%d %v\n", len(s), cap(s), s)
		s = append(s, i)
	}
	fmt.Println()
}

func demonstrateCopy() {
	fmt.Println("--- copy ---")
	src := []int{1, 2, 3, 4}
	dst := make([]int, 2)
	n := copy(dst, src)
	fmt.Println("copied", n, "elements:", dst)
	fmt.Println()
}

func demonstrateSubsliceSharing() {
	fmt.Println("--- subslice shares underlying array ---")
	original := []int{1, 2, 3, 4, 5}
	sub := original[1:4]
	sub[0] = 99
	fmt.Println("original:", original)
	fmt.Println("sub:", sub)
	fmt.Println()
}
