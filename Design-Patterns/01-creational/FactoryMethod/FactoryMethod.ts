/*
 * FactoryMethod Pattern (creational)
 * Theme: AppConfig / Document creation
 * Subclasses decide which Document product to create.
 */

interface Document {
  open(): void;
  type(): string;
}

class HtmlDocument implements Document {
  open(): void { console.log("[HtmlDocument] Rendering HTML report"); }
  type(): string { return "HTML"; }
}

class PdfDocument implements Document {
  open(): void { console.log("[PdfDocument] Rendering PDF report"); }
  type(): string { return "PDF"; }
}

abstract class DocumentCreator {
  abstract createDocument(): Document;
  deliver(): void {
    const doc = this.createDocument();
    console.log(`Delivering ${doc.type()} document`);
    doc.open();
  }
}

class WebCreator extends DocumentCreator {
  createDocument(): Document { return new HtmlDocument(); }
}

class PrintCreator extends DocumentCreator {
  createDocument(): Document { return new PdfDocument(); }
}

function main(): void {
  console.log("=== Factory Method Demo ===");
  new WebCreator().deliver();
  new PrintCreator().deliver();
  console.log("=== Done ===");
}

main();
