/**
 * Demonstrates Classes and Objects in C++
 *
 * Topics:
 * - Class definition, members, methods
 * - Constructors, destructor
 * - Rule of Zero / Three / Five
 * - static members
 * - this pointer
 */

#include <iostream>
#include <string>
#include <utility>

class Counter {
public:
    Counter() : id_(++nextId_) {
        std::cout << "  Counter(" << id_ << ") default constructed\n";
    }

    explicit Counter(int value) : id_(++nextId_), value_(value) {
        std::cout << "  Counter(" << id_ << ") constructed with value " << value_ << '\n';
    }

    // Copy constructor
    Counter(const Counter& other) : id_(++nextId_), value_(other.value_) {
        std::cout << "  Counter(" << id_ << ") copy-constructed from " << other.id_ << '\n';
    }

    // Move constructor (C++11)
    Counter(Counter&& other) noexcept : id_(++nextId_), value_(other.value_) {
        std::cout << "  Counter(" << id_ << ") move-constructed from " << other.id_ << '\n';
        other.value_ = 0;
    }

    ~Counter() {
        std::cout << "  Counter(" << id_ << ") destroyed\n";
    }

    Counter& operator=(const Counter& other) {
        if (this != &other) {
            value_ = other.value_;
            std::cout << "  Counter(" << id_ << ") copy-assigned from " << other.id_ << '\n';
        }
        return *this;
    }

    Counter& operator=(Counter&& other) noexcept {
        if (this != &other) {
            value_ = other.value_;
            other.value_ = 0;
            std::cout << "  Counter(" << id_ << ") move-assigned from " << other.id_ << '\n';
        }
        return *this;
    }

    void increment() { ++value_; }
    int value() const { return value_; }
    int id() const { return id_; }

    static int totalCreated() { return nextId_; }

private:
    int id_;
    int value_{0};
    static inline int nextId_{0};  // C++17 inline static
};

class Point {
public:
    Point(double x, double y) : x_(x), y_(y) {}

    // Method chaining via this pointer
    Point& translate(double dx, double dy) {
        x_ += dx;
        y_ += dy;
        return *this;
    }

    void print() const { std::cout << "(" << x_ << ", " << y_ << ")\n"; }

private:
    double x_, y_;
};

static void demonstrateConstruction() {
    std::cout << "--- Construction and Destruction ---\n";
    Counter c1;
    Counter c2{10};
    c1.increment();
    std::cout << "c1 value: " << c1.value() << ", total created: " << Counter::totalCreated() << '\n';
}

static void demonstrateCopyAndMove() {
    std::cout << "\n--- Copy and Move ---\n";
    Counter original{42};
    Counter copy = original;
    Counter moved = std::move(original);
    std::cout << "copy value: " << copy.value() << ", moved value: " << moved.value() << '\n';
}

static void demonstrateMethodChaining() {
    std::cout << "\n--- Method Chaining ---\n";
    Point p{0, 0};
    p.translate(1, 2).translate(3, 4).print();
}

static void demonstrateRuleOfZero() {
    std::cout << "\n--- Rule of Zero ---\n";
    // Compiler-generated special members are correct when all members manage themselves
    class Person {
    public:
        Person(std::string name, int age) : name_(std::move(name)), age_(age) {}
        void describe() const { std::cout << name_ << ", age " << age_ << '\n'; }
    private:
        std::string name_;
        int age_;
    };

    Person alice{"Alice", 30};
    Person bob = alice;  // compiler-generated copy works correctly
    alice.describe();
    bob.describe();
}

int main() {
    std::cout << "=== Classes and Objects ===\n\n";
    demonstrateConstruction();
    demonstrateCopyAndMove();
    demonstrateMethodChaining();
    demonstrateRuleOfZero();
    return 0;
}
