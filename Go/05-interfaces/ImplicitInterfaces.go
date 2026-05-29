// ImplicitInterfaces demonstrates Go's implicit interface satisfaction.
package main

import "fmt"

type Speaker interface {
	Speak() string
}

type Dog struct{ Name string }
type Cat struct{ Name string }

func (d Dog) Speak() string { return d.Name + ": Woof!" }
func (c Cat) Speak() string { return c.Name + ": Meow!" }

func main() {
	fmt.Println("=== Implicit Interfaces ===\n")
	demonstratePolymorphism()
	demonstrateEmptyInterface()
}

func demonstratePolymorphism() {
	fmt.Println("--- Polymorphism via Interfaces ---")
	animals := []Speaker{
		Dog{Name: "Buddy"},
		Cat{Name: "Whiskers"},
	}
	for _, a := range animals {
		fmt.Println(a.Speak())
	}
	fmt.Println()
}

func demonstrateEmptyInterface() {
	fmt.Println("--- Empty Interface (any) ---")
	var i any
	i = 42
	fmt.Printf("int: %v (%T)\n", i, i)
	i = "hello"
	fmt.Printf("string: %v (%T)\n", i, i)
	i = []int{1, 2, 3}
	fmt.Printf("slice: %v (%T)\n", i, i)
	fmt.Println()
}
