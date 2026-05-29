/**
 * Demonstrates CRTP (Curiously Recurring Template Pattern)
 */

#include <iostream>
#include <string>
#include <utility>

template<typename Derived>
class Shape {
public:
    double area() const {
        return static_cast<const Derived*>(this)->areaImpl();
    }

    void describe() const {
        static_cast<const Derived*>(this)->describeImpl();
    }
};

class Circle : public Shape<Circle> {
public:
    explicit Circle(double radius) : radius_(radius) {}

    double areaImpl() const { return 3.14159 * radius_ * radius_; }

    void describeImpl() const {
        std::cout << "  Circle(r=" << radius_ << ", area=" << areaImpl() << ")\n";
    }

private:
    double radius_;
};

class Rectangle : public Shape<Rectangle> {
public:
    Rectangle(double w, double h) : width_(w), height_(h) {}

    double areaImpl() const { return width_ * height_; }

    void describeImpl() const {
        std::cout << "  Rectangle(" << width_ << "x" << height_
                  << ", area=" << areaImpl() << ")\n";
    }

private:
    double width_, height_;
};

template<typename Derived>
class Counter {
public:
    Counter() { ++count_; }
    ~Counter() { --count_; }

    static int count() { return count_; }

private:
    static inline int count_{0};
};

class Widget : public Counter<Widget> {
public:
    Widget(std::string name) : name_(std::move(name)) {}
    const std::string& name() const { return name_; }
private:
    std::string name_;
};

static void demonstrateCRTPPolymorphism() {
    std::cout << "--- CRTP Static Polymorphism ---\n";

    Circle circle{5.0};
    Rectangle rect{4.0, 6.0};

    circle.describe();
    rect.describe();

    std::cout << "No virtual functions — dispatch at compile time\n";
}

static void demonstrateCRTPCounter() {
    std::cout << "\n--- CRTP Mixin ---\n";

    {
        Widget w1{"Alpha"};
        Widget w2{"Beta"};
        std::cout << "  Widget count: " << Widget::count() << '\n';
    }
    std::cout << "  After scope: " << Widget::count() << '\n';
}

static void demonstrateCRTPBenefits() {
    std::cout << "\n--- CRTP Benefits ---\n";
    std::cout << "Static dispatch (no vtable overhead)\n";
    std::cout << "Mixin composition without multiple inheritance issues\n";
    std::cout << "Compile-time interface enforcement\n";
}

int main() {
    std::cout << "=== CRTP ===\n\n";
    demonstrateCRTPPolymorphism();
    demonstrateCRTPCounter();
    demonstrateCRTPBenefits();
    return 0;
}
