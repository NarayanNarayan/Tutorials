/*
 * Prototype Pattern (creational)
 * Theme: AppConfig / Document creation
 * Clone Document templates instead of rebuilding from scratch.
 */

class Document {
  constructor(title, sections) {
    this.title = title;
    this.sections = [...sections];
  }
  copy() { return new Document(this.title, this.sections); }
  addSection(s) { this.sections.push(s); }
  show() { console.log(`${this.title} -> ${JSON.stringify(this.sections)}`); }
}

class DocumentRegistry {
  constructor() { this.templates = new Map(); }
  register(key, doc) { this.templates.set(key, doc); }
  create(key) { return this.templates.get(key).copy(); }
}

function main() {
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
