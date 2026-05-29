// ErrorsBasics demonstrates Go's error handling conventions.
package main

import (
	"errors"
	"fmt"
)

func main() {
	fmt.Println("=== Errors Basics ===\n")
	demonstrateReturningErrors()
	demonstrateHandlingErrors()
}

func demonstrateReturningErrors() {
	fmt.Println("--- Returning Errors ---")
	if result, err := divide(10, 2); err != nil {
		fmt.Println("error:", err)
	} else {
		fmt.Println("10/2 =", result)
	}
	if _, err := divide(10, 0); err != nil {
		fmt.Println("10/0 error:", err)
	}
	fmt.Println()
}

func demonstrateHandlingErrors() {
	fmt.Println("--- Handling Errors ---")
	if err := validateAge(-1); err != nil {
		fmt.Println("validation failed:", err)
	}
	if err := validateAge(25); err == nil {
		fmt.Println("age 25 is valid")
	}
	fmt.Println()
}

func divide(a, b int) (int, error) {
	if b == 0 {
		return 0, errors.New("division by zero")
	}
	return a / b, nil
}

func validateAge(age int) error {
	if age < 0 {
		return fmt.Errorf("invalid age: %d", age)
	}
	return nil
}
