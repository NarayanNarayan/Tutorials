/*
 * Memento Pattern (behavioral)
 * Theme: Notifications and orders
 * Store and restore order-note history safely.
 */
package main
import "fmt"
type Snapshot struct{ Note string }
type OrderDraft struct{ Note string }
func (d OrderDraft) Save() Snapshot { return Snapshot{Note: d.Note} }
func (d *OrderDraft) Restore(s Snapshot){ d.Note = s.Note }
func main(){ fmt.Println("=== Memento Demo ==="); d:=OrderDraft{Note:"Packed"}; v1:=d.Save(); d.Note="Packed + gift wrap"; fmt.Println("Current:", d.Note); d.Restore(v1); fmt.Println("Restored:", d.Note); fmt.Println("=== Done ===") }
