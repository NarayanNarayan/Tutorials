/**
 * Demonstrates optional, variant, and any in C++
 */

#include <any>
#include <iostream>
#include <optional>
#include <string>
#include <variant>

static void demonstrateOptional() {
    std::cout << "--- std::optional ---\n";

    std::optional<int> empty;
    std::optional<int> value = 42;

    std::cout << "empty has value: " << empty.has_value() << '\n';
    std::cout << "value: " << *value << '\n';
    std::cout << "value_or(-1): " << empty.value_or(-1) << '\n';

    if (auto v = empty) {
        std::cout << "Got: " << *v << '\n';
    } else {
        std::cout << "No value in empty optional\n";
    }
}

static void demonstrateOptionalReturn() {
    std::cout << "\n--- optional as Return Type ---\n";

    auto parseInt = [](const std::string& s) -> std::optional<int> {
        try {
            return std::stoi(s);
        } catch (...) {
            return std::nullopt;
        }
    };

    if (auto result = parseInt("42")) {
        std::cout << "Parsed: " << *result << '\n';
    }
    if (auto result = parseInt("abc")) {
        std::cout << "Parsed: " << *result << '\n';
    } else {
        std::cout << "Failed to parse 'abc'\n";
    }
}

static void demonstrateVariant() {
    std::cout << "\n--- std::variant ---\n";

    std::variant<int, double, std::string> v = 42;
    std::cout << "holds int: " << std::get<int>(v) << '\n';

    v = 3.14;
    std::cout << "holds double: " << std::get<double>(v) << '\n';

    v = "hello";
    std::visit([](const auto& val) {
        std::cout << "visit: " << val << '\n';
    }, v);

    if (std::holds_alternative<std::string>(v)) {
        std::cout << "String length: " << std::get<std::string>(v).size() << '\n';
    }
}

static void demonstrateAny() {
    std::cout << "\n--- std::any ---\n";

    std::any a = 42;
    std::cout << "int: " << std::any_cast<int>(a) << '\n';

    a = std::string{"hello"};
    std::cout << "string: " << std::any_cast<std::string>(a) << '\n';

    a = 3.14;
    if (a.type() == typeid(double)) {
        std::cout << "double: " << std::any_cast<double>(a) << '\n';
    }
}

int main() {
    std::cout << "=== optional, variant, any ===\n\n";
    demonstrateOptional();
    demonstrateOptionalReturn();
    demonstrateVariant();
    demonstrateAny();
    return 0;
}
