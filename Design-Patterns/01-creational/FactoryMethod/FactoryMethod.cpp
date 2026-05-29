/*
 * FactoryMethod Pattern (creational)
 * Theme: AppConfig / Document creation
 * Subclasses decide which Document product to create.
 */
#include <iostream>
#include <memory>
#include <string>

struct Document {
    virtual ~Document() = default;
    virtual void open() const = 0;
    virtual std::string type() const = 0;
};

struct HtmlDocument : Document {
    void open() const override { std::cout << "[HtmlDocument] Rendering HTML report\n"; }
    std::string type() const override { return "HTML"; }
};

struct PdfDocument : Document {
    void open() const override { std::cout << "[PdfDocument] Rendering PDF report\n"; }
    std::string type() const override { return "PDF"; }
};

struct DocumentCreator {
    virtual ~DocumentCreator() = default;
    virtual std::unique_ptr<Document> createDocument() const = 0;
    void deliver() const {
        auto doc = createDocument();
        std::cout << "Delivering " << doc->type() << " document\n";
        doc->open();
    }
};

struct WebCreator : DocumentCreator {
    std::unique_ptr<Document> createDocument() const override { return std::make_unique<HtmlDocument>(); }
};

struct PrintCreator : DocumentCreator {
    std::unique_ptr<Document> createDocument() const override { return std::make_unique<PdfDocument>(); }
};

int main() {
    std::cout << "=== Factory Method Demo ===\n";
    WebCreator web;
    PrintCreator print;
    web.deliver();
    print.deliver();
    std::cout << "=== Done ===\n";
    return 0;
}
