/*
 * ServiceLayer Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Define an application's boundary and set of available operations as a layer of services.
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
    struct OrderRepo { void save(int id,double t){ std::cout<<"[Repo] saved order "<<id<<"\n"; } };
    struct Order { int id; std::vector<double> items; double total() const { return std::accumulate(items.begin(),items.end(),0.0); } };
    struct OrderService { OrderRepo* repo; void place(const Order& o){ auto t=o.total(); std::cout<<"[ServiceLayer] place "<<o.id<<"\n"; repo->save(o.id,t);} };
    OrderRepo r; OrderService svc{&r}; Order o{10,{9.5,4.0}}; svc.place(o);
}
int main() {
    std::cout << "=== ServiceLayer Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
