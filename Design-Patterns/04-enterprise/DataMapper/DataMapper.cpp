/*
 * DataMapper Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Move data between domain objects and database while keeping them independent.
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
    struct User { int id; std::string name; };
    static std::map<int,std::pair<std::string,std::string>> db{{1,{"Ada","Lovelace"}}};
    auto toDomain = [](int id)->std::optional<User>{
        auto it=db.find(id); if(it==db.end()) return std::nullopt;
        User u{id, it->second.first+" "+it->second.second};
        std::cout<<"[Mapper] to_domain("<<id<<")\n"; return u;
    };
    if(auto u=toDomain(1)){ db[u->id]={u->name.substr(0,3), "Lovelace"}; std::cout<<"[Mapper] insert("<<u->id<<")\n"; }
}
int main() {
    std::cout << "=== DataMapper Demo ===\n";
    run();
    std::cout << "=== Done ===\n";
    return 0;
}
