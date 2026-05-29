// Package calc provides simple math functions for testing demonstrations.
package calc

// Add returns the sum of a and b.
func Add(a, b int) int {
	return a + b
}

// Divide returns a/b or an error if b is zero.
func Divide(a, b int) (int, error) {
	if b == 0 {
		return 0, ErrDivisionByZero
	}
	return a / b, nil
}
