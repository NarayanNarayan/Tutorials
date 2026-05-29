// PanicRecover demonstrates panic and recover (use sparingly).
package main

import "fmt"

func main() {
	fmt.Println("=== Panic and Recover ===\n")
	demonstrateRecover()
	demonstratePanicVsError()
}

func demonstrateRecover() {
	fmt.Println("--- Recover in defer ---")
	defer func() {
		if r := recover(); r != nil {
			fmt.Println("recovered from panic:", r)
		}
	}()
	fmt.Println("calling safeDivide(10, 0)...")
	safeDivide(10, 0)
	fmt.Println("program continues after recover")
	fmt.Println()
}

func demonstratePanicVsError() {
	fmt.Println("--- Prefer Errors Over Panic ---")
	fmt.Println("Use panic for truly unrecoverable programmer errors")
	fmt.Println("Use error returns for expected failure cases")
	fmt.Println()
}

func safeDivide(a, b int) int {
	defer func() {
		if r := recover(); r != nil {
			fmt.Println("safeDivide recovered:", r)
		}
	}()
	if b == 0 {
		panic("division by zero")
	}
	return a / b
}
