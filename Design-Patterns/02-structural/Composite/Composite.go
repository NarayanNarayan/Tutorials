/*
 * Composite Pattern (structural)
 * Theme: UI widgets and shapes
 * Compose widgets into trees and render uniformly.
 */
package main
import ("fmt"; "strings")
type Widget interface{ Render(depth int) }
type Button struct{ name string }; func (b Button) Render(depth int){ fmt.Printf("%s- Button:%s\n", strings.Repeat("  ", depth), b.name) }
type Panel struct{ name string; children []Widget }
func (p *Panel) Add(w Widget){ p.children = append(p.children, w) }
func (p Panel) Render(depth int){ fmt.Printf("%s+ Panel:%s\n", strings.Repeat("  ", depth), p.name); for _, c := range p.children { c.Render(depth+1) } }
func main(){ fmt.Println("=== Composite Demo ==="); root:=&Panel{name:"Dashboard"}; root.Add(Button{name:"Refresh"}); tb:=&Panel{name:"Toolbar"}; tb.Add(Button{name:"Save"}); tb.Add(Button{name:"Export"}); root.Add(tb); root.Render(0); fmt.Println("=== Done ===") }
