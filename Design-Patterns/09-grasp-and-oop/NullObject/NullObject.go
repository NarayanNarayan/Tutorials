/*
 * NullObject Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * Use a no-op object instead of null checks.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    greet := func(nullObj bool, name string) {
        if !nullObj { fmt.Println("[Logger] hello", name) }
        fmt.Println("[App] greeted", name)
    }
    greet(true, "Ada"); greet(false, "Lin")
}

func main() {
	fmt.Println("=== NullObject Demo ===")
	run()
	fmt.Println("=== Done ===")
}
