// Visibility demonstrates exported (capitalized) vs unexported identifiers.
package main

import "fmt"

// Exported constant
const MaxRetries = 3

// unexported constant
const defaultTimeout = 30

// Exported type
type Config struct {
	Host string // exported field
	port int    // unexported field
}

func main() {
	fmt.Println("=== Visibility ===\n")
	fmt.Println("Exported: MaxRetries =", MaxRetries)
	fmt.Println("Package-private: defaultTimeout =", defaultTimeout)

	cfg := Config{Host: "localhost", port: 8080}
	fmt.Printf("Config: Host=%s (port is unexported)\n", cfg.Host)
	fmt.Println()
	fmt.Println("Rule: Capitalized names are exported from the package")
}
