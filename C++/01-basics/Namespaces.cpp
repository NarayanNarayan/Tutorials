/**
 * Demonstrates Namespaces in C++
 *
 * Topics:
 * - Namespace declaration and nesting
 * - using declarations and directives
 * - Namespace aliases
 * - Anonymous namespaces
 * - ADL (Argument-Dependent Lookup)
 */

#include <cmath>
#include <iostream>
#include <string>
#include <string_view>

namespace math {
    const double PI = 3.141592653589793;

    double area(double radius) {
        return PI * radius * radius;
    }

    namespace geometry {
        struct Point {
            double x, y;
        };

        double distance(const Point& a, const Point& b) {
            double dx = a.x - b.x;
            double dy = a.y - b.y;
            return std::sqrt(dx * dx + dy * dy);
        }
    }
}

namespace utils {
    void log(std::string_view msg) {
        std::cout << "[LOG] " << msg << '\n';
    }
}

// Anonymous namespace: internal linkage (file scope only)
namespace {
    int internalCounter = 0;

    void incrementInternal() {
        ++internalCounter;
    }
}

namespace app {
    namespace models {
        struct User {
            std::string name;
            int id;
        };
    }
}

// Namespace alias
namespace geo = math::geometry;
namespace userModel = app::models;

static void demonstrateBasicNamespaces() {
    std::cout << "--- Basic Namespaces ---\n";

    std::cout << "PI = " << math::PI << '\n';
    std::cout << "Area of circle (r=5): " << math::area(5.0) << '\n';

    geo::Point p1{0, 0};
    geo::Point p2{3, 4};
    std::cout << "Distance: " << geo::distance(p1, p2) << '\n';
}

static void demonstrateUsingDeclarations() {
    std::cout << "\n--- using Declarations ---\n";

    using math::PI;
    using math::geometry::Point;

    std::cout << "PI via using: " << PI << '\n';

    Point origin{0, 0};
    std::cout << "Point created via using declaration\n";

    // using directive: brings entire namespace (avoid in headers)
    // using namespace math;
}

static void demonstrateNamespaceAlias() {
    std::cout << "\n--- Namespace Aliases ---\n";

    userModel::User user{"Alice", 1};
    std::cout << "User: " << user.name << " (id=" << user.id << ")\n";
}

static void demonstrateAnonymousNamespace() {
    std::cout << "\n--- Anonymous Namespace ---\n";

    incrementInternal();
    incrementInternal();
    std::cout << "Internal counter (file-local): " << internalCounter << '\n';
}

namespace adl_demo {
    struct Widget { int value; };
    void process(const Widget& w) {
        std::cout << "custom::process called, value=" << w.value << '\n';
    }
}

inline namespace v2 {
    void api() { std::cout << "API v2\n"; }
}

namespace v1 {
    void api() { std::cout << "API v1\n"; }
}

static void demonstrateADL() {
    std::cout << "\n--- Argument-Dependent Lookup (ADL) ---\n";

    adl_demo::Widget w{42};
    process(w);  // ADL finds adl_demo::process without qualification
}

static void demonstrateInlineNamespace() {
    std::cout << "\n--- Inline Namespace (C++11) ---\n";

    api();      // calls v2::api (inline namespace is default)
    v1::api();  // explicit version
}

int main() {
    std::cout << "=== Namespaces ===\n\n";
    demonstrateBasicNamespaces();
    demonstrateUsingDeclarations();
    demonstrateNamespaceAlias();
    demonstrateAnonymousNamespace();
    demonstrateADL();
    demonstrateInlineNamespace();
    return 0;
}
