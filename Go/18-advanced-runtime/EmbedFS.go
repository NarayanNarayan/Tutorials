// EmbedFS demonstrates embedding static files at compile time.
package main

import (
	"embed"
	"fmt"
)

//go:embed sample.txt
var content string

//go:embed files/*
var files embed.FS

func main() {
	fmt.Println("=== embed.FS ===\n")
	fmt.Println("Embedded string:", content)

	data, err := files.ReadFile("files/greeting.txt")
	if err != nil {
		panic(err)
	}
	fmt.Println("Embedded file:", string(data))
}
