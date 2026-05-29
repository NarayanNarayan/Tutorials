/**
 * Demonstrates Template Specialization in C++
 */

#include <cstring>
#include <iostream>
#include <string>
#include <type_traits>

template<typename T>
struct TypeInfo {
    static void print() { std::cout << "Generic type\n"; }
};

template<>
struct TypeInfo<int> {
    static void print() { std::cout << "int specialization\n"; }
};

template<>
struct TypeInfo<double> {
    static void print() { std::cout << "double specialization\n"; }
};

template<typename T>
class Container {
public:
    void describe() const { std::cout << "Generic container\n"; }
};

template<>
class Container<bool> {
public:
    void describe() const { std::cout << "bool specialization (bitset-like)\n"; }
};

template<typename T, typename U>
class Pair {
public:
    void describe() const { std::cout << "Generic pair\n"; }
};

template<typename T>
class Pair<T, T> {
public:
    void describe() const { std::cout << "Partial specialization: same types\n"; }
};

template<typename T>
void process(T value) {
    if constexpr (std::is_integral_v<T>) {
        std::cout << "  Integral: " << value << '\n';
    } else if constexpr (std::is_floating_point_v<T>) {
        std::cout << "  Floating: " << value << '\n';
    } else {
        std::cout << "  Other type\n";
    }
}

static void demonstrateFullSpecialization() {
    std::cout << "--- Full Specialization ---\n";
    TypeInfo<std::string>::print();
    TypeInfo<int>::print();
    TypeInfo<double>::print();

    Container<int> c1;
    Container<bool> c2;
    c1.describe();
    c2.describe();
}

static void demonstratePartialSpecialization() {
    std::cout << "\n--- Partial Specialization ---\n";
    Pair<int, double> p1;
    Pair<int, int> p2;
    p1.describe();
    p2.describe();
}

static void demonstrateIfConstexpr() {
    std::cout << "\n--- if constexpr ---\n";
    process(42);
    process(3.14);
    process(std::string{"hello"});
}

int main() {
    std::cout << "=== Template Specialization ===\n\n";
    demonstrateFullSpecialization();
    demonstratePartialSpecialization();
    demonstrateIfConstexpr();
    return 0;
}
