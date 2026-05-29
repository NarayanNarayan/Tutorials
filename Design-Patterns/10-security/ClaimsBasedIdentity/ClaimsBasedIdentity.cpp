/*
 * ClaimsBasedIdentity Pattern (10-security)
 * Theme: Auth, claims, and secrets
 * Represent identity and permissions as a set of claims rather than roles only.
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
    std::cout<<"[Claims] sub=user-1 admin=true\n";
}
int main() {
    std::cout << "=== ClaimsBasedIdentity Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
