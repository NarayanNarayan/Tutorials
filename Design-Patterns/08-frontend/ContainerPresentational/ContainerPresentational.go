/*
 * ContainerPresentational Pattern (08-frontend)
 * Theme: UI state and data flow
 * Split components into smart (data/logic) and dumb (render-only) parts.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[Container] fetched users")
    fmt.Println("[Presentational] users=[Ada Lin]")
}

func main() {
	fmt.Println("=== ContainerPresentational Demo ===")
	run()
	fmt.Println("=== Done ===")
}
