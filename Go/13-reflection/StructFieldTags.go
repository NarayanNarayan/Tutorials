// StructFieldTags demonstrates reading struct tags via reflection.
package main

import (
	"fmt"
	"reflect"
)

type Product struct {
	ID    int     `json:"id" db:"product_id"`
	Name  string  `json:"name"`
	Price float64 `json:"price,omitempty"`
}

func main() {
	fmt.Println("=== Struct Field Tags ===\n")

	t := reflect.TypeOf(Product{})
	for i := 0; i < t.NumField(); i++ {
		f := t.Field(i)
		fmt.Printf("%s: json=%q db=%q\n", f.Name, f.Tag.Get("json"), f.Tag.Get("db"))
	}
}
