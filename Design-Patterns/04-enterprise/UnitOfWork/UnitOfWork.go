/*
 * UnitOfWork Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Track changes to objects during a business transaction and commit atomically.
 */
package main

import (
	"fmt"
	"sync"
	"time"
)

func run() {
    type User struct{ ID int; Name string }
    type UnitOfWork struct{ new_, dirty []User }
    uow := &UnitOfWork{}
    ada := User{1, "Ada"}
    uow.new_ = append(uow.new_, ada); fmt.Println("[UoW] new", ada.ID)
    ada.Name = "Augusta"; uow.dirty = append(uow.dirty, ada); fmt.Println("[UoW] dirty", ada.ID)
    fmt.Printf("[UoW] commit %d new, %d dirty\n", len(uow.new_), len(uow.dirty))
}

func main() {
	fmt.Println("=== UnitOfWork Demo ===")
	run()
	fmt.Println("=== Done ===")
}
