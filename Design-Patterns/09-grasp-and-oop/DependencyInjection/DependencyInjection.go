/*
 * DependencyInjection Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * Supply dependencies from outside rather than creating them inside a class.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    log := func(msg string) { fmt.Println("[Logger]", msg) }
    log("placed order 42")
}

func main() {
	fmt.Println("=== DependencyInjection Demo ===")
	run()
	fmt.Println("=== Done ===")
}
