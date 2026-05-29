// UnsafeBasics demonstrates the unsafe package (use with caution).
package main

import (
	"fmt"
	"unsafe"
)

func main() {
	fmt.Println("=== unsafe Package ===\n")

	var x int = 42
	fmt.Println("Sizeof int:", unsafe.Sizeof(x))
	fmt.Println("Alignof int:", unsafe.Alignof(x))

	s := "hello"
	ptr := unsafe.StringData(s)
	fmt.Println("String data pointer:", ptr)

	fmt.Println("\nAvoid unsafe unless interfacing with C or extreme optimization")
	fmt.Println("Prefer safe Go APIs; unsafe breaks type safety guarantees")
}
