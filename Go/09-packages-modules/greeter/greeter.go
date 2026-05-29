// Package greeter provides a simple greeting function (exported API demo).
package greeter

import "fmt"

// Greet returns a greeting for the given name.
func Greet(name string) string {
	return fmt.Sprintf("%s, %s!", prefix(), name)
}

// internal helper (unexported)
func prefix() string {
	return "Hello"
}
