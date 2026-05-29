// GenericDataStructures demonstrates a generic stack.
package main

import "fmt"

type Stack[T any] struct {
	items []T
}

func (s *Stack[T]) Push(v T) {
	s.items = append(s.items, v)
}

func (s *Stack[T]) Pop() (T, bool) {
	var zero T
	if len(s.items) == 0 {
		return zero, false
	}
	v := s.items[len(s.items)-1]
	s.items = s.items[:len(s.items)-1]
	return v, true
}

func main() {
	fmt.Println("=== Generic Data Structures ===\n")

	s := Stack[string]{}
	s.Push("first")
	s.Push("second")

	for {
		if v, ok := s.Pop(); ok {
			fmt.Println("popped:", v)
		} else {
			break
		}
	}
}
