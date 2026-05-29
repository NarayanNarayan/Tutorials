/*
 * Microservices Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Structure an application as a collection of loosely coupled, independently deployable services.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[HTTP] POST /orders -> orderId=1 status=created")
    fmt.Println("[HTTP] POST /inventory -> sku=WIDGET reserved=true")
}

func main() {
	fmt.Println("=== Microservices Demo ===")
	run()
	fmt.Println("=== Done ===")
}
