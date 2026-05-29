/*
 * Bridge Pattern (structural)
 * Theme: UI widgets and shapes
 * Separate shape abstraction from renderer implementation.
 */
package main
import "fmt"
type Renderer interface{ RenderCircle(radius float64) }
type SvgRenderer struct{}; func (SvgRenderer) RenderCircle(radius float64){ fmt.Printf("SVG circle r=%.1f\n", radius) }
type CanvasRenderer struct{}; func (CanvasRenderer) RenderCircle(radius float64){ fmt.Printf("Canvas circle r=%.1f\n", radius) }
type Circle struct{ renderer Renderer; radius float64 }
func (c Circle) Draw(){ c.renderer.RenderCircle(c.radius) }
func main(){ fmt.Println("=== Bridge Demo ==="); Circle{renderer: SvgRenderer{}, radius: 10}.Draw(); Circle{renderer: CanvasRenderer{}, radius: 10}.Draw(); fmt.Println("=== Done ===") }
