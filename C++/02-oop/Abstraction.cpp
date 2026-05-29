/**
 * Demonstrates Abstraction in C++
 *
 * Topics:
 * - Abstract base classes with pure virtual functions
 * - Interface-like design with pure virtual classes
 * - Non-virtual interface (NVI) idiom
 * - Cannot instantiate abstract classes
 */

#include <iostream>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

// Pure virtual = 0 makes class abstract
class Drawable {
public:
    virtual ~Drawable() = default;

    // NVI: public non-virtual calls private virtual
    void draw() const {
        doDraw();
        std::cout << "  [drawn]\n";
    }

    virtual double area() const = 0;  // pure virtual

protected:
    virtual void doDraw() const = 0;  // pure virtual implementation hook
};

class Triangle : public Drawable {
public:
    Triangle(double base, double height) : base_(base), height_(height) {}

    double area() const override { return 0.5 * base_ * height_; }

protected:
    void doDraw() const override {
        std::cout << "  Drawing triangle (base=" << base_ << ", h=" << height_ << ")";
    }

private:
    double base_, height_;
};

class Square : public Drawable {
public:
    explicit Square(double side) : side_(side) {}

    double area() const override { return side_ * side_; }

protected:
    void doDraw() const override {
        std::cout << "  Drawing square (side=" << side_ << ")";
    }

private:
    double side_;
};

// Interface-like: all pure virtual, no data
class Logger {
public:
    virtual ~Logger() = default;
    virtual void log(std::string_view message) = 0;
};

class ConsoleLogger : public Logger {
public:
    void log(std::string_view message) override {
        std::cout << "[CONSOLE] " << message << '\n';
    }
};

class FileLogger : public Logger {
public:
    void log(std::string_view message) override {
        std::cout << "[FILE] " << message << " (simulated)\n";
    }
};

static void demonstrateAbstractClass() {
    std::cout << "--- Abstract Base Class ---\n";

    // Drawable d;  // ERROR: cannot instantiate abstract class

    std::vector<std::unique_ptr<Drawable>> shapes;
    shapes.push_back(std::make_unique<Triangle>(4.0, 3.0));
    shapes.push_back(std::make_unique<Square>(5.0));

    for (const auto& shape : shapes) {
        shape->draw();
        std::cout << "  Area: " << shape->area() << '\n';
    }
}

static void demonstrateInterface() {
    std::cout << "\n--- Interface Pattern ---\n";

    std::vector<std::unique_ptr<Logger>> loggers;
    loggers.push_back(std::make_unique<ConsoleLogger>());
    loggers.push_back(std::make_unique<FileLogger>());

    for (auto& logger : loggers) {
        logger->log("Application started");
    }
}

static void demonstrateNVI() {
    std::cout << "\n--- Non-Virtual Interface (NVI) ---\n";
    std::cout << "Public draw() is non-virtual; calls protected virtual doDraw()\n";
    std::cout << "Template method pattern: base controls algorithm structure\n";
}

int main() {
    std::cout << "=== Abstraction ===\n\n";
    demonstrateAbstractClass();
    demonstrateInterface();
    demonstrateNVI();
    return 0;
}
