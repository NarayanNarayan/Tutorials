// Embedding demonstrates struct embedding and field/method promotion.
package main

import "fmt"

type Animal struct {
	Name string
}

func (a Animal) Speak() string {
	return "..."
}

type Dog struct {
	Animal
	Breed string
}

func (d Dog) Speak() string {
	return d.Name + " says Woof!"
}

func main() {
	fmt.Println("=== Embedding ===\n")
	demonstratePromotion()
	demonstrateOverriding()
}

func demonstratePromotion() {
	fmt.Println("--- Field Promotion ---")
	d := Dog{
		Animal: Animal{Name: "Buddy"},
		Breed:  "Labrador",
	}
	fmt.Println("Name (promoted):", d.Name)
	fmt.Println("Breed:", d.Breed)
	fmt.Println()
}

func demonstrateOverriding() {
	fmt.Println("--- Method Overriding ---")
	d := Dog{Animal: Animal{Name: "Max"}, Breed: "Shepherd"}
	fmt.Println(d.Speak())
	fmt.Println("Animal.Speak():", d.Animal.Speak())
	fmt.Println()
}
