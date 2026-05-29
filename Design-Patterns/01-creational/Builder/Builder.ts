/*
 * Builder Pattern (creational)
 * Theme: AppConfig / Document creation
 * Step-by-step construction of a complex Document.
 */

interface Document {
  title: string;
  author: string;
  includeToc: boolean;
  includeIndex: boolean;
}

class DocumentBuilder {
  private doc: Document = {
    title: "Untitled",
    author: "Anonymous",
    includeToc: false,
    includeIndex: false,
  };

  title(t: string): this { this.doc.title = t; return this; }
  author(a: string): this { this.doc.author = a; return this; }
  withToc(): this { this.doc.includeToc = true; return this; }
  withIndex(): this { this.doc.includeIndex = true; return this; }
  build(): Document { return { ...this.doc }; }
}

function summary(doc: Document): void {
  console.log(`Document{title='${doc.title}', author='${doc.author}', toc=${doc.includeToc}, index=${doc.includeIndex}}`);
}

function main(): void {
  console.log("=== Builder Demo ===");
  const manual = new DocumentBuilder()
    .title("Design Patterns Guide")
    .author("GoF Team")
    .withToc()
    .withIndex()
    .build();
  summary(manual);
  summary(new DocumentBuilder().title("Draft Notes").build());
  console.log("=== Done ===");
}

main();
