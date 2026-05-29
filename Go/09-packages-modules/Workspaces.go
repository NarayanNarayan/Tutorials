// Workspaces documents go.work for multi-module development.
//
// go.work lets you work on multiple modules in a monorepo without publishing.
//
// Example commands (run from a parent directory, not required for this tutorial):
//
//	go work init ./Go ./some-other-module
//	go work use ./Go
//	go work sync
package main

import "fmt"

func main() {
	fmt.Println("=== Go Workspaces ===\n")
	fmt.Println("go.work coordinates multiple go.mod files in one workspace")
	fmt.Println("Useful for monorepos and local development across modules")
	fmt.Println()
	fmt.Println("See: https://go.dev/ref/mod#workspaces")
}
