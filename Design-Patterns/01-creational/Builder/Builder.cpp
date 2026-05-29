/*
 * Builder Pattern (creational)
 * Theme: AppConfig / Document creation
 * Step-by-step construction of a complex Document.
 */
#include <iostream>
#include <string>

struct Document {
    std::string title = "Untitled";
    std::string author = "Anonymous";
    bool includeToc = false;
    bool includeIndex = false;

    void summary() const {
        std::cout << "Document{title='" << title << "', author='" << author
                  << "', toc=" << std::boolalpha << includeToc
                  << ", index=" << includeIndex << "}\n";
    }
};

struct DocumentBuilder {
    Document doc;
    DocumentBuilder& title(const std::string& t) { doc.title = t; return *this; }
    DocumentBuilder& author(const std::string& a) { doc.author = a; return *this; }
    DocumentBuilder& withToc() { doc.includeToc = true; return *this; }
    DocumentBuilder& withIndex() { doc.includeIndex = true; return *this; }
    Document build() const { return doc; }
};

int main() {
    std::cout << "=== Builder Demo ===\n";
    Document manual = DocumentBuilder{}
        .title("Design Patterns Guide")
        .author("GoF Team")
        .withToc()
        .withIndex()
        .build();
    manual.summary();
    DocumentBuilder{}.title("Draft Notes").build().summary();
    std::cout << "=== Done ===\n";
    return 0;
}
