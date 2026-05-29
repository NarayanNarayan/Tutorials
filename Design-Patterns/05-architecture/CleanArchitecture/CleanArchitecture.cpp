/*
 * CleanArchitecture Pattern (05-architecture)
 * Theme: System structure and boundaries
 * Dependency rule: source code dependencies point inward toward entities.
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
    struct OrderEntity { int id; };
    struct OrderGateway { void save(const OrderEntity& o){ std::cout<<"[Gateway] persisted "<<o.id<<std::endl; } };
    struct PlaceOrderUseCase { OrderGateway* gw; void execute(int id){ std::cout<<"[UseCase] place "<<id<<std::endl; gw->save({id}); } };
    OrderGateway g; PlaceOrderUseCase uc{&g}; uc.execute(5);
}
int main() {
    std::cout << "=== CleanArchitecture Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
