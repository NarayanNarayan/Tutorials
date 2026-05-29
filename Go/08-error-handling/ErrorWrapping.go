// ErrorWrapping demonstrates fmt.Errorf %w, errors.Is, and errors.As.
package main

import (
	"errors"
	"fmt"
)

var ErrNotFound = errors.New("not found")

func main() {
	fmt.Println("=== Error Wrapping ===\n")
	demonstrateWrapping()
	demonstrateErrorsIs()
	demonstrateErrorsAs()
}

func demonstrateWrapping() {
	fmt.Println("--- Wrapping with %w ---")
	err := fetchUser(0)
	fmt.Println("wrapped error:", err)
	fmt.Println()
}

func demonstrateErrorsIs() {
	fmt.Println("--- errors.Is ---")
	err := fetchUser(0)
	fmt.Println("Is NotFound?", errors.Is(err, ErrNotFound))
	fmt.Println()
}

func demonstrateErrorsAs() {
	fmt.Println("--- errors.As ---")
	err := fetchUser(0)
	var pathErr *PathError
	if errors.As(err, &pathErr) {
		fmt.Println("path error:", pathErr.Path)
	}
	fmt.Println()
}

type PathError struct {
	Path string
}

func (e *PathError) Error() string {
	return "path error: " + e.Path
}

func fetchUser(id int) error {
	if id == 0 {
		return fmt.Errorf("fetch user %d: %w", id, ErrNotFound)
	}
	return nil
}
