/*
 * AbstractFactory Pattern (creational)
 * Theme: AppConfig / Document creation
 * Create families of related UI widgets for a Document editor theme.
 */
package main

import "fmt"

type Button interface{ Render() }
type Toolbar interface{ Show() }

type UIFactory interface {
	CreateButton() Button
	CreateToolbar() Toolbar
}

type lightButton struct{}
func (lightButton) Render() { fmt.Println("[LightButton] Primary action") }

type darkButton struct{}
func (darkButton) Render() { fmt.Println("[DarkButton] Primary action") }

type lightToolbar struct{}
func (lightToolbar) Show() { fmt.Println("[LightToolbar] Save | Export") }

type darkToolbar struct{}
func (darkToolbar) Show() { fmt.Println("[DarkToolbar] Save | Export") }

type LightThemeFactory struct{}
func (LightThemeFactory) CreateButton() Button  { return lightButton{} }
func (LightThemeFactory) CreateToolbar() Toolbar { return lightToolbar{} }

type DarkThemeFactory struct{}
func (DarkThemeFactory) CreateButton() Button  { return darkButton{} }
func (DarkThemeFactory) CreateToolbar() Toolbar { return darkToolbar{} }

type DocumentEditor struct {
	button  Button
	toolbar Toolbar
}

func NewDocumentEditor(f UIFactory) DocumentEditor {
	return DocumentEditor{button: f.CreateButton(), toolbar: f.CreateToolbar()}
}

func (e DocumentEditor) Paint() {
	fmt.Println("--- Document Editor ---")
	e.toolbar.Show()
	e.button.Render()
}

func main() {
	fmt.Println("=== Abstract Factory Demo ===")
	NewDocumentEditor(LightThemeFactory{}).Paint()
	NewDocumentEditor(DarkThemeFactory{}).Paint()
	fmt.Println("=== Done ===")
}
