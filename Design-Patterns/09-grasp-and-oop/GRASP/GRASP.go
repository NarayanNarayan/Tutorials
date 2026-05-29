/*
 * GRASP Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * General Responsibility Assignment Software Patterns — guidelines for assigning OOP responsibilities.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() { fmt.Println("[Controller] checkout total=$25.00") }

func main() {
	fmt.Println("=== GRASP Demo ===")
	run()
	fmt.Println("=== Done ===")
}
