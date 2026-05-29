/*
 * Visitor Pattern (behavioral)
 * Theme: Notifications and orders
 * Apply multiple operations to order event nodes.
 */
package main
import "fmt"
type EventVisitor interface{ VisitCreated(CreatedEvent); VisitShipped(ShippedEvent) }
type EventNode interface{ Accept(v EventVisitor) }
type CreatedEvent struct{ ID string }; func (e CreatedEvent) Accept(v EventVisitor){ v.VisitCreated(e) }
type ShippedEvent struct{ ID string }; func (e ShippedEvent) Accept(v EventVisitor){ v.VisitShipped(e) }
type LogVisitor struct{}; func (LogVisitor) VisitCreated(e CreatedEvent){ fmt.Println("[log] created", e.ID) }; func (LogVisitor) VisitShipped(e ShippedEvent){ fmt.Println("[log] shipped", e.ID) }
func main(){ fmt.Println("=== Visitor Demo ==="); nodes:=[]EventNode{CreatedEvent{ID:"A-300"}, ShippedEvent{ID:"A-300"}}; log:=LogVisitor{}; for _, n := range nodes { n.Accept(log) }; fmt.Println("=== Done ===") }
