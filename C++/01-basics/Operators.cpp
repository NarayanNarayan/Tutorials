/**
 * Demonstrates Operators in C++
 *
 * Topics:
 * - Arithmetic, relational, logical operators
 * - Bitwise operators
 * - Assignment and compound assignment
 * - Operator precedence
 * - Three-way comparison (spaceship <=>)
 */

#include <compare>
#include <iostream>

static void demonstrateArithmetic() {
    std::cout << "--- Arithmetic Operators ---\n";

    int a = 10, b = 3;
    std::cout << "a=" << a << ", b=" << b << '\n';
    std::cout << "a + b = " << (a + b) << '\n';
    std::cout << "a - b = " << (a - b) << '\n';
    std::cout << "a * b = " << (a * b) << '\n';
    std::cout << "a / b = " << (a / b) << " (integer division)\n";
    std::cout << "a % b = " << (a % b) << '\n';

    double x = 10.0, y = 3.0;
    std::cout << x << " / " << y << " = " << (x / y) << " (floating division)\n";
}

static void demonstrateRelationalAndLogical() {
    std::cout << "\n--- Relational and Logical ---\n";

    int a = 5, b = 10;
    std::cout << "a == b: " << (a == b) << '\n';
    std::cout << "a != b: " << (a != b) << '\n';
    std::cout << "a < b: " << (a < b) << '\n';
    std::cout << "a >= b: " << (a >= b) << '\n';

    bool p = true, q = false;
    std::cout << "p && q: " << (p && q) << '\n';
    std::cout << "p || q: " << (p || q) << '\n';
    std::cout << "!p: " << (!p) << '\n';

    // Short-circuit evaluation
    int count = 0;
    if (false && (++count > 0)) {}
    std::cout << "Short-circuit: count still " << count << " (not incremented)\n";
}

static void demonstrateBitwise() {
    std::cout << "\n--- Bitwise Operators ---\n";

    unsigned int flags = 0b1010;  // binary literal (C++14)
    unsigned int mask  = 0b0011;

    std::cout << "flags: " << flags << ", mask: " << mask << '\n';
    std::cout << "flags & mask = " << (flags & mask) << '\n';
    std::cout << "flags | mask = " << (flags | mask) << '\n';
    std::cout << "flags ^ mask = " << (flags ^ mask) << '\n';
    std::cout << "~flags = " << (~flags & 0xF) << " (masked to 4 bits)\n";
    std::cout << "flags << 1 = " << (flags << 1) << '\n';
    std::cout << "flags >> 1 = " << (flags >> 1) << '\n';
}

static void demonstrateAssignment() {
    std::cout << "\n--- Assignment Operators ---\n";

    int x = 10;
    x += 5;  // x = 15
    x -= 3;  // x = 12
    x *= 2;  // x = 24
    x /= 4;  // x = 6
    x %= 4;  // x = 2

    std::cout << "After compound assignments, x = " << x << '\n';

    // Multiple assignment (right-to-left)
    int a = 1, b = 2, c = 3;
    a = b = c = 0;
    std::cout << "a=" << a << ", b=" << b << ", c=" << c << '\n';
}

static void demonstrateSpaceship() {
    std::cout << "\n--- Three-Way Comparison (<=>) ---\n";

    int a = 5, b = 10, c = 5;

    auto cmp1 = a <=> b;  // std::strong_ordering::less
    auto cmp2 = a <=> c;  // std::strong_ordering::equal
    auto cmp3 = b <=> a;  // std::strong_ordering::greater

    std::cout << "5 <=> 10: " << (cmp1 < 0 ? "less" : cmp1 > 0 ? "greater" : "equal") << '\n';
    std::cout << "5 <=> 5: equal\n";
    std::cout << "10 <=> 5: greater\n";

    // Simplifies comparisons
    std::cout << "a == c: " << (a == c) << ", a < b: " << (a < b) << '\n';
}

static void demonstrateIncrementDecrement() {
    std::cout << "\n--- Increment/Decrement ---\n";

    int x = 5;
    std::cout << "x = " << x << ", ++x = " << ++x << ", x = " << x << '\n';
    std::cout << "x++ = " << x++ << ", x = " << x << " (post-increment)\n";

    int arr[] = {1, 2, 3};
    int* p = arr;
    std::cout << "*p++ = " << *p++ << " (post-increment pointer)\n";
}

int main() {
    std::cout << "=== Operators ===\n\n";
    demonstrateArithmetic();
    demonstrateRelationalAndLogical();
    demonstrateBitwise();
    demonstrateAssignment();
    demonstrateSpaceship();
    demonstrateIncrementDecrement();
    return 0;
}
