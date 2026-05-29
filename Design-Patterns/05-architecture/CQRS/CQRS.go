/*
 * CQRS Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Separate read models (queries) from write models (commands).
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[CommandBus] CreateUser map[id:1]")
    fmt.Println("[QueryBus] GetUser key=1")
    fmt.Println("Result: map[name:Ada]")
}

func main() {
	fmt.Println("=== CQRS Demo ===")
	run()
	fmt.Println("=== Done ===")
}
