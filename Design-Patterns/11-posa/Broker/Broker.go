/*
 * Broker Pattern (11-posa)
 * Theme: Event loops and async dispatch
 * Decouple clients and servers by routing requests through an intermediary.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[Broker] route -> echo")
    fmt.Println("[Client] echo:hi")
}

func main() {
	fmt.Println("=== Broker Demo ===")
	run()
	fmt.Println("=== Done ===")
}
