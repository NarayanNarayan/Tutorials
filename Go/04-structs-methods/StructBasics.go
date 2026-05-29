// StructBasics demonstrates struct definition and literals.
package main

import "fmt"

type Person struct {
	Name string
	Age  int
}

type Point struct {
	X, Y float64
}

func main() {
	fmt.Println("=== Struct Basics ===\n")
	demonstrateStructLiterals()
	demonstrateAnonymousStruct()
}

func demonstrateStructLiterals() {
	fmt.Println("--- Struct Literals ---")
	p1 := Person{Name: "Alice", Age: 30}
	p2 := Person{"Bob", 25}
	var p3 Person
	p3.Name = "Charlie"

	fmt.Printf("p1: %+v\n", p1)
	fmt.Printf("p2: %+v\n", p2)
	fmt.Printf("p3: %+v\n", p3)

	pt := Point{3.0, 4.0}
	fmt.Printf("Point: %+v\n", pt)
	fmt.Println()
}

func demonstrateAnonymousStruct() {
	fmt.Println("--- Anonymous Struct ---")
	config := struct {
		Host string
		Port int
	}{
		Host: "localhost",
		Port: 8080,
	}
	fmt.Printf("config: %+v\n", config)
	fmt.Println()
}
