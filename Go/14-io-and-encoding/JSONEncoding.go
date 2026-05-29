// JSONEncoding demonstrates encoding/json Marshal and Unmarshal.
package main

import (
	"encoding/json"
	"fmt"
)

type User struct {
	ID    int    `json:"id"`
	Name  string `json:"name"`
	Email string `json:"email,omitempty"`
}

func main() {
	fmt.Println("=== JSON Encoding ===\n")

	u := User{ID: 1, Name: "Alice"}
	data, err := json.Marshal(u)
	if err != nil {
		panic(err)
	}
	fmt.Println("Marshal:", string(data))

	var decoded User
	if err := json.Unmarshal(data, &decoded); err != nil {
		panic(err)
	}
	fmt.Printf("Unmarshal: %+v\n", decoded)
}
