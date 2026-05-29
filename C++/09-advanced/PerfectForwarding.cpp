/**
 * Demonstrates Perfect Forwarding in C++
 */

#include <iostream>
#include <string>
#include <utility>
#include <vector>

void process(const std::string& s) {
    std::cout << "  lvalue ref: " << s << '\n';
}

void process(std::string&& s) {
    std::cout << "  rvalue ref: " << s << '\n';
}

template<typename T>
void forwarder(T&& arg) {
    process(std::forward<T>(arg));
}

template<typename T, typename... Args>
T make(Args&&... args) {
    return T(std::forward<Args>(args)...);
}

static void demonstrateForwarding() {
    std::cout << "--- Perfect Forwarding ---\n";

    std::string name = "Alice";
    forwarder(name);             // lvalue -> const&
    forwarder(std::string{"Bob"});  // rvalue -> &&
    forwarder("Charlie");      // rvalue (const char*)
}

static void demonstrateUniversalReference() {
    std::cout << "\n--- Universal Reference (T&&) ---\n";

    auto wrapper = []<typename T>(T&& value) {
        std::cout << "  Wrapped: " << value << '\n';
        return std::forward<T>(value);
    };

    int x = 42;
    wrapper(x);
    wrapper(100);
}

static void demonstrateEmplace() {
    std::cout << "\n--- emplace with Forwarding ---\n";

    std::vector<std::string> vec;
    vec.emplace_back("Hello");           // constructs in-place
    vec.emplace_back(5, 'x');            // string(5, 'x')

    std::cout << "  vec[0]: " << vec[0] << ", vec[1]: " << vec[1] << '\n';
}

static void demonstrateForwardVsMove() {
    std::cout << "\n--- forward vs move ---\n";
    std::cout << "std::move:    unconditional cast to rvalue\n";
    std::cout << "std::forward: conditional — preserves lvalue/rvalue\n";
    std::cout << "Use forward in templates; move when source is done with\n";
}

int main() {
    std::cout << "=== Perfect Forwarding ===\n\n";
    demonstrateForwarding();
    demonstrateUniversalReference();
    demonstrateEmplace();
    demonstrateForwardVsMove();
    return 0;
}
