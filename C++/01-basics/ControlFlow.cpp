/**
 * Demonstrates Control Flow in C++23
 *
 * Topics:
 * - if/else, switch (with init-statement)
 * - for, while, do-while loops
 * - Range-based for loops
 * - Structured bindings
 * - break, continue, goto (avoid goto)
 */

#include <array>
#include <iostream>
#include <map>
#include <string>
#include <string_view>
#include <vector>

static void demonstrateIfElse() {
    std::cout << "--- if/else ---\n";

    int score = 85;
    if (score >= 90) {
        std::cout << "Grade: A\n";
    } else if (score >= 80) {
        std::cout << "Grade: B\n";
    } else {
        std::cout << "Grade: C or below\n";
    }

    // if with initializer (C++17)
    if (int temp = score - 80; temp > 0) {
        std::cout << "Points above 80: " << temp << '\n';
    }
}

static void demonstrateSwitch() {
    std::cout << "\n--- switch ---\n";

    enum class Color { Red, Green, Blue };
    Color c = Color::Green;

    switch (c) {
        case Color::Red:   std::cout << "Red\n"; break;
        case Color::Green: std::cout << "Green\n"; break;
        case Color::Blue:  std::cout << "Blue\n"; break;
    }

    // switch with initializer (C++17)
    std::string_view day = "Monday";
    switch (char first = day[0]; first) {
        case 'M': std::cout << "Starts with M\n"; break;
        case 'T': std::cout << "Starts with T\n"; break;
        default:  std::cout << "Other day\n"; break;
    }
}

static void demonstrateLoops() {
    std::cout << "\n--- Loops ---\n";

    // for loop
    std::cout << "for: ";
    for (int i = 0; i < 5; ++i) {
        std::cout << i << ' ';
    }
    std::cout << '\n';

    // while loop
    int n = 3;
    std::cout << "while countdown: ";
    while (n > 0) {
        std::cout << n-- << ' ';
    }
    std::cout << '\n';

    // do-while (executes at least once)
    int x = 0;
    do {
        std::cout << "do-while ran once, x=" << x << '\n';
    } while (x > 0);
}

static void demonstrateRangeFor() {
    std::cout << "\n--- Range-based for ---\n";

    std::vector<int> nums = {1, 2, 3, 4, 5};

    std::cout << "Values: ";
    for (int val : nums) {
        std::cout << val << ' ';
    }
    std::cout << '\n';

    // Modify via reference
    for (int& val : nums) {
        val *= 2;
    }
    std::cout << "Doubled: ";
    for (const auto& val : nums) {
        std::cout << val << ' ';
    }
    std::cout << '\n';

    // C++20: init-statement in range-for
    std::array arr = {10, 20, 30};
    for (auto sum = 0; const auto& val : arr) {
        sum += val;
    }
    std::cout << "\nArray sum computed in loop init\n";
}

static void demonstrateStructuredBindings() {
    std::cout << "\n--- Structured Bindings (C++17) ---\n";

    std::pair<std::string, int> person{"Alice", 30};
    auto [name, age] = person;
    std::cout << name << " is " << age << " years old\n";

    std::map<std::string, int> scores{{"Alice", 95}, {"Bob", 87}};
    std::cout << "Scores:\n";
    for (const auto& [key, value] : scores) {
        std::cout << "  " << key << ": " << value << '\n';
    }

    // Array decomposition
    int coords[] = {10, 20, 30};
    auto [x, y, z] = coords;
    std::cout << "Coords: (" << x << ", " << y << ", " << z << ")\n";
}

static void demonstrateBreakContinue() {
    std::cout << "\n--- break and continue ---\n";

    for (int i = 0; i < 10; ++i) {
        if (i % 2 == 0) continue;  // skip evens
        if (i > 7) break;            // stop after 7
        std::cout << i << ' ';
    }
    std::cout << '\n';
}

int main() {
    std::cout << "=== Control Flow (C++23) ===\n\n";
    demonstrateIfElse();
    demonstrateSwitch();
    demonstrateLoops();
    demonstrateRangeFor();
    demonstrateStructuredBindings();
    demonstrateBreakContinue();
    return 0;
}
