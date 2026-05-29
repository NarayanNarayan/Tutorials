/*
 * Mediator Pattern (behavioral)
 * Theme: Notifications and orders
 * Coordinate order status updates between services.
 */
package main
import "fmt"
type OrderMediator struct{}
func (OrderMediator) Notify(sender, event string){ if sender=="Payment" && event=="confirmed" { fmt.Println("Notify Warehouse to pack") }; if sender=="Warehouse" && event=="packed" { fmt.Println("Notify Customer via Email") } }
type PaymentService struct{ m OrderMediator }; func (p PaymentService) Confirm(){ fmt.Println("Payment confirmed"); p.m.Notify("Payment","confirmed") }
type WarehouseService struct{ m OrderMediator }; func (w WarehouseService) Packed(){ fmt.Println("Warehouse packed order"); w.m.Notify("Warehouse","packed") }
func main(){ fmt.Println("=== Mediator Demo ==="); m:=OrderMediator{}; PaymentService{m:m}.Confirm(); WarehouseService{m:m}.Packed(); fmt.Println("=== Done ===") }
