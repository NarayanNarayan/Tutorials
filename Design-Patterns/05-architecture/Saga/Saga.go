/*
 * Saga Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Manage distributed transactions as a sequence of local transactions with compensations.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[Saga] reserve inventory")
    fmt.Println("[Saga] charge payment (fail)")
    fmt.Println("[Saga] failure — compensating")
    fmt.Println("[Saga] compensate: release inventory")
}

func main() {
	fmt.Println("=== Saga Demo ===")
	run()
	fmt.Println("=== Done ===")
}
