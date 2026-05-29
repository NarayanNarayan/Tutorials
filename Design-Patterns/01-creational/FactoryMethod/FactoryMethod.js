/*
 * FactoryMethod Pattern (creational)
 * Theme: AppConfig / Document creation
 * Subclasses decide which Document product to create.
 */

class HtmlDocument {
  open() { console.log("[HtmlDocument] Rendering HTML report"); }
  type() { return "HTML"; }
}

class PdfDocument {
  open() { console.log("[PdfDocument] Rendering PDF report"); }
  type() { return "PDF"; }
}

class DocumentCreator {
  createDocument() { throw new Error("override createDocument"); }
  deliver() {
    const doc = this.createDocument();
    console.log(`Delivering ${doc.type()} document`);
    doc.open();
  }
}

class WebCreator extends DocumentCreator {
  createDocument() { return new HtmlDocument(); }
}

class PrintCreator extends DocumentCreator {
  createDocument() { return new PdfDocument(); }
}

function main() {
  console.log("=== Factory Method Demo ===");
  new WebCreator().deliver();
  new PrintCreator().deliver();
  console.log("=== Done ===");
}

main();
