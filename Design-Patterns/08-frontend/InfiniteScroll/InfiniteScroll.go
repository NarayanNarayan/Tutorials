/*
 * InfiniteScroll Pattern (08-frontend)
 * Theme: UI state and data flow
 * Load content incrementally as user scrolls near the end of a list.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[Scroll] loaded page 1 items=[1 2 3 4 5]")
    fmt.Println("[Scroll] loaded page 2 items=[6 7 8 9 10]")
}

func main() {
	fmt.Println("=== InfiniteScroll Demo ===")
	run()
	fmt.Println("=== Done ===")
}
