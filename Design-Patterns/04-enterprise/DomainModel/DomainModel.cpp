/*
 * DomainModel Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Use rich domain objects combining data and behavior reflecting business rules.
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
    struct Line { double price; int qty; };
    struct Order { int id; std::vector<Line> lines;
        double calculateTotal() const { double sub=0; for(auto& l:lines) sub+=l.price*l.qty; double tax=sub*0.08, total=sub+tax;
            std::cout<<"[DomainModel] order "<<id<<" total="<<total<<std::endl; return total; }
    };
    Order{7,{{10,2},{5,1}}}.calculateTotal();
}
int main() {
    std::cout << "=== DomainModel Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
