/*
 * Prototype Pattern (creational)
 * Theme: AppConfig / Document creation
 * Clone Document templates instead of rebuilding from scratch.
 */
package main

import "fmt"

type Document struct {
	Title    string
	Sections []string
}

func (d Document) Copy() Document {
	sections := make([]string, len(d.Sections))
	copy(sections, d.Sections)
	return Document{Title: d.Title, Sections: sections}
}

func (d *Document) AddSection(s string) { d.Sections = append(d.Sections, s) }

func (d Document) Show() { fmt.Printf("%s -> %v\n", d.Title, d.Sections) }

type DocumentRegistry struct{ templates map[string]Document }

func NewDocumentRegistry() *DocumentRegistry {
	return &DocumentRegistry{templates: make(map[string]Document)}
}

func (r *DocumentRegistry) Register(key string, doc Document) { r.templates[key] = doc }
func (r *DocumentRegistry) Create(key string) Document { return r.templates[key].Copy() }

func main() {
	fmt.Println("=== Prototype Demo ===")
	registry := NewDocumentRegistry()
	registry.Register("invoice", Document{Title: "Invoice", Sections: []string{"Header", "Line Items"}})
	copyDoc := registry.Create("invoice")
	copyDoc.AddSection("Totals")
	fmt.Println("Template:")
	registry.templates["invoice"].Show()
	fmt.Println("Clone:")
	copyDoc.Show()
	fmt.Println("=== Done ===")
}
