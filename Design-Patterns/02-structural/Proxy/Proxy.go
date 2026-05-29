/*
 * Proxy Pattern (structural)
 * Theme: UI widgets and shapes
 * Control access to expensive image loading in widgets.
 */
package main
import "fmt"
type Image interface{ Draw() }
type RealImage struct{ path string }
func NewRealImage(path string) *RealImage { fmt.Println("Loading", path); return &RealImage{path: path} }
func (r *RealImage) Draw(){ fmt.Println("Drawing", r.path) }
type ImageProxy struct{ path string; real *RealImage }
func (p *ImageProxy) Draw(){ if p.real == nil { p.real = NewRealImage(p.path) }; p.real.Draw() }
func main(){ fmt.Println("=== Proxy Demo ==="); thumb := &ImageProxy{path: "hero-banner.png"}; fmt.Println("Image proxy created"); thumb.Draw(); thumb.Draw(); fmt.Println("=== Done ===") }
