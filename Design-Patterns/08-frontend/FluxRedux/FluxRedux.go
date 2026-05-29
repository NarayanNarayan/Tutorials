/*
 * FluxRedux Pattern (08-frontend)
 * Theme: UI state and data flow
 * Unidirectional data flow: actions → reducer → new state → view.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    count := 0
    dispatch := func(a string) { if a == "INC" { count++ }; fmt.Printf("[Store] %s -> count=%d\n", a, count) }
    dispatch("INC"); dispatch("INC")
}

func main() {
	fmt.Println("=== FluxRedux Demo ===")
	run()
	fmt.Println("=== Done ===")
}
