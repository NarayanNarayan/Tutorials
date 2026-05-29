// ReflectBasics demonstrates reflect.TypeOf and reflect.ValueOf.
package main

import (
	"fmt"
	"reflect"
)

type Person struct {
	Name string
	Age  int
}

func main() {
	fmt.Println("=== Reflection Basics ===\n")

	p := Person{Name: "Alice", Age: 30}
	t := reflect.TypeOf(p)
	v := reflect.ValueOf(p)

	fmt.Println("Type:", t.Name())
	fmt.Println("Kind:", t.Kind())
	fmt.Println("NumField:", t.NumField())

	for i := 0; i < t.NumField(); i++ {
		field := t.Field(i)
		value := v.Field(i)
		fmt.Printf("  %s: %v (%s)\n", field.Name, value.Interface(), field.Type)
	}
}
