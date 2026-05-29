/*
 * TableDataGateway Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * An object that acts as a Gateway to a database table, holding CRUD SQL.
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
    static std::map<int,std::string> gw_rows;
    auto insert=[&](int id,const std::string& n){ gw_rows[id]=n; std::cout<<"[Gateway] INSERT "<<id<<"\n"; };
    auto select=[&](int id){ std::cout<<"[Gateway] SELECT "<<id<<"\n"; return gw_rows[id]; };
    auto deleteRow=[&](int id){ gw_rows.erase(id); std::cout<<"[Gateway] DELETE "<<id<<"\n"; };
    insert(1,"Ada"); select(1); deleteRow(1);
}
int main() {
    std::cout << "=== TableDataGateway Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
