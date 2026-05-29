// MethodsAndReceivers demonstrates methods with value and pointer receivers.
package main

import "fmt"

type Rectangle struct {
	Width, Height float64
}

func main() {
	fmt.Println("=== Methods and Receivers ===\n")
	demonstrateValueReceiver()
	demonstratePointerReceiver()
}

func demonstrateValueReceiver() {
	fmt.Println("--- Value Receiver ---")
	r := Rectangle{Width: 5, Height: 3}
	fmt.Println("Area (value receiver):", r.Area())
	fmt.Println()
}

func demonstratePointerReceiver() {
	fmt.Println("--- Pointer Receiver ---")
	r := Rectangle{Width: 5, Height: 3}
	r.Scale(2)
	fmt.Printf("After Scale(2): %+v, Area: %.1f\n", r, r.Area())
	fmt.Println()
}

// Value receiver: does not modify the struct
func (r Rectangle) Area() float64 {
	return r.Width * r.Height
}

// Pointer receiver: can modify the struct
func (r *Rectangle) Scale(factor float64) {
	r.Width *= factor
	r.Height *= factor
}
