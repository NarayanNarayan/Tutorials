/*
 * TransactionScript Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Organize business logic as procedural scripts, one procedure per use case.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    orderID, amount := 99, 120.50
    fmt.Println("[TransactionScript] validate order", orderID)
    fmt.Println("[TransactionScript] charge $", amount)
    fmt.Println("[TransactionScript] send confirmation")
}

func main() {
	fmt.Println("=== TransactionScript Demo ===")
	run()
	fmt.Println("=== Done ===")
}
