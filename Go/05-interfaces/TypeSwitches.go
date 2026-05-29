// TypeSwitches demonstrates switch on interface dynamic type.
package main

import "fmt"

func main() {
	fmt.Println("=== Type Switches ===\n")
	for _, v := range []any{42, "hello", true, []int{1, 2}} {
		describe(v)
	}
}

func describe(i any) {
	switch v := i.(type) {
	case int:
		fmt.Printf("int: %d (doubled: %d)\n", v, v*2)
	case string:
		fmt.Printf("string: %q (len: %d)\n", v, len(v))
	case bool:
		fmt.Printf("bool: %v\n", v)
	case []int:
		fmt.Printf("[]int: %v (sum: %d)\n", v, sumInts(v))
	default:
		fmt.Printf("unknown: %T\n", v)
	}
}

func sumInts(nums []int) int {
	s := 0
	for _, n := range nums {
		s += n
	}
	return s
}
