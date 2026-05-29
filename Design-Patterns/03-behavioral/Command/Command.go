/*
 * Command Pattern (behavioral)
 * Theme: Notifications and orders
 * Encapsulate order operations as queueable commands.
 */
package main
import "fmt"
type CommandAction interface{ Execute() }
type OrderService struct{}
func (OrderService) Place(id string){ fmt.Println("Placed order", id) }
func (OrderService) Cancel(id string){ fmt.Println("Cancelled order", id) }
type PlaceOrder struct{ s OrderService; id string }; func (c PlaceOrder) Execute(){ c.s.Place(c.id) }
type CancelOrder struct{ s OrderService; id string }; func (c CancelOrder) Execute(){ c.s.Cancel(c.id) }
func main(){ fmt.Println("=== Command Demo ==="); s := OrderService{}; queue := []CommandAction{PlaceOrder{s: s, id: "A-100"}, CancelOrder{s: s, id: "A-099"}}; for _, c := range queue { c.Execute() }; fmt.Println("=== Done ===") }
