// TextTemplates demonstrates text/template basics.
package main

import (
	"fmt"
	"os"
	"text/template"
)

func main() {
	fmt.Println("=== Text Templates ===\n")

	tmpl := `Hello, {{.Name}}!
You have {{len .Items}} items: {{range .Items}}{{.}} {{end}}`

	data := struct {
		Name  string
		Items []string
	}{
		Name:  "Go",
		Items: []string{"apple", "banana", "cherry"},
	}

	t, err := template.New("greeting").Parse(tmpl)
	if err != nil {
		panic(err)
	}
	if err := t.Execute(os.Stdout, data); err != nil {
		panic(err)
	}
	fmt.Println()
}
