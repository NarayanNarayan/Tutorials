// PointerBasics demonstrates pointers, address-of, dereference, and new.
package main

import "fmt"

func main() {
	fmt.Println("=== Pointer Basics ===\n")
	demonstratePointers()
	demonstrateNew()
	demonstrateNilPointer()
}

func demonstratePointers() {
	fmt.Println("--- Pointers ---")
	x := 42
	p := &x
	fmt.Println("x:", x, "address:", p, "deref:", *p)
	*p = 100
	fmt.Println("after *p = 100, x:", x)
	fmt.Println()
}

func demonstrateNew() {
	fmt.Println("--- new() ---")
	p := new(int)
	*p = 7
	fmt.Println("*p:", *p)
	fmt.Println()
}

func demonstrateNilPointer() {
	fmt.Println("--- Nil Pointer ---")
	var p *int
	fmt.Println("nil pointer:", p)
	if p == nil {
		fmt.Println("always check nil before dereferencing")
	}
	fmt.Println()
}
