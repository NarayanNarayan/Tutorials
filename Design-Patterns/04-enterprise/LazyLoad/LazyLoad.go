/*
 * LazyLoad Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Delay loading of associated data until it is actually accessed.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    type Proxy struct{ oid int; loaded bool; lines []string }
    p := Proxy{oid: 42}
    fmt.Println("[LazyLoad] proxy created")
    if !p.loaded { p.lines = []string{"A", "B"}; p.loaded = true; fmt.Println("[LazyLoad] loaded order 42") }
    fmt.Println("Count:", len(p.lines))
}

func main() {
	fmt.Println("=== LazyLoad Demo ===")
	run()
	fmt.Println("=== Done ===")
}
