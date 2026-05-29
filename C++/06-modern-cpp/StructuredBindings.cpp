/**
 * Demonstrates Structured Bindings in C++
 */

#include <array>
#include <iostream>
#include <map>
#include <string>
#include <tuple>

struct Point3D { double x, y, z; };

static void demonstratePairAndTuple() {
    std::cout << "--- Pair and Tuple Bindings ---\n";

    std::pair<std::string, int> person{"Alice", 30};
    auto [name, age] = person;
    std::cout << name << " is " << age << '\n';

    std::tuple<int, double, std::string> data{42, 3.14, "hello"};
    auto [num, pi, msg] = data;
    std::cout << num << ", " << pi << ", " << msg << '\n';
}

static void demonstrateStructBinding() {
    std::cout << "\n--- Struct Bindings ---\n";

    Point3D p{1.0, 2.0, 3.0};
    auto [x, y, z] = p;
    std::cout << "Point: (" << x << ", " << y << ", " << z << ")\n";

    auto& [rx, ry, rz] = p;
    rx = 10.0;
    std::cout << "Modified via reference binding: p.x=" << p.x << '\n';
}

static void demonstrateMapBinding() {
    std::cout << "\n--- Map Iteration ---\n";

    std::map<std::string, int> scores{{"Alice", 95}, {"Bob", 87}};
    for (const auto& [key, value] : scores) {
        std::cout << "  " << key << ": " << value << '\n';
    }
}

static void demonstrateArrayBinding() {
    std::cout << "\n--- Array Bindings ---\n";

    std::array<int, 3> rgb = {255, 128, 0};
    auto [r, g, b] = rgb;
    std::cout << "RGB: (" << r << ", " << g << ", " << b << ")\n";
}

static void demonstrateIgnoreBinding() {
    std::cout << "\n--- Ignoring Elements ---\n";

    std::tuple<int, std::string, double> record{1, "test", 99.9};
    auto [id, label, score] = record;
    (void)label;
    std::cout << "id=" << id << ", score=" << score << '\n';
}

int main() {
    std::cout << "=== Structured Bindings ===\n\n";
    demonstratePairAndTuple();
    demonstrateStructBinding();
    demonstrateMapBinding();
    demonstrateArrayBinding();
    demonstrateIgnoreBinding();
    return 0;
}
