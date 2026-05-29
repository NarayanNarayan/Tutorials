// StructTags demonstrates struct field tags for metadata.
package main

import (
	"fmt"
	"reflect"
)

type User struct {
	ID    int    `json:"id" db:"user_id"`
	Name  string `json:"name" validate:"required"`
	Email string `json:"email,omitempty"`
}

func main() {
	fmt.Println("=== Struct Tags ===\n")
	demonstrateTagInspection()
}

func demonstrateTagInspection() {
	fmt.Println("--- Inspecting Struct Tags ---")
	t := reflect.TypeOf(User{})
	for i := 0; i < t.NumField(); i++ {
		field := t.Field(i)
		fmt.Printf("Field: %s, json tag: %s, db tag: %s\n",
			field.Name,
			field.Tag.Get("json"),
			field.Tag.Get("db"),
		)
	}
	fmt.Println()
}
