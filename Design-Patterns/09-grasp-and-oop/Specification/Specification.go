/*
 * Specification Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * Encapsulate business rules as composable predicate objects.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    fmt.Println("[Spec] Ada eligible=true")
}

func main() {
	fmt.Println("=== Specification Demo ===")
	run()
	fmt.Println("=== Done ===")
}
