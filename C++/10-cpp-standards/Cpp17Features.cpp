/**
 * C++17 Key Features Summary
 */

#include <filesystem>
#include <iostream>
#include <map>
#include <optional>
#include <string>
#include <string_view>
#include <variant>
#include <vector>

namespace fs = std::filesystem;

static void demonstrateStructuredBindings() {
    std::cout << "--- Structured Bindings (C++17) ---\n";
    std::pair<std::string, int> p{"Alice", 30};
    auto [name, age] = p;
    std::cout << name << " is " << age << '\n';
}

static void demonstrateOptional() {
    std::cout << "\n--- std::optional (C++17) ---\n";
    std::optional<int> val = 42;
    std::optional<int> empty;
    std::cout << "val: " << *val << ", empty: " << empty.value_or(-1) << '\n';
}

static void demonstrateVariant() {
    std::cout << "\n--- std::variant (C++17) ---\n";
    std::variant<int, std::string> v = "hello";
    std::cout << "variant holds string: " << std::get<std::string>(v) << '\n';
}

static void demonstrateStringView() {
    std::cout << "\n--- std::string_view (C++17) ---\n";
    auto greet = [](std::string_view name) {
        std::cout << "Hello, " << name << "!\n";
    };
    greet("World");
    std::string s = "C++17";
    greet(s);
}

static void demonstrateIfInit() {
    std::cout << "\n--- if/switch Init (C++17) ---\n";
    std::map<std::string, int> m{{"key", 42}};
    if (auto it = m.find("key"); it != m.end()) {
        std::cout << "Found: " << it->second << '\n';
    }
}

static void demonstrateFilesystem() {
    std::cout << "\n--- std::filesystem (C++17) ---\n";
    fs::path p = "/tmp/example.txt";
    std::cout << "Filename: " << p.filename() << '\n';
    std::cout << "Extension: " << p.extension() << '\n';
}

static void demonstrateOther() {
    std::cout << "\n--- Other C++17 Features ---\n";
    std::cout << "if constexpr, fold expressions, inline variables\n";
    std::cout << "std::any, std::apply, std::invoke\n";
    std::cout << "Parallel algorithms, std::byte\n";
    std::cout << "Class template argument deduction (CTAD)\n";
}

int main() {
    std::cout << "=== C++17 Features ===\n\n";
    demonstrateStructuredBindings();
    demonstrateOptional();
    demonstrateVariant();
    demonstrateStringView();
    demonstrateIfInit();
    demonstrateFilesystem();
    demonstrateOther();
    return 0;
}
