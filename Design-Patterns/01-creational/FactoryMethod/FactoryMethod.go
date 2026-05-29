/*
 * FactoryMethod Pattern (creational)
 * Theme: AppConfig / Document creation
 * Subclasses decide which Document product to create.
 */
package main

import "fmt"

type Document interface {
	Open()
	Type() string
}

type HtmlDocument struct{}

func (HtmlDocument) Open()  { fmt.Println("[HtmlDocument] Rendering HTML report") }
func (HtmlDocument) Type() string { return "HTML" }

type PdfDocument struct{}

func (PdfDocument) Open()  { fmt.Println("[PdfDocument] Rendering PDF report") }
func (PdfDocument) Type() string { return "PDF" }

type DocumentCreator interface {
	CreateDocument() Document
	Deliver()
}

type WebCreator struct{}

func (WebCreator) CreateDocument() Document { return HtmlDocument{} }
func (c WebCreator) Deliver() {
	doc := c.CreateDocument()
	fmt.Printf("Delivering %s document\n", doc.Type())
	doc.Open()
}

type PrintCreator struct{}

func (PrintCreator) CreateDocument() Document { return PdfDocument{} }
func (c PrintCreator) Deliver() {
	doc := c.CreateDocument()
	fmt.Printf("Delivering %s document\n", doc.Type())
	doc.Open()
}

func main() {
	fmt.Println("=== Factory Method Demo ===")
	var web DocumentCreator = WebCreator{}
	var print DocumentCreator = PrintCreator{}
	web.Deliver()
	print.Deliver()
	fmt.Println("=== Done ===")
}
