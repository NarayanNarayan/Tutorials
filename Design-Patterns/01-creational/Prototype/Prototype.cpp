/*
 * Prototype Pattern (creational)
 * Theme: AppConfig / Document creation
 * Clone Document templates instead of rebuilding from scratch.
 */
#include <iostream>
#include <map>
#include <memory>
#include <string>
#include <vector>

struct Document {
    std::string title;
    std::vector<std::string> sections;

    Document copy() const { return Document{title, sections}; }
    void addSection(const std::string& s) { sections.push_back(s); }
    void show() const {
        std::cout << title << " -> [";
        for (size_t i = 0; i < sections.size(); ++i) {
            if (i) std::cout << ", ";
            std::cout << sections[i];
        }
        std::cout << "]\n";
    }
};

struct DocumentRegistry {
    std::map<std::string, Document> templates;
    void registerTemplate(const std::string& key, Document doc) { templates[key] = std::move(doc); }
    Document create(const std::string& key) const { return templates.at(key).copy(); }
};

int main() {
    std::cout << "=== Prototype Demo ===\n";
    DocumentRegistry registry;
    registry.registerTemplate("invoice", Document{"Invoice", {"Header", "Line Items"}});
    Document copy = registry.create("invoice");
    copy.addSection("Totals");
    std::cout << "Template:\n";
    registry.create("invoice").show();
    std::cout << "Clone:\n";
    copy.show();
    std::cout << "=== Done ===\n";
    return 0;
}
