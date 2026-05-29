/*
 * MVVM Pattern (05-architecture)
 * Theme: System structure and boundaries
 * View binds to ViewModel properties; ViewModel exposes Model state for UI.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    username := "ada"
    isValid := len(username) >= 3
    fmt.Println("[View] bind username=", username)
    fmt.Println("[View] bind isValid=", isValid)
}

func main() {
	fmt.Println("=== MVVM Demo ===")
	run()
	fmt.Println("=== Done ===")
}
