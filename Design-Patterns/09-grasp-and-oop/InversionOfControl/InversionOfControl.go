/*
 * InversionOfControl Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * Framework controls flow and calls application code via hooks/callbacks.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[IoC] framework starting")
    fmt.Println("[Plugin] audit hook")
}

func main() {
	fmt.Println("=== InversionOfControl Demo ===")
	run()
	fmt.Println("=== Done ===")
}
