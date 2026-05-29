/*
 * Prototype Pattern (creational)
 * Theme: AppConfig / Document creation
 * Clone Document templates instead of rebuilding from scratch.
 */

interface Prototype<T> { copy(): T; }

class Document implements Prototype<Document> {
  constructor(public title: string, public sections: string[]) {}
  copy(): Document { return new Document(this.title, [...this.sections]); }
  addSection(section: string): void { this.sections.push(section); }
  show(): void { console.log(`${this.title} -> ${JSON.stringify(this.sections)}`); }
}

class DocumentRegistry {
  private templates = new Map<string, Document>();
  register(key: string, doc: Document): void { this.templates.set(key, doc); }
  create(key: string): Document { return this.templates.get(key)!.copy(); }
}

function main(): void {
  console.log("=== Prototype Demo ===");
  const registry = new DocumentRegistry();
  const invoice = new Document("Invoice", ["Header", "Line Items"]);
  registry.register("invoice", invoice);
  const copy = registry.create("invoice");
  copy.addSection("Totals");
  console.log("Template:");
  invoice.show();
  console.log("Clone:");
  copy.show();
  console.log("=== Done ===");
}

main();
