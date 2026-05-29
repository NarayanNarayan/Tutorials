/*
 * DataMapper Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Move data between domain objects and database while keeping them independent.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    type User struct{ ID int; Name string }
    db := map[int][2]string{1: {"Ada", "Lovelace"}}
    row, ok := db[1]
    if ok { u := User{1, row[0] + " " + row[1]}; fmt.Println("[Mapper] to_domain(1) ->", u.Name); fmt.Println("[Mapper] insert(1)") }
}

func main() {
	fmt.Println("=== DataMapper Demo ===")
	run()
	fmt.Println("=== Done ===")
}
