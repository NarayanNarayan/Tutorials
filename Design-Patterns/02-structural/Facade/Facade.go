/*
 * Facade Pattern (structural)
 * Theme: UI widgets and shapes
 * Offer one API to compose and paint a UI scene.
 */
package main
import "fmt"
type LayoutEngine struct{}; func (LayoutEngine) Arrange(){ fmt.Println("Layout arranged") }
type PaintEngine struct{}; func (PaintEngine) Paint(){ fmt.Println("Widgets painted") }
type AnimationEngine struct{}; func (AnimationEngine) Play(){ fmt.Println("Intro animation played") }
type UiFacade struct{ l LayoutEngine; p PaintEngine; a AnimationEngine }
func (u UiFacade) RenderHome(){ u.l.Arrange(); u.p.Paint(); u.a.Play() }
func main(){ fmt.Println("=== Facade Demo ==="); UiFacade{}.RenderHome(); fmt.Println("=== Done ===") }
