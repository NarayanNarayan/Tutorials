// BasicGenerics demonstrates generic functions and types (Go 1.18+).
package main

import "fmt"

func Swap[T any](a, b T) (T, T) {
	return b, a
}

type Box[T any] struct {
	Value T
}

func main() {
	fmt.Println("=== Basic Generics ===\n")

	s, t := Swap("hello", "world")
	fmt.Println("Swap strings:", s, t)

	i, j := Swap(1, 2)
	fmt.Println("Swap ints:", i, j)

	intBox := Box[int]{Value: 42}
	strBox := Box[string]{Value: "Go"}
	fmt.Printf("boxes: %+v %+v\n", intBox, strBox)
}
