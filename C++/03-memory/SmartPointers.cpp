/**
 * Demonstrates Smart Pointers in C++
 *
 * Topics:
 * - std::unique_ptr (exclusive ownership)
 * - std::shared_ptr (shared ownership)
 * - std::weak_ptr (breaking cycles)
 * - make_unique and make_shared
 */

#include <cstdio>
#include <iostream>
#include <memory>
#include <string>
#include <vector>

class Widget {
public:
    Widget(int id, std::string name) : id_(id), name_(std::move(name)) {
        std::cout << "  Widget(" << id_ << ") '" << name_ << "' created\n";
    }
    ~Widget() {
        std::cout << "  Widget(" << id_ << ") destroyed\n";
    }
    int id() const { return id_; }
    const std::string& name() const { return name_; }

private:
    int id_;
    std::string name_;
};

static void demonstrateUniquePtr() {
    std::cout << "--- unique_ptr ---\n";

    {
        auto widget = std::make_unique<Widget>(1, "Alpha");
        std::cout << "  ID: " << widget->id() << ", name: " << widget->name() << '\n';

        auto widget2 = std::move(widget);  // ownership transferred
        // widget is now nullptr
        std::cout << "  widget is null: " << (widget == nullptr) << '\n';
        std::cout << "  widget2 ID: " << widget2->id() << '\n';
    }  // widget2 destroyed here

    // unique_ptr with custom deleter
    auto file = std::unique_ptr<std::FILE, decltype(&std::fclose)>(
        std::fopen("smart_ptr_demo.txt", "w"), &std::fclose);
    if (file) std::fputs("smart pointer demo\n", file.get());
    std::remove("smart_ptr_demo.txt");
}

static void demonstrateSharedPtr() {
    std::cout << "\n--- shared_ptr ---\n";

    std::shared_ptr<Widget> sp1;
    {
        auto sp2 = std::make_shared<Widget>(2, "Beta");
        sp1 = sp2;
        std::cout << "  use_count: " << sp1.use_count() << '\n';
    }  // sp2 destroyed, but Widget lives (sp1 still holds it)
    std::cout << "  use_count after inner scope: " << sp1.use_count() << '\n';
    sp1.reset();  // Widget destroyed
}

static void demonstrateWeakPtr() {
    std::cout << "\n--- weak_ptr (Breaking Cycles) ---\n";

    struct Node {
        int value;
        std::shared_ptr<Node> next;
        std::weak_ptr<Node> prev;  // weak to avoid cycle
        ~Node() { std::cout << "  Node(" << value << ") destroyed\n"; }
    };

    auto node1 = std::make_shared<Node>(Node{1, nullptr, {}});
    auto node2 = std::make_shared<Node>(Node{2, node1, node1});
    node1->next = node2;
    node1->prev = node2;  // weak_ptr, no cycle

    std::cout << "  node1 use_count: " << node1.use_count() << '\n';
    if (auto locked = node1->prev.lock()) {
        std::cout << "  Locked prev value: " << locked->value << '\n';
    }
}

static void demonstrateMakeFunctions() {
    std::cout << "\n--- make_unique / make_shared ---\n";
    std::cout << "Prefer make_* for exception safety and single allocation\n";

    auto unique = std::make_unique<Widget>(3, "Gamma");
    auto shared = std::make_shared<Widget>(4, "Delta");
    std::cout << "  Created via make_* functions\n";
}

static void demonstrateRawPointerAccess() {
    std::cout << "\n--- Getting Raw Pointers ---\n";

    auto sp = std::make_shared<Widget>(5, "Epsilon");
    Widget* raw = sp.get();  // non-owning, don't delete
    std::cout << "  Raw pointer ID: " << raw->id() << '\n';
    std::cout << "  Never delete raw from .get() — smart pointer owns it\n";
}

int main() {
    std::cout << "=== Smart Pointers ===\n\n";
    demonstrateUniquePtr();
    demonstrateSharedPtr();
    demonstrateWeakPtr();
    demonstrateMakeFunctions();
    demonstrateRawPointerAccess();
    return 0;
}
