/*
 * ActiveRecord Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * An object that wraps a database row and carries both data and access methods.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    table := map[int]string{1: "Ada"}
    save := func(id int, name string) { table[id] = name; fmt.Println("[ActiveRecord] save id=", id) }
    find := func(id int) { fmt.Println("[ActiveRecord] find(", id, ")", table[id]) }
    save(2, "Lin"); find(2)
}

func main() {
	fmt.Println("=== ActiveRecord Demo ===")
	run()
	fmt.Println("=== Done ===")
}
