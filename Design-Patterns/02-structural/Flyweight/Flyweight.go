/*
 * Flyweight Pattern (structural)
 * Theme: UI widgets and shapes
 * Share immutable icon style data across many widget instances.
 */
package main
import "fmt"
type IconStyle struct{ Glyph, Color string }
type IconFactory struct{ cache map[string]*IconStyle }
func NewIconFactory() *IconFactory { return &IconFactory{cache: map[string]*IconStyle{}} }
func (f *IconFactory) Get(glyph, color string) *IconStyle { key := glyph + ":" + color; if s, ok := f.cache[key]; ok { return s }; s := &IconStyle{Glyph: glyph, Color: color}; f.cache[key] = s; return s }
func main(){ fmt.Println("=== Flyweight Demo ==="); f:=NewIconFactory(); for i:=0; i<5; i++ { s:=f.Get("bell","blue"); fmt.Printf("Notification %d uses %s/%s\n", i, s.Glyph, s.Color) }; fmt.Printf("Cached styles: %d\n", len(f.cache)); fmt.Println("=== Done ===") }
