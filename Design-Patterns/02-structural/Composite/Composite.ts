/*
 * Composite Pattern (structural)
 * Theme: UI widgets and shapes
 * Compose widgets into trees and render uniformly.
 */
interface Widget { render(depth: number): void; }
class Button implements Widget { constructor(private name: string) {} render(depth: number): void { console.log(`${"  ".repeat(depth)}- Button:${this.name}`); } }
class Panel implements Widget {
  private children: Widget[] = [];
  constructor(private name: string) {}
  add(w: Widget): void { this.children.push(w); }
  render(depth: number): void { console.log(`${"  ".repeat(depth)}+ Panel:${this.name}`); this.children.forEach((c) => c.render(depth + 1)); }
}
function main(): void { console.log("=== Composite Demo ==="); const root = new Panel("Dashboard"); root.add(new Button("Refresh")); const toolbar = new Panel("Toolbar"); toolbar.add(new Button("Save")); toolbar.add(new Button("Export")); root.add(toolbar); root.render(0); console.log("=== Done ==="); }
main();
