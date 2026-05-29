/*
 * DomainModel Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Use rich domain objects combining data and behavior reflecting business rules.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    type Line struct{ Price float64; Qty int }
    lines := []Line{{10, 2}, {5, 1}}
    sub := 0.0; for _, l := range lines { sub += l.Price * float64(l.Qty) }
    total := sub * 1.08
    fmt.Printf("[DomainModel] order 7 total=%.2f\n", total)
}

func main() {
	fmt.Println("=== DomainModel Demo ===")
	run()
	fmt.Println("=== Done ===")
}
