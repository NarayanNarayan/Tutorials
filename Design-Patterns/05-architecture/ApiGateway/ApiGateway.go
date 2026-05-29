/*
 * ApiGateway Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Single entry point routing client requests to appropriate backend services.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    route := func(path string) {
        out := "404"
        if len(path) >= 6 && path[:6] == "/users" { out = "users-service" }
        if len(path) >= 7 && path[:7] == "/orders" { out = "orders-service" }
        fmt.Printf("[Gateway] %s -> %s\n", path, out)
    }
    route("/users/1"); route("/orders/5")
}

func main() {
	fmt.Println("=== ApiGateway Demo ===")
	run()
	fmt.Println("=== Done ===")
}
