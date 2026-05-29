/*
 * IdentityMap Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Ensure each object loads only once per session by keeping a map of IDs to instances.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    cache := map[string]*struct{ ID int }{}
    load := func() *struct{ ID int } { fmt.Println("[IdentityMap] loaded"); return &struct{ ID int }{1} }
    get := func(k string) *struct{ ID int } {
        if v, ok := cache[k]; ok { fmt.Println("[IdentityMap] cache hit"); return v }
        v := load(); cache[k] = v; return v
    }
    a, b := get("User:1"), get("User:1"); fmt.Println("Same instance:", a == b)
}

func main() {
	fmt.Println("=== IdentityMap Demo ===")
	run()
	fmt.Println("=== Done ===")
}
