/*
 * Singleton Pattern (creational)
 * Theme: AppConfig / Document creation
 * Ensure a single AppConfig instance with global access.
 */
package main

import (
	"fmt"
	"sync"
)

type AppConfig struct {
	Environment string
	settings    map[string]string
}

var (
	configOnce sync.Once
	configInst *AppConfig
)

func GetAppConfig() *AppConfig {
	configOnce.Do(func() {
		configInst = &AppConfig{
			Environment: "production",
			settings: map[string]string{
				"theme":  "light",
				"locale": "en-US",
			},
		}
		fmt.Println("[Singleton] AppConfig constructed")
	})
	return configInst
}

func (c *AppConfig) Get(key string) string { return c.settings[key] }
func (c *AppConfig) Set(key, value string) { c.settings[key] = value }

func main() {
	fmt.Println("=== Singleton Demo ===")
	first := GetAppConfig()
	second := GetAppConfig()
	fmt.Printf("Same instance: %v\n", first == second)
	first.Set("theme", "dark")
	fmt.Printf("Environment: %s\n", second.Environment)
	fmt.Printf("Theme from second ref: %s\n", second.Get("theme"))
	fmt.Println("=== Done ===")
}
