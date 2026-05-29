/*
 * FactoryMethod Pattern (creational)
 * Theme: AppConfig / Document creation
 * Subclasses decide which Document product to create.
 */

interface Document {
    void open();
    String type();
}

class HtmlDocument implements Document {
    public void open() { System.out.println("[HtmlDocument] Rendering HTML report"); }
    public String type() { return "HTML"; }
}

class PdfDocument implements Document {
    public void open() { System.out.println("[PdfDocument] Rendering PDF report"); }
    public String type() { return "PDF"; }
}

abstract static class DocumentCreator {
    abstract Document createDocument();
    void deliver() {
        Document doc = createDocument();
        System.out.println("Delivering " + doc.type() + " document");
        doc.open();
    }
}

static class WebCreator extends DocumentCreator {
    Document createDocument() { return new HtmlDocument(); }
}

static class PrintCreator extends DocumentCreator {
    Document createDocument() { return new PdfDocument(); }
}

public class FactoryMethod {
    public static void main(String[] args) {
        System.out.println("=== Factory Method Demo ===");
        DocumentCreator web = new WebCreator();
        DocumentCreator print = new PrintCreator();
        web.deliver();
        print.deliver();
        System.out.println("=== Done ===");
    }
}
