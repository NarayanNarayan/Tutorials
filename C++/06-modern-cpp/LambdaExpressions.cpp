/**
 * Demonstrates Lambda Expressions in C++
 */

#include <algorithm>
#include <functional>
#include <iostream>
#include <vector>

static void demonstrateBasicLambda() {
    std::cout << "--- Basic Lambda ---\n";

    auto greet = []() { std::cout << "Hello from lambda!\n"; };
    greet();

    auto add = [](int a, int b) { return a + b; };
    std::cout << "add(3,4): " << add(3, 4) << '\n';
}

static void demonstrateCaptures() {
    std::cout << "\n--- Captures ---\n";

    int multiplier = 3;

    auto byValue = [multiplier](int x) { return x * multiplier; };
    auto byRef = [&multiplier](int x) { return x * multiplier; };

    std::cout << "byValue(5): " << byValue(5) << '\n';
    multiplier = 10;
    std::cout << "After multiplier=10, byValue(5): " << byValue(5) << " (captured copy)\n";
    std::cout << "byRef(5): " << byRef(5) << " (captured reference)\n";

    int a = 1, b = 2;
    auto captureAll = [=]() { return a + b; };
    auto captureAllRef = [&]() { return a + b; };
    std::cout << "captureAll: " << captureAll() << ", captureAllRef: " << captureAllRef() << '\n';
}

static void demonstrateMutableLambda() {
    std::cout << "\n--- mutable Lambda ---\n";

    int count = 0;
    auto increment = [count]() mutable { return ++count; };
    std::cout << increment() << ", " << increment() << '\n';
    std::cout << "Original count unchanged: " << count << '\n';
}

static void demonstrateGenericLambda() {
    std::cout << "\n--- Generic Lambda (C++14) ---\n";

    auto print = [](const auto& value) { std::cout << value << ' '; };
    print(42);
    print(3.14);
    print("hello");
    std::cout << '\n';
}

static void demonstrateWithAlgorithms() {
    std::cout << "\n--- Lambdas with Algorithms ---\n";

    std::vector<int> nums = {1, 2, 3, 4, 5, 6};
    int threshold = 3;

    auto count = std::count_if(nums.begin(), nums.end(),
                               [threshold](int n) { return n > threshold; });
    std::cout << "Count > " << threshold << ": " << count << '\n';

    std::for_each(nums.begin(), nums.end(), [](int& n) { n *= 2; });
    std::cout << "Doubled: ";
    for (int n : nums) std::cout << n << ' ';
    std::cout << '\n';
}

int main() {
    std::cout << "=== Lambda Expressions ===\n\n";
    demonstrateBasicLambda();
    demonstrateCaptures();
    demonstrateMutableLambda();
    demonstrateGenericLambda();
    demonstrateWithAlgorithms();
    return 0;
}
