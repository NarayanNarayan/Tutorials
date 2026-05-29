// CustomErrors demonstrates custom error types with Error() method.
package main

import "fmt"

type ValidationError struct {
	Field   string
	Message string
}

func (e *ValidationError) Error() string {
	return fmt.Sprintf("validation failed on %s: %s", e.Field, e.Message)
}

func main() {
	fmt.Println("=== Custom Errors ===\n")
	if err := validateUser("", -1); err != nil {
		fmt.Println(err)
		if ve, ok := err.(*ValidationError); ok {
			fmt.Printf("field: %s, message: %s\n", ve.Field, ve.Message)
		}
	}
}

func validateUser(name string, age int) error {
	if name == "" {
		return &ValidationError{Field: "name", Message: "required"}
	}
	if age < 0 {
		return &ValidationError{Field: "age", Message: "must be non-negative"}
	}
	return nil
}
