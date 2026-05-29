/*
 * Builder Pattern (creational)
 * Theme: AppConfig / Document creation
 * Step-by-step construction of a complex Document.
 */
package main

import "fmt"

type Document struct {
	Title        string
	Author       string
	IncludeToc   bool
	IncludeIndex bool
}

func (d Document) Summary() {
	fmt.Printf("Document{title='%s', author='%s', toc=%t, index=%t}\n",
		d.Title, d.Author, d.IncludeToc, d.IncludeIndex)
}

type DocumentBuilder struct{ doc Document }

func NewDocumentBuilder() DocumentBuilder {
	return DocumentBuilder{doc: Document{Title: "Untitled", Author: "Anonymous"}}
}

func (b DocumentBuilder) Title(t string) DocumentBuilder { b.doc.Title = t; return b }
func (b DocumentBuilder) Author(a string) DocumentBuilder { b.doc.Author = a; return b }
func (b DocumentBuilder) WithToc() DocumentBuilder { b.doc.IncludeToc = true; return b }
func (b DocumentBuilder) WithIndex() DocumentBuilder { b.doc.IncludeIndex = true; return b }
func (b DocumentBuilder) Build() Document { return b.doc }

func main() {
	fmt.Println("=== Builder Demo ===")
	NewDocumentBuilder().
		Title("Design Patterns Guide").
		Author("GoF Team").
		WithToc().
		WithIndex().
		Build().
		Summary()
	NewDocumentBuilder().Title("Draft Notes").Build().Summary()
	fmt.Println("=== Done ===")
}
