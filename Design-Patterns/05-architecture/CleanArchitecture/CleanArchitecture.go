/*
 * CleanArchitecture Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Dependency rule: source code dependencies point inward toward entities.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[UseCase] place order 5")
    fmt.Println("[Gateway] persisted order 5")
}

func main() {
	fmt.Println("=== CleanArchitecture Demo ===")
	run()
	fmt.Println("=== Done ===")
}
