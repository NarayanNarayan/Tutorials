/*
 * Builder Pattern (creational)
 * Theme: AppConfig / Document creation
 * Step-by-step construction of a complex Document.
 */

class DocumentBuilder {
  constructor() {
    this.doc = { title: "Untitled", author: "Anonymous", includeToc: false, includeIndex: false };
  }
  title(t) { this.doc.title = t; return this; }
  author(a) { this.doc.author = a; return this; }
  withToc() { this.doc.includeToc = true; return this; }
  withIndex() { this.doc.includeIndex = true; return this; }
  build() { return this.doc; }
}

function summary(doc) {
  console.log(`Document{title='${doc.title}', author='${doc.author}', toc=${doc.includeToc}, index=${doc.includeIndex}}`);
}

function main() {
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
