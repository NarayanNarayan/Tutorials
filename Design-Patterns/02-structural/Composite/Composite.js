/*
 * Composite Pattern (structural)
 * Theme: UI widgets and shapes
 * Compose widgets into trees and render uniformly.
 */
class Button { constructor(name) { this.name = name; } render(depth) { console.log(`${"  ".repeat(depth)}- Button:${this.name}`); } }
class Panel { constructor(name) { this.name = name; this.children = []; } add(w) { this.children.push(w); } render(depth) { console.log(`${"  ".repeat(depth)}+ Panel:${this.name}`); this.children.forEach((c) => c.render(depth + 1)); } }
function main() { console.log("=== Composite Demo ==="); const root = new Panel("Dashboard"); root.add(new Button("Refresh")); const toolbar = new Panel("Toolbar"); toolbar.add(new Button("Save")); toolbar.add(new Button("Export")); root.add(toolbar); root.render(0); console.log("=== Done ==="); }
main();
