/*
 * BFF Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Backend for Frontend — tailor API per client type (web, mobile, IoT).
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[BFF] mobile dashboard map[userName:Ada orderCount:1 topOrder:50]")
}

func main() {
	fmt.Println("=== BFF Demo ===")
	run()
	fmt.Println("=== Done ===")
}
