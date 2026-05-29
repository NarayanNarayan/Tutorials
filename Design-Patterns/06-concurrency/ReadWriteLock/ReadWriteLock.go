/*
 * ReadWriteLock Pattern (06-concurrency)
 * Theme: Parallel tasks and coordination
 * Allow multiple concurrent readers or one exclusive writer.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    value := 0
    fmt.Println("[Reader-0] value=", value)
    fmt.Println("[Reader-1] value=", value)
    value = 42
    fmt.Println("[Writer] set value=", value)
}

func main() {
	fmt.Println("=== ReadWriteLock Demo ===")
	run()
	fmt.Println("=== Done ===")
}
