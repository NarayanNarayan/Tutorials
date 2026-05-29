/*
 * MVC Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Separate user interaction (Controller), presentation (View), and data (Model).
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    total := 0.0
    add := func(v float64) { total += v; fmt.Printf("[View] total=$%.0f\n", total) }
    add(25); add(10)
}

func main() {
	fmt.Println("=== MVC Demo ===")
	run()
	fmt.Println("=== Done ===")
}
