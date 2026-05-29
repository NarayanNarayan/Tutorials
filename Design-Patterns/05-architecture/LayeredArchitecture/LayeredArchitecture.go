/*
 * LayeredArchitecture Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Organize code into horizontal layers with strict dependency direction.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    getUser := func(i int) string { return fmt.Sprintf("user-%d", i) }
    greet := func(i int) string { return "Hello, " + getUser(i) }
    fmt.Println("[Presentation]", greet(1))
}

func main() {
	fmt.Println("=== LayeredArchitecture Demo ===")
	run()
	fmt.Println("=== Done ===")
}
