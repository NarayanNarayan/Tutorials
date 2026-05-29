/*
 * State Pattern (behavioral)
 * Theme: Notifications and orders
 * Change order behavior based on order lifecycle state.
 */
package main
import "fmt"
type OrderState interface{ Next(c *OrderContext); Name() string }
type Created struct{}; func (Created) Next(c *OrderContext){ c.state = Paid{} }; func (Created) Name() string { return "Created" }
type Paid struct{}; func (Paid) Next(c *OrderContext){ c.state = Shipped{} }; func (Paid) Name() string { return "Paid" }
type Shipped struct{}; func (Shipped) Next(_ *OrderContext){ fmt.Println("Already final state") }; func (Shipped) Name() string { return "Shipped" }
type OrderContext struct{ state OrderState }
func (c *OrderContext) Advance(){ fmt.Println("State:", c.state.Name()); c.state.Next(c) }
func main(){ fmt.Println("=== State Demo ==="); o:=OrderContext{state: Created{}}; o.Advance(); o.Advance(); o.Advance(); fmt.Println("=== Done ===") }
