/**
 * Demonstrates Functions in C++
 *
 * Topics:
 * - Function declaration and definition
 * - Function overloading
 * - Default arguments
 * - inline functions
 * - [[nodiscard]] attribute
 * - Function pointers and std::function
 */

#include <functional>
#include <iostream>
#include <string>
#include <string_view>

// Forward declaration
int multiply(int a, int b);

// Function overloading: same name, different parameters
int add(int a, int b) { return a + b; }
double add(double a, double b) { return a + b; }
std::string add(std::string_view a, std::string_view b) {
    return std::string(a) + std::string(b);
}

// Default arguments (must be trailing)
void greet(std::string_view name, std::string_view prefix = "Hello") {
    std::cout << prefix << ", " << name << "!\n";
}

// [[nodiscard]] warns if return value is ignored (C++17)
[[nodiscard]] bool isValid(int value) {
    return value >= 0 && value <= 100;
}

// inline: hint to compiler for inlining (also allows multiple definitions in headers)
inline int square(int x) { return x * x; }

// constexpr function: can be evaluated at compile time
constexpr int factorial(int n) {
    return (n <= 1) ? 1 : n * factorial(n - 1);
}

static void demonstrateBasicFunctions() {
    std::cout << "--- Basic Functions ---\n";

    std::cout << "multiply(6, 7) = " << multiply(6, 7) << '\n';
    std::cout << "factorial(5) = " << factorial(5) << '\n';

    constexpr int fact6 = factorial(6);  // compile-time
    std::cout << "factorial(6) at compile time = " << fact6 << '\n';
}

static void demonstrateOverloading() {
    std::cout << "\n--- Function Overloading ---\n";

    std::cout << "add(3, 4) = " << add(3, 4) << '\n';
    std::cout << "add(3.5, 4.2) = " << add(3.5, 4.2) << '\n';
    std::cout << "add(\"Hello\", \" World\") = " << add("Hello", " World") << '\n';
}

static void demonstrateDefaultArgs() {
    std::cout << "\n--- Default Arguments ---\n";

    greet("Alice");
    greet("Bob", "Hi");
}

static void demonstrateNodiscard() {
    std::cout << "\n--- [[nodiscard]] ---\n";

    if (isValid(75)) {
        std::cout << "75 is valid\n";
    }
    // isValid(150);  // Compiler warning: ignoring return value
}

static void demonstrateFunctionPointers() {
    std::cout << "\n--- Function Pointers ---\n";

    int (*funcPtr)(int, int) = multiply;
    std::cout << "Via pointer: " << funcPtr(3, 4) << '\n';

    // std::function: type-erased callable wrapper
    std::function<int(int, int)> operation = multiply;
    std::cout << "Via std::function: " << operation(5, 6) << '\n';

    operation = [](int a, int b) { return a - b; };
    std::cout << "Reassigned to lambda: " << operation(10, 3) << '\n';
}

static void demonstratePassByReference() {
    std::cout << "\n--- Pass by Value vs Reference ---\n";

    auto swapValues = [](int& a, int& b) {
        int temp = a;
        a = b;
        b = temp;
    };

    int x = 1, y = 2;
    std::cout << "Before swap: x=" << x << ", y=" << y << '\n';
    swapValues(x, y);
    std::cout << "After swap: x=" << x << ", y=" << y << '\n';

    // const reference: read-only, no copy
    auto printSize = [](const std::string& s) {
        std::cout << "String size: " << s.size() << '\n';
    };
    printSize("Hello");
}

// Definition after forward declaration
int multiply(int a, int b) { return a * b; }

int main() {
    std::cout << "=== Functions ===\n\n";
    demonstrateBasicFunctions();
    demonstrateOverloading();
    demonstrateDefaultArgs();
    demonstrateNodiscard();
    demonstrateFunctionPointers();
    demonstratePassByReference();
    return 0;
}
