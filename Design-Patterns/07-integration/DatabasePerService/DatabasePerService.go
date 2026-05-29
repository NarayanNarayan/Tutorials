/*
 * DatabasePerService Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Each microservice owns its private database; no direct cross-service DB access.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[OrdersDB] saved 1")
    fmt.Println("[InventoryDB] reserved WIDGET")
}

func main() {
	fmt.Println("=== DatabasePerService Demo ===")
	run()
	fmt.Println("=== Done ===")
}
