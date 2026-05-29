/**
 * Demonstrates Pointers and References in C++
 *
 * Topics:
 * - Raw pointers and nullptr
 * - References (lvalue references)
 * - Pointer vs reference
 * - Pointer arithmetic
 * - const with pointers and references
 */

#include <iostream>
#include <vector>

static void demonstratePointers() {
    std::cout << "--- Pointers ---\n";

    int value = 42;
    int* ptr = &value;       // address-of operator

    std::cout << "value: " << value << ", address: " << ptr << ", *ptr: " << *ptr << '\n';

    *ptr = 100;  // dereference and modify
    std::cout << "After *ptr=100, value: " << value << '\n';

    int* nullPtr = nullptr;  // always use nullptr, not NULL or 0
    if (!nullPtr) {
        std::cout << "nullPtr is null\n";
    }
}

static void demonstrateReferences() {
    std::cout << "\n--- References ---\n";

    int original = 42;
    int& ref = original;  // must be initialized, cannot be reseated

    ref = 99;
    std::cout << "original: " << original << " (modified via ref)\n";

    const int& constRef = original;  // read-only reference
    std::cout << "constRef: " << constRef << '\n';
    // constRef = 0;  // ERROR
}

static void demonstratePointerVsReference() {
    std::cout << "\n--- Pointer vs Reference ---\n";

    int x = 10;
    int* p = &x;
    int& r = x;

    p = nullptr;  // pointers can be null and reassigned
    // int& r2;   // ERROR: references must be initialized

    std::cout << "Pointers: nullable, reassignable, need dereference (*p)\n";
    std::cout << "References: non-null, alias existing object, syntax like value\n";
}

static void demonstratePointerArithmetic() {
    std::cout << "\n--- Pointer Arithmetic ---\n";

    int arr[] = {10, 20, 30, 40, 50};
    int* p = arr;

    for (int i = 0; i < 5; ++i) {
        std::cout << "arr[" << i << "] = " << *(p + i) << '\n';
    }

    std::cout << "Distance: " << (&arr[4] - &arr[0]) << " elements\n";
}

static void demonstrateConstPointers() {
    std::cout << "\n--- const with Pointers ---\n";

    int a = 1, b = 2;

    const int* pConstValue = &a;  // pointer to const int
    // *pConstValue = 5;  // ERROR
    pConstValue = &b;  // OK: pointer itself can change

    int* const constPointer = &a;  // const pointer to int
    *constPointer = 5;  // OK
    // constPointer = &b;  // ERROR

    const int* const bothConst = &a;  // const pointer to const int

    std::cout << "a=" << a << ", b=" << b << '\n';
}

static void demonstratePassByPointer() {
    std::cout << "\n--- Pass by Pointer vs Reference ---\n";

    auto swapPtr = [](int* a, int* b) {
        if (a && b) std::swap(*a, *b);
    };

    auto swapRef = [](int& a, int& b) {
        std::swap(a, b);
    };

    int x = 1, y = 2;
    swapRef(x, y);
    std::cout << "After swapRef: x=" << x << ", y=" << y << '\n';

    swapPtr(&x, &y);
    std::cout << "After swapPtr: x=" << x << ", y=" << y << '\n';
}

int main() {
    std::cout << "=== Pointers and References ===\n\n";
    demonstratePointers();
    demonstrateReferences();
    demonstratePointerVsReference();
    demonstratePointerArithmetic();
    demonstrateConstPointers();
    demonstratePassByPointer();
    return 0;
}
