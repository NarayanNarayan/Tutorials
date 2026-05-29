/**
 * Demonstrates Polymorphism in C++
 *
 * Topics:
 * - Runtime polymorphism via virtual functions
 * - Upcasting and downcasting
 * - dynamic_cast and typeid
 * - Object slicing
 * - Virtual destructor requirement
 */

#include <iostream>
#include <memory>
#include <string>
#include <typeinfo>
#include <vector>

class Shape {
public:
    virtual ~Shape() = default;
    virtual double area() const = 0;
    virtual void describe() const {
        std::cout << "Shape with area " << area() << '\n';
    }
};

class Circle : public Shape {
public:
    explicit Circle(double radius) : radius_(radius) {}
    double area() const override { return 3.14159 * radius_ * radius_; }
    void describe() const override {
        std::cout << "Circle(r=" << radius_ << ", area=" << area() << ")\n";
    }
private:
    double radius_;
};

class Rectangle : public Shape {
public:
    Rectangle(double w, double h) : width_(w), height_(h) {}
    double area() const override { return width_ * height_; }
    void describe() const override {
        std::cout << "Rectangle(" << width_ << "x" << height_ << ", area=" << area() << ")\n";
    }
private:
    double width_, height_;
};

static void demonstrateRuntimePolymorphism() {
    std::cout << "--- Runtime Polymorphism ---\n";

    std::vector<std::unique_ptr<Shape>> shapes;
    shapes.push_back(std::make_unique<Circle>(5.0));
    shapes.push_back(std::make_unique<Rectangle>(4.0, 6.0));

    for (const auto& shape : shapes) {
        shape->describe();  // dynamic dispatch
    }
}

static void demonstrateUpcasting() {
    std::cout << "\n--- Upcasting ---\n";

    Circle circle{3.0};
    Shape& shapeRef = circle;           // implicit upcast
    Shape* shapePtr = &circle;          // implicit upcast

    std::cout << "Via reference: area = " << shapeRef.area() << '\n';
    std::cout << "Via pointer: area = " << shapePtr->area() << '\n';
}

static void demonstrateDowncasting() {
    std::cout << "\n--- Downcasting with dynamic_cast ---\n";

    std::unique_ptr<Shape> shape = std::make_unique<Circle>(2.0);

    if (auto* circle = dynamic_cast<Circle*>(shape.get())) {
        std::cout << "Downcast to Circle succeeded, area = " << circle->area() << '\n';
    }

    if (auto* rect = dynamic_cast<Rectangle*>(shape.get())) {
        std::cout << "Downcast to Rectangle succeeded\n";
    } else {
        std::cout << "Downcast to Rectangle failed (expected)\n";
    }

    // Reference downcast throws std::bad_cast on failure
    try {
        Circle c{1.0};
        Shape& s = c;
        Rectangle& r = dynamic_cast<Rectangle&>(s);  // throws
        (void)r;
    } catch (const std::bad_cast& e) {
        std::cout << "Reference downcast threw: " << e.what() << '\n';
    }
}

static void demonstrateTypeid() {
    std::cout << "\n--- typeid ---\n";

    Circle circle{1.0};
    Shape& shape = circle;

    std::cout << "Static type: " << typeid(shape).name() << '\n';
    std::cout << "Same object? " << (typeid(shape) == typeid(circle)) << '\n';
}

static void demonstrateObjectSlicing() {
    std::cout << "\n--- Object Slicing (Avoid!) ---\n";

    Circle circle{5.0};
    // Shape sliced = circle;  // ERROR: Shape is abstract (pure virtual area())
    std::cout << "Cannot slice abstract Shape — no default area() implementation\n";
    std::cout << "Use pointers/references to preserve polymorphism\n";
}

int main() {
    std::cout << "=== Polymorphism ===\n\n";
    demonstrateRuntimePolymorphism();
    demonstrateUpcasting();
    demonstrateDowncasting();
    demonstrateTypeid();
    demonstrateObjectSlicing();
    return 0;
}
