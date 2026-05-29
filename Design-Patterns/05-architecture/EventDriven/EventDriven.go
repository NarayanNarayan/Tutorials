/*
 * EventDriven Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Components communicate by producing and consuming events asynchronously.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[Bus] publish order.placed")
    fmt.Println("[Billing] charge 50")
    fmt.Println("[Email] notify order 7")
}

func main() {
	fmt.Println("=== EventDriven Demo ===")
	run()
	fmt.Println("=== Done ===")
}
