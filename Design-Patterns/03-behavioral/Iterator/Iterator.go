/*
 * Iterator Pattern (behavioral)
 * Theme: Notifications and orders
 * Provide custom iteration over an order backlog.
 */
package main
import "fmt"
type OrderBacklog struct{ ids []string }
func (b *OrderBacklog) Add(id string){ b.ids = append(b.ids, id) }
func (b OrderBacklog) Each(fn func(string)){ for _, id := range b.ids { fn(id) } }
func main(){ fmt.Println("=== Iterator Demo ==="); b := &OrderBacklog{}; b.Add("A-101"); b.Add("A-102"); b.Add("A-103"); b.Each(func(id string){ fmt.Println("Dispatch", id) }); fmt.Println("=== Done ===") }
