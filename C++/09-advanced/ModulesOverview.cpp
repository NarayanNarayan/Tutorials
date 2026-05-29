/**
 * Demonstrates C++20 Modules Overview
 *
 * Note: Module compilation requires toolchain-specific build steps.
 * This file documents the concepts; see comments for module syntax.
 */

#include <iostream>
#include <string>

/*
 * === C++20 Modules Syntax ===
 *
 * math_module.cppm (module interface):
 *
 *   export module math;
 *   export int add(int a, int b) { return a + b; }
 *   export double pi = 3.14159;
 *
 * main.cpp (module consumer):
 *
 *   import math;
 *   int main() { return add(1, 2); }
 *
 * Build (Clang example):
 *   clang++ -std=c++20 -c math_module.cppm
 *   clang++ -std=c++20 -c main.cpp -fprebuilt-module-path=.
 *   clang++ main.o math_module.o -o app
 *
 * Build (MSVC):
 *   cl /std:c++20 /interface math_module.cppm
 *   cl /std:c++20 main.cpp math_module.obj
 *
 * Build (GCC 15+):
 *   g++ -std=c++20 -fmodules-ts -c math_module.cppm
 *   g++ -std=c++20 -fmodules-ts -c main.cpp
 *   g++ main.o math_module.o -o app
 */

static void demonstrateWhyModules() {
    std::cout << "--- Why Modules? ---\n";
    std::cout << "Faster compilation (no repeated header parsing)\n";
    std::cout << "Better encapsulation (export only what's needed)\n";
    std::cout << "No macro leakage between translation units\n";
    std::cout << "Order-independent imports\n";
}

static void demonstrateModulesVsHeaders() {
    std::cout << "\n--- Modules vs Headers ---\n";
    std::cout << "Headers: text inclusion, fragile ODR, slow rebuilds\n";
    std::cout << "Modules: compiled interfaces, explicit exports, faster builds\n";
    std::cout << "Transition: modules can import headers (import <iostream>)\n";
}

static void demonstrateModulePartitions() {
    std::cout << "\n--- Module Partitions ---\n";
    std::cout << "export module math;           // primary module\n";
    std::cout << "export module math:detail;      // exported partition\n";
    std::cout << "module math:internal;          // internal partition\n";
    std::cout << "import :detail;                // import partition\n";
}

static void demonstrateGlobalModuleFragment() {
    std::cout << "\n--- Global Module Fragment ---\n";
    std::cout << "module;                        // GMF start\n";
    std::cout << "#include <legacy_header.h>     // for legacy interop\n";
    std::cout << "export module mymodule;          // module declaration\n";
}

static void demonstrateStdModules() {
    std::cout << "\n--- Standard Library Modules (C++23) ---\n";
    std::cout << "import std;                    // entire standard library\n";
    std::cout << "import std.core;               // core language support\n";
    std::cout << "import std.io;                 // iostreams\n";
    std::cout << "Compiler support varies — check your toolchain\n";
}

// Simulated module-like encapsulation using anonymous namespace
namespace {
    int internalHelper(int x) { return x * 2; }
}

static void demonstrateEncapsulationPattern() {
    std::cout << "\n--- Encapsulation (Traditional) ---\n";
    std::cout << "Until modules are fully supported, use:\n";
    std::cout << "  - pimpl idiom for implementation hiding\n";
    std::cout << "  - anonymous namespaces for internal linkage\n";
    std::cout << "  internalHelper(21) = " << internalHelper(21) << '\n';
}

int main() {
    std::cout << "=== Modules Overview ===\n\n";
    demonstrateWhyModules();
    demonstrateModulesVsHeaders();
    demonstrateModulePartitions();
    demonstrateGlobalModuleFragment();
    demonstrateStdModules();
    demonstrateEncapsulationPattern();
    return 0;
}
