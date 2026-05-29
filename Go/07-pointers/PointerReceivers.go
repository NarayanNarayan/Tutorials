// PointerReceivers demonstrates when to use pointer receivers.
package main

import "fmt"

type Counter struct {
	value int
}

type Config struct {
	Host string
}

func main() {
	fmt.Println("=== Pointer Receivers ===\n")
	demonstrateMutatingReceiver()
	demonstrateLargeStructGuidance()
}

func demonstrateMutatingReceiver() {
	fmt.Println("--- Mutating via Pointer Receiver ---")
	c := Counter{}
	c.Increment()
	c.Increment()
	fmt.Println("count:", c.Value())
	fmt.Println()
}

func demonstrateLargeStructGuidance() {
	fmt.Println("--- Pointer Receiver for Consistency ---")
	cfg := Config{Host: "localhost"}
	cfg.SetHost("127.0.0.1")
	fmt.Println("host:", cfg.Host)
	fmt.Println("Use pointer receivers when methods mutate state or for consistency")
	fmt.Println()
}

func (c *Counter) Increment() {
	c.value++
}

func (c Counter) Value() int {
	return c.value
}

func (c *Config) SetHost(host string) {
	c.Host = host
}
