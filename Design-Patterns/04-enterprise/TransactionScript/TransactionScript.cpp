/*
 * TransactionScript Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Organize business logic as procedural scripts, one procedure per use case.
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
    auto script = [](int id, double amt){
        std::cout<<"[TransactionScript] validate order "<<id<<"\n";
        std::cout<<"[TransactionScript] charge $"<<amt<<"\n";
        std::cout<<"[TransactionScript] send confirmation\n";
    };
    script(99, 120.5);
}
int main() {
    std::cout << "=== TransactionScript Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
