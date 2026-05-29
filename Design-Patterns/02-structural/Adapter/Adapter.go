/*
 * Adapter Pattern (structural)
 * Theme: UI widgets and shapes
 * Convert a legacy shape API into a widget renderer interface.
 */
package main
import "fmt"
type Widget interface{ Draw() }
type LegacyCircle struct{}
func (LegacyCircle) DrawCircle(x, y, r int){ fmt.Printf("LegacyCircle(%d,%d,%d)\n", x, y, r) }
type CircleAdapter struct{ legacy LegacyCircle; x, y, r int }
func (a CircleAdapter) Draw(){ a.legacy.DrawCircle(a.x, a.y, a.r) }
func main(){
    fmt.Println("=== Adapter Demo ===")
    var cardAvatar Widget = CircleAdapter{legacy: LegacyCircle{}, x: 20, y: 12, r: 8}
    cardAvatar.Draw()
    fmt.Println("=== Done ===")
}
