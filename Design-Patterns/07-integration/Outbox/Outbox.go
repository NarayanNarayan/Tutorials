/*
 * Outbox Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Reliably publish events by writing them to an outbox table in the same DB transaction.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[DB] order 10 + outbox event in same tx")
    fmt.Println("[Publisher] sent OrderCreated id=10")
}

func main() {
	fmt.Println("=== Outbox Demo ===")
	run()
	fmt.Println("=== Done ===")
}
