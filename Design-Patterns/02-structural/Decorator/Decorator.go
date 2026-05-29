/*
 * Decorator Pattern (structural)
 * Theme: UI widgets and shapes
 * Decorate widgets with border and shadow behavior.
 */
package main
import "fmt"
type Widget interface{ Draw() string }
type TextView struct{}; func (TextView) Draw() string { return "TextView" }
type BorderDecorator struct{ inner Widget }; func (d BorderDecorator) Draw() string { return d.inner.Draw() + " + Border" }
type ShadowDecorator struct{ inner Widget }; func (d ShadowDecorator) Draw() string { return d.inner.Draw() + " + Shadow" }
func main(){ fmt.Println("=== Decorator Demo ==="); var card Widget = ShadowDecorator{inner: BorderDecorator{inner: TextView{}}}; fmt.Println(card.Draw()); fmt.Println("=== Done ===") }
