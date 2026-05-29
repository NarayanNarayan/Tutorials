/**
 * Demonstrates std::expected (C++23) for error handling
 */

#include <expected>
#include <iostream>
#include <string>
#include <vector>

enum class ParseError { EmptyInput, InvalidFormat, OutOfRange };

std::expected<int, ParseError> parsePositiveInt(const std::string& s) {
    if (s.empty()) return std::unexpected(ParseError::EmptyInput);
    try {
        int value = std::stoi(s);
        if (value <= 0) return std::unexpected(ParseError::OutOfRange);
        return value;
    } catch (...) {
        return std::unexpected(ParseError::InvalidFormat);
    }
}

const char* errorMessage(ParseError e) {
    switch (e) {
        case ParseError::EmptyInput: return "Empty input";
        case ParseError::InvalidFormat: return "Invalid format";
        case ParseError::OutOfRange: return "Out of range";
    }
    return "Unknown";
}

static void demonstrateExpected() {
    std::cout << "--- std::expected ---\n";

    auto result1 = parsePositiveInt("42");
    if (result1) {
        std::cout << "Success: " << *result1 << '\n';
    }

    auto result2 = parsePositiveInt("abc");
    if (!result2) {
        std::cout << "Error: " << errorMessage(result2.error()) << '\n';
    }

    auto result3 = parsePositiveInt("");
    if (!result3) {
        std::cout << "Error: " << errorMessage(result3.error()) << '\n';
    }
}

static void demonstrateMonadicOps() {
    std::cout << "\n--- Monadic Operations ---\n";

    auto doubleIfPositive = [](std::expected<int, ParseError> e) {
        return e.transform([](int v) { return v * 2; });
    };

    auto result = doubleIfPositive(parsePositiveInt("21"));
    if (result) {
        std::cout << "Doubled: " << *result << '\n';
    }

    auto chained = parsePositiveInt("10")
        .transform([](int v) { return v + 5; })
        .and_then([](int v) -> std::expected<std::string, ParseError> {
            return std::string("Value: ") + std::to_string(v);
        });

    if (chained) {
        std::cout << "Chained: " << *chained << '\n';
    }
}

static void demonstrateVsExceptions() {
    std::cout << "\n--- expected vs Exceptions ---\n";
    std::cout << "expected: explicit error handling, no stack unwinding, good for expected failures\n";
    std::cout << "exceptions: unexpected errors, cleaner happy path\n";
}

int main() {
    std::cout << "=== std::expected (C++23) ===\n\n";
    demonstrateExpected();
    demonstrateMonadicOps();
    demonstrateVsExceptions();
    return 0;
}
