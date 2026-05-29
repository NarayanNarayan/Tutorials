/**
 * Demonstrates std::print, std::println, std::format (C++23)
 */

#include <format>
#include <iostream>
#include <string>

#if __cpp_lib_print >= 202207L
#include <print>
#define HAS_STD_PRINT 1
#else
#define HAS_STD_PRINT 0
#endif

static void demonstratePrint() {
    std::cout << "--- std::print / std::println ---\n";

#if HAS_STD_PRINT
    std::print("Hello, {}!\n", "C++23");
    std::println("Formatted number: {}", 42);
    std::println("Pi is approximately {:.2f}", 3.14159);
    std::println("Multiple: {} + {} = {}", 3, 4, 7);
#else
    std::cout << "std::print not available — using std::format + cout\n";
    std::cout << std::format("Hello, {}!\n", "C++23");
    std::cout << std::format("Formatted number: {}\n", 42);
#endif
}

static void demonstrateFormat() {
    std::cout << "\n--- std::format ---\n";

    std::string msg = std::format("User {} scored {} points", "Alice", 950);
    std::cout << msg << '\n';

    std::string hex = std::format("{:#x}", 255);
    std::cout << "Hex: " << hex << '\n';

    std::string padded = std::format("{:>10}", "right");
    std::cout << "Padded: '" << padded << "'\n";

    std::string binary = std::format("{:08b}", 42);
    std::cout << "Binary: " << binary << '\n';
}

struct Point { double x, y; };

template<>
struct std::formatter<Point> : std::formatter<std::string> {
    auto format(const Point& p, std::format_context& ctx) const {
        return std::formatter<std::string>::format(
            std::format("({}, {})", p.x, p.y), ctx);
    }
};

static void demonstrateFormatCustomType() {
    std::cout << "\n--- Custom Type Formatting ---\n";

    Point p{1.5, 2.5};
    std::cout << std::format("Point: {}\n", p);
}

static void demonstrateFormatErrors() {
    std::cout << "\n--- Format Safety ---\n";
    std::cout << "std::format throws on mismatched placeholders\n";
    std::cout << "Compile-time format string checking with std::format_string (C++26 preview)\n";
}

static void demonstrateVsPrintf() {
    std::cout << "\n--- print vs printf vs iostream ---\n";
    std::cout << "std::print: type-safe, extensible, locale-independent by default\n";
    std::cout << "printf:     not type-safe, C compatibility\n";
    std::cout << "iostream:   type-safe but slower, verbose\n";
}

int main() {
    std::cout << "=== Print and Format (C++23) ===\n\n";
    demonstratePrint();
    demonstrateFormat();
    demonstrateFormatCustomType();
    demonstrateFormatErrors();
    demonstrateVsPrintf();
    return 0;
}
