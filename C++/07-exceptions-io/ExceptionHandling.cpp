/**
 * Demonstrates Exception Handling in C++
 */

#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

class DivisionError : public std::runtime_error {
public:
    explicit DivisionError(const std::string& msg) : std::runtime_error(msg) {}
};

double safeDivide(double a, double b) {
    if (b == 0.0) throw DivisionError("Division by zero");
    return a / b;
}

class Resource {
public:
    Resource() { std::cout << "  Resource acquired\n"; }
    ~Resource() { std::cout << "  Resource released\n"; }
};

static void demonstrateBasicExceptions() {
    std::cout << "--- Basic Exceptions ---\n";

    try {
        std::cout << "10 / 2 = " << safeDivide(10, 2) << '\n';
        std::cout << "10 / 0 = " << safeDivide(10, 0) << '\n';
    } catch (const DivisionError& e) {
        std::cout << "Caught DivisionError: " << e.what() << '\n';
    } catch (const std::exception& e) {
        std::cout << "Caught std::exception: " << e.what() << '\n';
    }
}

static void demonstrateMultipleCatch() {
    std::cout << "\n--- Multiple Catch Blocks ---\n";

    try {
        throw std::runtime_error("Something went wrong");
    } catch (const std::runtime_error& e) {
        std::cout << "runtime_error: " << e.what() << '\n';
    } catch (const std::exception& e) {
        std::cout << "exception: " << e.what() << '\n';
    } catch (...) {
        std::cout << "Unknown exception\n";
    }
}

static void demonstrateRAIIWithExceptions() {
    std::cout << "\n--- RAII and Exceptions ---\n";

    try {
        Resource r;
        throw std::runtime_error("Error during work");
    } catch (const std::exception& e) {
        std::cout << "Caught: " << e.what() << " (Resource auto-released)\n";
    }
}

static void demonstrateNoexcept() {
    std::cout << "\n--- noexcept ---\n";

    auto mayThrow = []() { throw std::runtime_error("oops"); };
    auto wontThrow = []() noexcept { return 42; };

    std::cout << "mayThrow noexcept: " << noexcept(mayThrow()) << '\n';
    std::cout << "wontThrow noexcept: " << noexcept(wontThrow()) << '\n';
    std::cout << "wontThrow(): " << wontThrow() << '\n';
}

static void demonstrateExceptionSafety() {
    std::cout << "\n--- Exception Safety Guarantees ---\n";
    std::cout << "No-throw:     operation never throws\n";
    std::cout << "Strong:       operation succeeds or has no effect\n";
    std::cout << "Basic:        invariants maintained, may leak resources (avoid)\n";
    std::cout << "No guarantee: avoid for resource-managing code\n";
}

static void demonstrateVectorAt() {
    std::cout << "\n--- std::vector::at ---\n";

    std::vector<int> v = {1, 2, 3};
    try {
        std::cout << "v.at(1): " << v.at(1) << '\n';
        std::cout << "v.at(10): " << v.at(10) << '\n';
    } catch (const std::out_of_range& e) {
        std::cout << "out_of_range: " << e.what() << '\n';
    }
}

int main() {
    std::cout << "=== Exception Handling ===\n\n";
    demonstrateBasicExceptions();
    demonstrateMultipleCatch();
    demonstrateRAIIWithExceptions();
    demonstrateNoexcept();
    demonstrateExceptionSafety();
    demonstrateVectorAt();
    return 0;
}
