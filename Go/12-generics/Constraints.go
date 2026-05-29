// Constraints demonstrates type constraints with generics.
package main

import "fmt"

type Number interface {
	~int | ~int64 | ~float64
}

func Max[T Number](a, b T) T {
	if a > b {
		return a
	}
	return b
}

func Contains[T comparable](slice []T, target T) bool {
	for _, v := range slice {
		if v == target {
			return true
		}
	}
	return false
}

func main() {
	fmt.Println("=== Constraints ===\n")
	fmt.Println("Max(3, 7):", Max(3, 7))
	fmt.Println("Max(3.5, 2.1):", Max(3.5, 2.1))
	fmt.Println("Contains:", Contains([]string{"a", "b"}, "b"))
	fmt.Println("comparable:", Contains([]int{1, 2, 3}, 2))
}
