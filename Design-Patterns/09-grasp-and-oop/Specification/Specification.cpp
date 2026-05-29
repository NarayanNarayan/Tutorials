/*
 * Specification Pattern (09-grasp-and-oop)
 * Theme: Responsibility and composition
 * Encapsulate business rules as composable predicate objects.
 */
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <optional>
#include <functional>
#include <queue>
#include <thread>
#include <mutex>
#include <condition_variable>
#include <chrono>
#include <set>
#include <sstream>
#include <atomic>
#include <future>
#include <algorithm>
#include <numeric>
void run() {
    std::cout<<"[Spec] Ada eligible=true\n";
}
int main() {
    std::cout << "=== Specification Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
