/*
 * Strategy Pattern (behavioral)
 * Theme: Notifications and orders
 * Switch order-discount calculation algorithms at runtime.
 */
package main
import "fmt"
type DiscountStrategy interface{ Apply(total float64) float64 }
type NoDiscount struct{}; func (NoDiscount) Apply(total float64) float64 { return total }
type VipDiscount struct{}; func (VipDiscount) Apply(total float64) float64 { return total * 0.9 }
type OrderCalculator struct{ strategy DiscountStrategy }
func (c *OrderCalculator) Set(s DiscountStrategy){ c.strategy = s }
func (c OrderCalculator) Checkout(total float64) float64 { return c.strategy.Apply(total) }
func main(){ fmt.Println("=== Strategy Demo ==="); c:=OrderCalculator{strategy: NoDiscount{}}; fmt.Printf("Regular: %.2f\n", c.Checkout(200)); c.Set(VipDiscount{}); fmt.Printf("VIP: %.2f\n", c.Checkout(200)); fmt.Println("=== Done ===") }
