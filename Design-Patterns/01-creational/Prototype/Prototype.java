/*
 * Prototype Pattern (creational)
 * Theme: AppConfig / Document creation
 * Clone Document templates instead of rebuilding from scratch.
 */

interface Prototype<T> { T copy(); }

class Document implements Prototype<Document> {
    String title;
    java.util.List<String> sections;

    Document(String title, java.util.List<String> sections) {
        this.title = title;
        this.sections = new java.util.ArrayList<>(sections);
    }

    public Document copy() {
        return new Document(title, sections);
    }

    void addSection(String s) { sections.add(s); }

    void show() {
        System.out.println(title + " -> " + sections);
    }
}

class DocumentRegistry {
    private final java.util.Map<String, Document> templates = new java.util.HashMap<>();
    void register(String key, Document doc) { templates.put(key, doc); }
    Document create(String key) { return templates.get(key).copy(); }
}

public class Prototype {
    public static void main(String[] args) {
        System.out.println("=== Prototype Demo ===");
        DocumentRegistry registry = new DocumentRegistry();
        Document invoice = new Document("Invoice", new java.util.ArrayList<>(java.util.List.of("Header", "Line Items")));
        registry.register("invoice", invoice);
        Document copy = registry.create("invoice");
        copy.addSection("Totals");
        System.out.println("Template:");
        invoice.show();
        System.out.println("Clone:");
        copy.show();
        System.out.println("=== Done ===");
    }
}
