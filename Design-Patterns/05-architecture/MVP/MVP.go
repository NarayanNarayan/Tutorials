/*
 * MVP Pattern (05-architecture)
 * Theme: System structure and boundaries
 * View is passive; Presenter handles all UI logic and updates the View.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    show := func(m string) { fmt.Println("[View]", m) }
    login := func(u, p string) {
        if u == "ada" && p == "secret" { show("OK") } else { show("Invalid") }
    }
    login("ada", "secret")
}

func main() {
	fmt.Println("=== MVP Demo ===")
	run()
	fmt.Println("=== Done ===")
}
