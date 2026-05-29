/*
 * Builder Pattern (creational)
 * Theme: AppConfig / Document creation
 * Step-by-step construction of a complex Document.
 */

class Document {
    private String title = "Untitled";
    private String author = "Anonymous";
    private boolean includeToc;
    private boolean includeIndex;

    void summary() {
        System.out.println("Document{title='" + title + "', author='" + author
            + "', toc=" + includeToc + ", index=" + includeIndex + "}");
    }

    static class Builder {
        private final Document doc = new Document();
        Builder title(String t) { doc.title = t; return this; }
        Builder author(String a) { doc.author = a; return this; }
        Builder withToc() { doc.includeToc = true; return this; }
        Builder withIndex() { doc.includeIndex = true; return this; }
        Document build() { return doc; }
    }
}

public class Builder {
    public static void main(String[] args) {
        System.out.println("=== Builder Demo ===");
        Document manual = new Document.Builder()
            .title("Design Patterns Guide")
            .author("GoF Team")
            .withToc()
            .withIndex()
            .build();
        manual.summary();
        Document draft = new Document.Builder().title("Draft Notes").build();
        draft.summary();
        System.out.println("=== Done ===");
    }
}
