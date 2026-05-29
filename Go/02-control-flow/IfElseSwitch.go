// IfElseSwitch demonstrates conditionals and switch statements.
package main

import (
	"fmt"
	"time"
)

func main() {
	fmt.Println("=== If, Else, and Switch ===\n")
	demonstrateIfElse()
	demonstrateSwitch()
	demonstrateSwitchWithoutTag()
}

func demonstrateIfElse() {
	fmt.Println("--- If / Else ---")
	x := 10
	if x > 0 {
		fmt.Println("x is positive")
	} else if x < 0 {
		fmt.Println("x is negative")
	} else {
		fmt.Println("x is zero")
	}

	// if with short statement
	if n := 5; n%2 == 0 {
		fmt.Println(n, "is even")
	} else {
		fmt.Println(n, "is odd")
	}
	fmt.Println()
}

func demonstrateSwitch() {
	fmt.Println("--- Switch with Tag ---")
	day := time.Now().Weekday()
	switch day {
	case time.Saturday, time.Sunday:
		fmt.Println("Weekend")
	default:
		fmt.Println("Weekday:", day)
	}
	fmt.Println()
}

func demonstrateSwitchWithoutTag() {
	fmt.Println("--- Switch without Tag ---")
	score := 85
	switch {
	case score >= 90:
		fmt.Println("Grade: A")
	case score >= 80:
		fmt.Println("Grade: B")
	default:
		fmt.Println("Grade: C or below")
	}
	fmt.Println()
}
